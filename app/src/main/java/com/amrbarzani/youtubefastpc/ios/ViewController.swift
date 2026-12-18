import UIKit
import WebKit
import AVFoundation

final class ViewController: UIViewController, WKNavigationDelegate, WKUIDelegate {
    private var webView: WKWebView!
    private var panel: UIView!
    private var scroll: UIScrollView!
    private let defaults = UserDefaults.standard

    private var adBypassOn: Bool { get { defaults.object(forKey: "plus_adBypass") as? Bool ?? true } set { defaults.set(newValue, forKey: "plus_adBypass") } }
    private var auto4K: Bool { get { defaults.object(forKey: "plus_auto4K") as? Bool ?? true } set { defaults.set(newValue, forKey: "plus_auto4K") } }
    private var plusBgAudio: Bool { get { defaults.object(forKey: "plus_bgAudio") as? Bool ?? true } set { defaults.set(newValue, forKey: "plus_bgAudio") } }
    private var potatoMode: Bool { get { defaults.object(forKey: "plus_potato") as? Bool ?? false } set { defaults.set(newValue, forKey: "plus_potato") } }
    private var hideShorts: Bool { get { defaults.object(forKey: "plus_hideShorts") as? Bool ?? false } set { defaults.set(newValue, forKey: "plus_hideShorts") } }
    private var hideComments: Bool { get { defaults.object(forKey: "plus_hideComments") as? Bool ?? false } set { defaults.set(newValue, forKey: "plus_hideComments") } }
    private var focusMode: Bool { get { defaults.object(forKey: "plus_focus") as? Bool ?? false } set { defaults.set(newValue, forKey: "plus_focus") } }
    private var pcMode: Bool { get { defaults.object(forKey: "plus_pcMode") as? Bool ?? true } set { defaults.set(newValue, forKey: "plus_pcMode") } }

    private let pcUA = "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36"
    private let mobileUA = "Mozilla/5.0 (iPhone; CPU iPhone OS 15_8 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/15.6 Mobile/15E148 Safari/604.1"

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .moviePlayback, options: [.mixWithOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
        setupWeb()
        setupUI()
        loadYT()
    }

