# ESTIMATE AI v1.0.2 — Complete Engineering Audit & Release Report

**Release Date:** 2026-12-30  
**Package ID:** `com.estimateai.app`  
**Version:** `1.0.2` (`versionCode: 3`)  
**Min SDK / Target SDK:** `24` (Android 7.0) / `36` (Android 16)  
**Signing Certificate SHA-256:** `0fc5861247ade486fca43b2f7adcd43f87a8acb819b540b465eea0088d8e5200` (RSA 2048, unchanged from `v1.0.0` / `v1.0.1` for in-place updates)

---

## 1. Deliverables & Public URLs

- **Public Download Page:** https://estimate-ai-portal-877129088835.asia-southeast1.run.app/download
- **Zero-Redirect Same-Origin APK URL:** https://estimate-ai-portal-877129088835.asia-southeast1.run.app/estimate-ai-release.apk
- **GitHub Release (`v1.0.2`):** https://github.com/abhaygaikwad369-dotcom/estimate-ai/releases/tag/v1.0.2
- **Canonical Signed APK (`estimate-ai-release.apk` / `estimate-ai-v1.0.2-release.apk`):**
  - Mirror 2 (GitHub CDN): https://github.com/abhaygaikwad369-dotcom/estimate-ai/releases/download/v1.0.2/estimate-ai-release.apk
  - Size: `52,525,505` bytes (`50.1 MB`)
  - SHA-256: `61629fd9c10c37d9be3f40fc583f33c5eb42d04adf289edd9658a4db358abbf6`
- **Canonical Signed Play Store AAB (`estimate-ai-release.aab` / `estimate-ai-v1.0.2-release.aab`):**
  - GitHub Release URL: https://github.com/abhaygaikwad369-dotcom/estimate-ai/releases/download/v1.0.2/estimate-ai-release.aab
  - Size: `52,261,724` bytes (~`49.8 MB`)
  - SHA-256: `7ae088faf2157b74877a39bfc1d554640a691a3d6a641fb1659d010dd764592a`
- **Documentation:** `docs/INSTALLATION_GUIDE.md`, `docs/GOOGLE_PLAY_STORE_PACKAGE.md`, `docs/RELEASE_REPORT.md`
- **Revoked Release:** `v1.0.0` (Build `1`) remains revoked (`approved: false`, `/api/download/1` returns `HTTP 404`).

---

## 2. Root Causes Found & Permanently Fixed

| Area | Root Cause | Permanent Fix |
| :--- | :--- | :--- |
| **Download failures / browser blocks** | `/api/download/latest` had no `.apk` extension and returned a double cross-domain `302` redirect (`run.app` → `github.com` → expiring 1-hour `release-assets.githubusercontent.com` SAS URL). Brave/Edge/Firefox/Samsung Internet handle cross-domain redirect downloads inconsistently and paused downloads broke after 1-hour token expiry. | Built `src/lib/apk-stream.ts` + `/estimate-ai-release.apk` rewrite on `estimate-ai-portal`: **0 redirects**, literal `.apk` extension, `application/vnd.android.package-archive`, RFC 5987 `Content-Disposition`, `Accept-Ranges: bytes`, `ETag` = SHA-256, `HEAD` + `206` Range pass-through, HTML error-page & size-mismatch blockers, and **Mirror 2 (GitHub CDN)** retry link. |
| **Startup crash (`v1.0.0`)** | `aapt2` declared `com.estimateai.app.MainActivity`, while `MainActivity.kt` compiled under `package com.estimateai.estimate_ai`. `dexdump` proved `Lcom/estimateai/app/MainActivity;` was missing from `classes.dex`. | Fixed package/path in `MainActivity.kt`, added explicit ProGuard `-keep` rules, and enforced a mandatory `dexdump` CI gate before publishing any release. |
| **Adaptive icon crash risk (API 26+)** | `mipmap-anydpi-v26/ic_launcher.xml` self-referenced `@mipmap/ic_launcher` as its own foreground. | Added non-recursive vector `drawable/ic_launcher_foreground.xml`, preserved `mdpi`–`xxxhdpi` PNG fallbacks for API 24–25, and added an automated `aapt2` anti-recursion gate in CI. |
| **Splash & security gaps** | Blank API 21+ splash, white startup flash, missing `allowBackup="false"`, `backup_rules.xml`, `data_extraction_rules.xml`, `network_security_config.xml`, and v2-only signing. | Configured `#061022` navy/gold splash across light/night themes, disabled cloud backup/device extraction, enforced TLS-only (`cleartextTrafficPermitted="false"`), and enabled v1/v2/v3 APK signing (`v2: true`, `v3: true` verified). |
| **Fragile connectivity** | Single unretried 12s HTTP request with no `/api/health` diagnostics. | Added exponential-backoff retry (3 attempts on timeouts/5xx, never retrying 4xx), HTTPS-only URL enforcement, and live `/api/health` latency test inside **More & Diagnostics**. |
| **Missing Part 6 trades** | `steel`, `brickwork`, `plastering`, and `labour` were missing. | Added all 4 construction trades (`30` total trades across Construction, Interior, and Exterior). |
| **Compact-phone layout overflow** | `AppBar` title row overflowed by 79 px at `392×872` dp when theme toggle and currency selector coexisted. | Fixed with `Flexible` + ellipsis + compact button spacing, verified in `flutter test` at `392×872` logical dp. |

