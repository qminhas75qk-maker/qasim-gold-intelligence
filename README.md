# Qasim Gold Intelligence

A personal **Gold Intelligence Center for Qasim**: live XAUUSD spot price,
gold/USD/Fed/geopolitics news, a USD economic calendar, market context,
technicals, and a transparent rule-based Bullish / Bearish / Neutral bias —
in one free app for Android phone and laptop.

**Information and research only.** No trades are placed, no signals are sold,
nothing is guaranteed, and this is not financial advice.

- **Version:** v1.0
- **Cost:** completely free — free public data sources, no API keys, no accounts, no tracking
- **Stack:** one static `index.html` (no frameworks, no build step for the web app)
  + PWA manifest/service worker + a thin Android WebView wrapper that bundles
  the *same* `index.html`, so phone and laptop always match.

## Install — Android phone

**Option A: APK (recommended)**
1. Download `QasimGoldIntelligence-v1.apk` to the phone.
2. Open it. If Play Protect warns, choose **Install anyway** (normal for
   apps installed outside the Play Store).
3. Open **Qasim Gold Intelligence** from the home screen.

**Option B: PWA** — open the hosted page in Chrome → ⋮ menu →
**Add to Home screen / Install app**.

## Install — laptop / desktop

1. Open the hosted page in **Chrome or Edge**.
2. Click the **install icon** in the address bar (or ⋮ → *Install Qasim Gold Intelligence*).
3. It becomes a desktop app with its own window and icon. Same data, same features.

## Free hosting with GitHub Pages (recommended)

1. Create a GitHub repository (e.g. `qasim-gold-intelligence`).
2. Upload this project's files (keep `index.html` at the repository root).
3. Repository **Settings → Pages → Build and deployment → Deploy from a branch**
   → branch `main`, folder `/ (root)` → Save.
4. After a minute your app is live at
   `https://<your-username>.github.io/qasim-gold-intelligence/`.
5. Open that link on phone and laptop and install as above. Updates: push a
   new `index.html`; the PWA refreshes itself next time it opens online.

You can also attach `QasimGoldIntelligence-v1.apk` to a GitHub **Release**
so the phone download link is easy to find.

## Run locally

```bash
cd qasim-gold-intelligence
python3 -m http.server 8000
# open http://localhost:8000
```

Opening `index.html` directly from a folder works in most browsers, but some
block data requests from `file://` pages; if data stays "unavailable", use
the local server above or GitHub Pages.

## Build the Android APK

Requirements: **JDK 17+** and **Android SDK** (build-tools 34.0.0,
platform android-34). No Gradle needed.

```bash
./build.sh
```

`build.sh` looks for the toolchain in this order:
`$ANDROID_TOOLCHAIN` (a folder containing `jdk/` and `android-sdk/`),
then `../qasim-transfer/toolchain`, then your normal `JAVA_HOME` /
`ANDROID_HOME`. It produces `QasimGoldIntelligence-v1.apk`, signed with a
local debug key (`debug.keystore`, created once, git-ignored — never commit it).

## Updating the app

1. Edit `index.html` (the whole app lives there).
2. Bump the version label in the header/footer and the service-worker cache
   name in `sw.js` (`qgi-shell-v1` → `v2`, …).
3. Push to GitHub (PWA users update automatically) and run `./build.sh`
   for a new APK; install it over the old one.

## Project structure

```
index.html                  The complete app (UI + data engine + bias rules)
manifest.webmanifest        PWA manifest
sw.js                       Service worker (offline shell; live data never cached stale)
icons/                      App icons (192/512/maskable/favicon)
android/                    Android WebView wrapper (manifest, Java, resources)
build.sh                    APK build script (aapt2 + javac + d8 + apksigner)
DATA_SOURCES.md             Every data source, freshness, limits, bias rules
QasimGoldIntelligence-v1.apk Built Android app (release artifact)
```

## Data sources (summary)

Spot price: Gold-API.com · Chart/volume proxy: Binance PAXG/USDT ·
News: GDELT · Calendar: Forex Factory feed · USD basket: Frankfurter/ECB ·
Yields: FRED. Full details and honest limitations in
[DATA_SOURCES.md](DATA_SOURCES.md) and in the app's *Sources & Transparency* tab.

## Disclaimer

This application provides information, research and analytical estimates
only. It does not guarantee future price movements and is not financial
advice. Trading gold involves substantial risk of loss.
