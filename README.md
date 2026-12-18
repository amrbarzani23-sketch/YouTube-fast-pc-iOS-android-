<div align="center">

<img src="banner.svg" alt="YouTube Fast PC Plus Banner" width="100%" />

# YouTube Fast PC Plus

*Cross-platform YouTube PC wrapper for Android & iOS — Ad Bypass ON by Default, Responsive Mod Menu, Auto-4K Lock & Legacy Device Support.*

![release](https://img.shields.io/badge/release-v10.3.0--plus-brightgreen)
![platforms](https://img.shields.io/badge/platforms-Android%20%7C%20iOS%20%26%20iPad-blue)
![ad bypass](https://img.shields.io/badge/ad%20bypass-ON%20by%20Default-red)
![quality](https://img.shields.io/badge/quality-4K%20%2F%201080p60-007ec6)
![license](https://img.shields.io/badge/license-GPL--3.0-lightgrey)
[![issues](https://img.shields.io/badge/issues-report%20a%20problem-red)](https://github.com/amrbarzani23-sketch/YouTube-fast-pc-iOS-and-Android/issues)

</div>

---

**YouTube Fast PC Plus (`v10.3.0-plus`)** is a lightweight desktop-mode YouTube client setup using **Kotlin (`MainActivity.kt`)** for Android and **Swift (`ViewController.swift`)** for iOS/iPadOS, automated through GitHub Actions.

## ✨ What's New in v10.3.0-plus

* **Fixed Responsive Mod Menu:** Replaced oversized fixed pixel boxes with screen-scaled sizing so the `PLUS` drawer fits small phones, larger Androids, and iPads cleanly.
* **Ad Bypass ON by Default:** Blocks common ad/tracking endpoints on Android and skips/fast-forwards active player ads and overlays on both platforms.
* **Older Device & iPad Support:** Added legacy Android API fallbacks (`WebView` + connectivity checks) and `iOS 13.0+` / iPad (`UIDeviceFamily` 1 & 2) metadata support.
* **Plus Playback Controls:** Auto-4K (`hd2160`) lock, Background Audio keep-alive, Potato/Old-Device boost, Hide Shorts, Hide Comments, Focus Mode, PC Desktop (`880px`) toggle, `-10s`/`+10s` seek, Loop, Mute, and `1x`–`2.5x` speed presets.
* **Live Status Readouts:** Network indicator (`WIFI ON`, `CELLULAR`, `OFFLINE`) and blocked-ad counter.

## 📥 How to Download & Install

1. Open the **[Releases](https://github.com/amrbarzani23-sketch/YouTube-fast-pc-iOS-and-Android/releases)** page (or go to **Actions** → latest run → **Artifacts** if a release hasn't been published yet).
2. Download the file for your device:

| Platform | File | Install Steps |
| :--- | :--- | :--- |
| **Android** | `YouTubeFastPC-Plus-v10.3.0.apk` | Open the APK, allow **Install unknown apps** for your browser/files app if prompted, and install. |
| **iOS / iPadOS** | `YouTubeFastPC-Plus-v10.3.0.ipa` | Unsigned build — sideload using a signing tool (such as ESign, AltStore, or Sideloadly) and trust the developer profile in Settings. |
  
* `build-android-apk` — Compiles `MainActivity.kt` with Gradle into a debug APK.
* `build-ios-ipa` — Packages the iOS wrapper/IPA artifact.
* `release` — Uploads built files to the `v10.3.0-plus` GitHub Release.

## ⚠️ Notes & Safety

* **Account safety:** Keep automated workflow runs occasional (batch edits before triggering) so new accounts aren't flagged by anti-abuse filters.
* **Transparency:** Client wrappers and ad-skipping scripts can break when YouTube updates its web player or UI.

## 📄 License

Distributed under **GPL-3.0**.