---

## 3. Verification Results (Actually Executed)

### A. Static Analysis & Unit/Widget Tests
- `estimate-ai-app` (`flutter analyze`): **`No issues found!`**
- `estimate-ai-app` (`flutter test`): **`11/11` passed** (cost math, 30-trade filtering, JSON snapshot round-trip, room prep quantities, WhatsApp/Email share text, `%PDF` generation, HTTPS/cert mismatch enforcement, diagnostics ring buffer, `392×872` mobile 4-tab UI flow, `MockClient` HTTP 503 retry + `/api/health`).
- `estimate-ai-portal` (`vitest run`): **`13/13` passed** (including `apk-stream.test.ts`: `206` Range, `HEAD`, HTML error blocking, size mismatch blocking).
- `estimate-ai-portal` (`tsc --noEmit` & `next build`): **exit `0`**.

### B. CI Pipeline & Local Forensic Artifact Checks (`v1.0.2`, Run `52703379614`)
- Debug APK (`flutter build apk --debug`): **built & verified non-empty**.
- `aapt2 dump badging`: `com.estimateai.app`, `versionCode='3'`, `versionName='1.0.2'`, `minSdkVersion:'24'`, `targetSdkVersion:'36'`, `launchable-activity: name='com.estimateai.app.MainActivity'`, only `android.permission.INTERNET` (+ AndroidX `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`).
- Adaptive icon anti-recursion check: **PASSED** (launcher resource ID not referenced inside `adaptive-icon` XML).
- `dexdump -f classes.dex`: **`Lcom/estimateai/app/MainActivity;`** (`PUBLIC FINAL`, extends `FlutterActivity`) **FOUND**.
- `zipalign -c -P 16 4`: **`ZIPALIGN_16KB_OK`**.
- `apksigner verify --verbose --print-certs`: **`Verifies`**, `v2: true`, `v3: true`, `v1: false` (expected for `minSdk 24`), cert SHA-256 matches `v1.0.0`/`v1.0.1`.
- `jarsigner -verify` on AAB: **`jar verified.`** (upload key self-signed warning expected before Play App Signing).
- Native ABIs bundled: `arm64-v8a`, `armeabi-v7a`, `x86_64`.

### C. Live Download & Multi-Browser Verification (`estimate-ai-portal-00007-dw6`)
- `HEAD /estimate-ai-release.apk`: `HTTP/2 200`, `0` redirects, `application/vnd.android.package-archive`, `attachment; filename="estimate-ai-v1.0.2-release.apk"`, `accept-ranges: bytes`, `etag` & `x-content-sha256` matching.
- `Range: bytes=0-65535`: `HTTP/2 206`, `content-range: bytes 0-65535/52525505`.
- `Range: bytes=52525000-`: `HTTP/2 206`, `content-range: bytes 52525000-52525504/52525505`.
- `Range: bytes=999999999-`: `HTTP 416`.
- Full `52,525,505`-byte zero-redirect `GET /estimate-ai-release.apk`: **`HTTP/2 200`**, `redirects=0`, `5.68s`, downloaded file SHA-256 **`61629fd9c10c37d9be3f40fc583f33c5eb42d04adf289edd9658a4db358abbf6`** (**exact match**).
- Simulated mobile User-Agents (`Chrome`, `Brave`, `Edge`, `Firefox`, `Samsung Internet`) on `/estimate-ai-release.apk` (`Range: 0-4095`): all 5 returned **`206|redirects=0|bytes=4096|application/vnd.android.package-archive`**.
- Revoked `v1.0.0` (`/api/download/1`): **`HTTP 404`**.
- `/api/update-check`: `v1.0.0`/`v1.0.1` + matching cert → `updateAvailable: true, safeToInstall: true` with primary + mirror HTTPS URLs; `v1.0.2` → `updateAvailable: false`; mismatched cert → `safeToInstall: false, downloadUrl: null, mirrorDownloadUrl: null`.

---

## 4. Honest Remaining Limitations

1. **Physical Android phone / emulator runtime test not executed here:** This remote Linux VM lacks a physical device or KVM emulator. Real-browser JS download prompts (Brave Shields UI, Edge SmartScreen UI, Android Package Installer) should be smoke-tested on an actual phone.
2. **No cloud auth/database/AI vision backend inside `estimate-ai-app`:** Saved projects persist in session memory (exportable as JSON via clipboard); PDF reports are verified in-memory (direct Downloads save / native share sheet requires adding `path_provider`/`share_plus` plugins and device testing). Adding Firebase Auth/Firestore, push notifications, or live Vision AI requires backend credentials (`google-services.json`, API keys, billing) and updating Play Store Data Safety declarations.
3. **Google Play Store artwork & review pending:** Store listing text, Data Safety, permissions justification, and 12-tester closed-test plan are ready in `docs/GOOGLE_PLAY_STORE_PACKAGE.md`. You still need to upload the `512×512` icon, `1024×500` feature graphic, and phone screenshots, complete the 12-tester × 14-day closed test (personal accounts), and submit for Google review.
4. **Keystore backup & portal persistence:** Keep an encrypted off-VM backup of `releases/signing/estimate-upload-keystore.jks` and its password. Note that `estimate-ai-portal` runs on Cloud Run Starter Tier (ephemeral disk), so `data/releases.json` is baked into the deployed image and anonymous download counts reset on cold container replacement.
