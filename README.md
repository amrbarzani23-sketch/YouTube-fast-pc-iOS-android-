<div align="center">

<img src="banner.png" alt="YouTube Fast PC Banner" width="100%" />

# YouTube Fast PC

*Cross-platform YouTube PC client for iOS & Android — Bigger PC Mode, Auto-4K Lock, Strict Ad-Block & Live Network Monitor.*

![release](https://img.shields.io/badge/release-v10.0.1-brightgreen)
![platforms](https://img.shields.io/badge/platforms-iOS%20%7C%20Android-blue)
![video quality](https://img.shields.io/badge/video%20quality-4K%20%2F%201080p60-007ec6)
![adblock](https://img.shields.io/badge/adblock-Strict%20%2B%20Fast--Skip-red)
![license](https://img.shields.io/badge/license-GPL--3.0-lightgrey)
[![issues](https://img.shields.io/badge/issues-report%20a%20problem-red)](https://github.com/amrbrzani/amr/issues)

</div>

---

A fast, custom **YouTube Fast PC (`v10.0.1`)** wrapper for **iOS (`.ipa`)** and **Android (`.apk`)** built with parallel GitHub Actions workflows, full mod-menu parity, and a dark-void neon-red UI.

## ✨ What's New in v10.0.1

- **Bigger PC Mode (iOS & Android):** Desktop viewport scaling (`width=880`, `initial-scale=0.75`) plus CSS zoom (`1.15x`) so buttons, text, and thumbnails stay readable on mobile screens.
- **Full Android Mod Menu Parity:** Matches the iOS control panel with **Auto-4K Lock ON by default**, **Strict Ad-Block + Fast-Skip**, a **live Ads Blocked counter**, and a **live Network Status badge** (`WIFI ON`, `CELLULAR`, `OFFLINE`).
- **Auto Quality Lock:** Forces playback quality toward **4K (`hd2160`)**, **1080p**, **720p**, **480p**, or **360p** with persistent storage sync.
- **Quick Seek & Speed Controls:** One-tap **`-10s` / `+10s`** seek buttons and playback speed presets (**`1x`**, **`1.5x`**, **`2x`**, **`2.5x`**).
- **Clean & Focus Toggles:** Switches for **Slow Device / Potato Mode**, **Clean Video** (hides watermarks & annotations), **Focus Mode** (hides sidebar), **Hide Shorts**, **Hide Comments**, **Hide End-Screen Cards**, and **Hide Live Chat**.
- **Player Extras:** **Loop Current Video**, **Mute Audio**, **Theater Mode**, **Picture-in-Picture (iOS)**, pull-to-refresh, and instant **PC / Mobile** user-agent switching.
- **Clean Wide Banner:** `1200×400` dark-void `banner.png` with zero legacy console IDs or labels.

## 📥 Downloads

Grab the latest build from **[Releases](https://github.com/amrbrzani/amr/releases)** or from a completed **Actions** run's **Artifacts** panel:

| Platform | File | Notes |
| :--- | :--- | :--- |
| **iOS** | `YouTubeFastPC.ipa` | Unsigned arm64 build — sideload with ESign, AltStore, or Sideloadly |
| **Android** | `YouTubeFastPC.apk` | Debug APK — allow unknown sources to install |

## 🎛️ Mod Menu Reference

| Control | Behavior |
| :--- | :--- |
| **Quality Lock** | `4K` (`hd2160`) default, with `1080`, `720`, `480`, and `360` fallbacks |
| **Seek & Speed** | `-10s`, `+10s`, and `1x` / `1.5x` / `2x` / `2.5x` |
| **Ad-Block** | Blocks ad/tracking endpoints & fast-skips skippable/interrupting ads |
| **Visibility Toggles** | Shorts, Comments, End-Screen Cards, Live Chat, Sidebar (Focus Mode) |
| **Performance** | Slow Device / Potato Mode & Low-WiFi cache-first loading |

## ⚙️ Automated Builds

Builds run via **`.github/workflows/main.yaml`** on pushes to `main` or manual dispatch:
- `build-ios-ipa` — fast `-Onone` Swift compile & `.ipa` packaging (with timeout guard)
- `build-android-apk` — Gradle debug `.apk` build with full mod-menu parity
- `generate-banner` — generates the `1200×400` `banner.png` asset
- `release` — publishes succeeded artifacts to a tagged GitHub Release

## 📄 License

Distributed under **GPL-3.0**.