    private func setupWeb() {
        let cfg = WKWebViewConfiguration()
        cfg.allowsInlineMediaPlayback = true
        cfg.allowsPictureInPictureMediaPlayback = true
        cfg.mediaTypesRequiringUserActionForPlayback = []
        cfg.userContentController.addUserScript(WKUserScript(source: plusJS(), injectionTime: .atDocumentEnd, forMainFrameOnly: false))

        webView = WKWebView(frame: .zero, configuration: cfg)
        webView.translatesAutoresizingMaskIntoConstraints = false
        webView.navigationDelegate = self
        webView.uiDelegate = self
        webView.backgroundColor = .black
        webView.isOpaque = false
        webView.scrollView.backgroundColor = .black
        webView.customUserAgent = pcMode ? pcUA : mobileUA

        let rc = UIRefreshControl()
        rc.tintColor = UIColor(red: 1, green: 0.06, blue: 0.2, alpha: 1)
        rc.addTarget(self, action: #selector(reloadYT), for: .valueChanged)
        webView.scrollView.refreshControl = rc

        view.addSubview(webView)
        NSLayoutConstraint.activate([
            webView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            webView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
    }

    private func setupUI() {
        let fab = UIButton(type: .system)
        fab.setTitle("PLUS", for: .normal)
        fab.setTitleColor(.white, for: .normal)
        fab.titleLabel?.font = .boldSystemFont(ofSize: 12)
        fab.backgroundColor = UIColor(red: 0.08, green: 0.04, blue: 0.12, alpha: 0.94)
        fab.layer.cornerRadius = 17
        fab.layer.borderWidth = 1.5
        fab.layer.borderColor = UIColor(red: 1, green: 0.06, blue: 0.2, alpha: 1).cgColor
        fab.translatesAutoresizingMaskIntoConstraints = false
        fab.addTarget(self, action: #selector(togglePanel), for: .touchUpInside)
        view.addSubview(fab)

        NSLayoutConstraint.activate([
            fab.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -14),
            fab.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            fab.widthAnchor.constraint(equalToConstant: 64),
            fab.heightAnchor.constraint(equalToConstant: 34)
        ])

        let isPad = UIDevice.current.userInterfaceIdiom == .pad
        panel = UIView()
        panel.backgroundColor = UIColor(red: 0.05, green: 0.03, blue: 0.09, alpha: 0.97)
        panel.layer.cornerRadius = 16
        panel.layer.borderWidth = 1.5
        panel.layer.borderColor = UIColor(red: 1, green: 0.06, blue: 0.2, alpha: 1).cgColor
        panel.isHidden = true
        panel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(panel)

        let widthConstraint = panel.widthAnchor.constraint(equalToConstant: isPad ? 380 : 300)
        let heightConstraint = panel.heightAnchor.constraint(equalToConstant: isPad ? 480 : 410)
        NSLayoutConstraint.activate([
            panel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            panel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            widthConstraint,
            heightConstraint
        ])

        scroll = UIScrollView()
        scroll.translatesAutoresizingMaskIntoConstraints = false
        panel.addSubview(scroll)
        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: panel.topAnchor, constant: 12),
            scroll.bottomAnchor.constraint(equalTo: panel.bottomAnchor, constant: -12),
            scroll.leadingAnchor.constraint(equalTo: panel.leadingAnchor, constant: 14),
            scroll.trailingAnchor.constraint(equalTo: panel.trailingAnchor, constant: -14)
        ])

        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 8
        stack.translatesAutoresizingMaskIntoConstraints = false
        scroll.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: scroll.topAnchor),
            stack.bottomAnchor.constraint(equalTo: scroll.bottomAnchor),
            stack.leadingAnchor.constraint(equalTo: scroll.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: scroll.trailingAnchor),
            stack.widthAnchor.constraint(equalTo: scroll.widthAnchor)
        ])

        let title = UILabel()
        title.text = "YouTube Fast PC Plus • v10.3"
        title.textColor = UIColor(red: 1, green: 0.14, blue: 0.28, alpha: 1)
        title.font = .boldSystemFont(ofSize: 15)
        stack.addArrangedSubview(title)

        stack.addArrangedSubview(row("Ad Bypass (ON)", adBypassOn) { [weak self] v in self?.adBypassOn = v; self?.pushJS() })
        stack.addArrangedSubview(row("Auto-4K Lock", auto4K) { [weak self] v in self?.auto4K = v; self?.pushJS() })
        stack.addArrangedSubview(row("Background Audio", plusBgAudio) { [weak self] v in self?.plusBgAudio = v; self?.pushJS() })
        stack.addArrangedSubview(row("Potato / Old Device Boost", potatoMode) { [weak self] v in self?.potatoMode = v; self?.pushJS() })
        stack.addArrangedSubview(row("Hide Shorts", hideShorts) { [weak self] v in self?.hideShorts = v; self?.pushJS() })
        stack.addArrangedSubview(row("Hide Comments", hideComments) { [weak self] v in self?.hideComments = v; self?.pushJS() })
        stack.addArrangedSubview(row("Focus Mode (No Sidebar)", focusMode) { [weak self] v in self?.focusMode = v; self?.pushJS() })
        stack.addArrangedSubview(row("PC Desktop Mode", pcMode) { [weak self] v in
            guard let self = self else { return }
            self.pcMode = v
            self.webView.customUserAgent = v ? self.pcUA : self.mobileUA
            self.loadYT()
        })

        stack.addArrangedSubview(btnBar([
            ("-10s", "v=document.querySelector('video');if(v)v.currentTime-=10"),
            ("+10s", "v=document.querySelector('video');if(v)v.currentTime+=10"),
            ("Loop", "v=document.querySelector('video');if(v)v.loop=!v.loop"),
            ("Mute", "v=document.querySelector('video');if(v)v.muted=!v.muted")
        ]))
        stack.addArrangedSubview(btnBar([
            ("1x", "v=document.querySelector('video');if(v)v.playbackRate=1"),
            ("1.5x", "v=document.querySelector('video');if(v)v.playbackRate=1.5"),
            ("2x", "v=document.querySelector('video');if(v)v.playbackRate=2"),
            ("2.5x", "v=document.querySelector('video');if(v)v.playbackRate=2.5")
        ]))
    }

    private func row(_ text: String, _ on: Bool, _ cb: @escaping (Bool) -> Void) -> UIView {
        let h = UIStackView()
        h.axis = .horizontal
        let l = UILabel()
        l.text = text
        l.textColor = .white
        l.font = .systemFont(ofSize: 13)
        let s = UISwitch()
        s.isOn = on
        s.onTintColor = UIColor(red: 1, green: 0.06, blue: 0.2, alpha: 1)
        s.addAction(UIAction { _ in cb(s.isOn) }, for: .valueChanged)
        h.addArrangedSubview(l)
        h.addArrangedSubview(s)
        return h
    }

    private func btnBar(_ items: [(String, String)]) -> UIStackView {
        let bar = UIStackView()
        bar.axis = .horizontal
        bar.distribution = .fillEqually
        bar.spacing = 6
        for (label, js) in items {
            let b = UIButton(type: .system)
            b.setTitle(label, for: .normal)
            b.setTitleColor(.white, for: .normal)
            b.titleLabel?.font = .boldSystemFont(ofSize: 12)
            b.backgroundColor = UIColor(red: 1, green: 0.06, blue: 0.2, alpha: 0.28)
            b.layer.cornerRadius = 8
            b.addAction(UIAction { [weak self] _ in self?.webView.evaluateJavaScript(js, completionHandler: nil) }, for: .touchUpInside)
            bar.addArrangedSubview(b)
        }
        return bar
    }

    @objc private func togglePanel() { panel.isHidden.toggle() }
    @objc private func reloadYT() { webView.reload(); webView.scrollView.refreshControl?.endRefreshing() }
    private func loadYT() {
        if let u = URL(string: "https://www.youtube.com/?app=desktop&persist_app=1") {
            webView.load(URLRequest(url: u))
        }
    }
    private func pushJS() { webView.evaluateJavaScript(plusJS(), completionHandler: nil) }

    private func plusJS() -> String {
        """
        (function(){
          let m=document.querySelector('meta[name=viewport]')||document.createElement('meta');
          m.name='viewport';m.content='width=880, initial-scale=0.75, user-scalable=yes';
          if(!m.parentNode)document.head.appendChild(m);
          let st=document.getElementById('ytfpc-plus-css')||document.createElement('style');
          st.id='ytfpc-plus-css';
          st.textContent=`
            html,body,ytd-app{background:#000 !important;zoom:1.12;}
            #cinematics,.ytp-ad-module,.ytp-ad-overlay-container{display:none !important;}
            ${\(potatoMode) ? '*{animation:none !important;transition:none !important;}' : ''}
            ${\(hideShorts) ? 'ytd-rich-section-renderer,ytd-reel-shelf-renderer{display:none !important;}' : ''}
            ${\(hideComments) ? '#comments{display:none !important;}' : ''}
            ${\(focusMode) ? '#secondary{display:none !important;}' : ''}
          `;
          if(!st.parentNode)document.head.appendChild(st);
          if(\(plusBgAudio)){
            Object.defineProperty(document,'hidden',{get:()=>false});
            Object.defineProperty(document,'visibilityState',{get:()=>'visible'});
            document.addEventListener('visibilitychange',e=>e.stopImmediatePropagation(),true);
          }
          clearInterval(window._ytfpcPlusLoop);
          window._ytfpcPlusLoop=setInterval(()=>{
            const v=document.querySelector('video');
            const p=document.getElementById('movie_player');
            if(\(adBypassOn)){
              const ad=document.querySelector('.ad-showing,.ad-interrupting');
              if(ad && v && isFinite(v.duration)){ v.currentTime=v.duration; v.playbackRate=16; }
              document.querySelectorAll('.ytp-ad-skip-button,.ytp-skip-ad-button,.ytp-ad-overlay-close-button').forEach(b=>b.click());
            }
            if(\(auto4K) && p && p.setPlaybackQualityRange){
              try{ p.setPlaybackQualityRange('hd2160','hd2160'); }catch(e){}
            }
          },500);
        })();
        """
    }
}
