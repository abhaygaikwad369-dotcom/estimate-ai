# ESTIMATE AI `v2.1.0` — Engineering Audit & Release Report

**Audit & Release Date:** 2026-12-30  
**Package ID:** `com.estimateai.app`  
**Version:** `2.1.0` (`versionCode: 5`)  
**Min SDK / Target SDK:** `24` (Android 7.0) / `36` (Android 16)  
**Signing Certificate SHA-256:** `0fc5861247ade486fca43b2f7adcd43f87a8acb819b540b465eea0088d8e5200` (RSA 2048, unchanged from `v1.0.1` / `v1.0.2` / `v2.0.0` for seamless in-place updates)  
**App Commit / CI Run:** `85e4c0f` / GitHub Actions run `52727191800` (`10m31s`, all 7 QA gates passed)  
**Portal Commits / Live Revision:** `0327ab7` → `1ce5d10` → `9b38e98` / Cloud Run `estimate-ai-portal-00011-nx9` (`100%` traffic)  
**Developer Credit:** `Created & Developed by Abhay Gaikwad ♥️`

---

## 1. Deliverables & Verified Public URLs

- **Public Download Page:** https://estimate-ai-portal-877129088835.asia-southeast1.run.app/download
- **Direct Zero-Redirect APK URL:** https://estimate-ai-portal-877129088835.asia-southeast1.run.app/estimate-ai-release.apk
- **GitHub Release (`v2.1.0`):** https://github.com/abhaygaikwad369-dotcom/estimate-ai/releases/tag/v2.1.0
- **Signed Release APK (`estimate-ai-release.apk` / `estimate-ai-v2.1.0-release.apk`):**
  - Mirror 2 (GitHub CDN): https://github.com/abhaygaikwad369-dotcom/estimate-ai/releases/download/v2.1.0/estimate-ai-release.apk
  - Size: `56,150,141` bytes (`53.5 MB`)
  - SHA-256: `308ef8952db687103307b10d4f9e8ac2f061edf09203ca64a8dc131c01f864da`
- **Signed Play Store AAB (`estimate-ai-release.aab` / `estimate-ai-v2.1.0-release.aab`):**
  - GitHub Release URL: https://github.com/abhaygaikwad369-dotcom/estimate-ai/releases/download/v2.1.0/estimate-ai-release.aab
  - Size: `55,400,511` bytes (`52.8 MB`)
  - SHA-256: `9d6a595e4ed7a7926954556428ff2e8381303a1b5c89f45520b3c8429f7fd55a`
- **Revoked Release:** `v1.0.0` (Build `1`) remains revoked (`approved: false`, `/api/download/1` returns `HTTP 404`).

---

## 2. Root Causes Identified & Permanently Fixed (Full History + New Audit)

| Area | Root Cause Found | Permanent Fix |
| :--- | :--- | :--- |
| **Missing `Content-Length` on live portal (`v2.1.0` audit)** | Next.js 16 standalone App Router (`compress: true`) stripped `Content-Length` on `HEAD` and `206` Range probes, emitting `Transfer-Encoding: chunked`. | Added `compress: false` in `next.config.ts` and raw Node HTTP front wrapper `scripts/apk-server.mjs` sending exact `Content-Length` on `HEAD` (`56150141`) and `206` Range probes (`≤ 31 MiB`). |
| **Cloud Run `32 MiB` non-chunked `GET` limit (`v2.1.0` audit)** | Sending `Content-Length: 56150141` on HTTP/1.1 `GET 200` caused Google Frontend `HTTP 500: Response size was too large.` | Guarded `apk-server.mjs` at `31 MiB`: `HEAD` and `≤ 31 MiB` `206` responses emit exact `Content-Length`; full `> 31 MiB` `GET 200` bodies stream chunked with `X-Expected-Content-Length: 56150141` and destroy the socket on upstream error (never emitting a fake EOF chunk). |
| **Concurrent download counter race (`v2.1.0` audit)** | `store.ts` wrote to a single shared `${filePath}.tmp` file on every download, risking `ENOENT` failures under concurrent requests. | Serialized writes via a promise queue with unique per-write temp filenames and made `recordAnonymousDownload()` non-fatal in `apk-stream.ts` and `apk-server.mjs`. |
| **`416` error `Content-Type` (`v2.1.0` audit)** | Empty `null`-body `416` responses defaulted to `content-type: text/html` at Google Frontend. | Explicitly returned `Content-Type: text/plain; charset=utf-8`, `Content-Length: 0`, and `Content-Range: bytes */56150141`. |
| **Documentation drift (`v2.1.0` audit)** | `docs/INSTALLATION_GUIDE.md`, `docs/GOOGLE_PLAY_STORE_PACKAGE.md`, and `docs/RELEASE_REPORT.md` still referenced `v1.0.2` (Build `3`). | Updated all three guides to `v2.1.0` (Build `5`) with verified checksums and portal revision `00011-nx9`. |
| **Cross-domain redirect failures (`v1.0.1`)** | `/api/download/latest` lacked `.apk` extension and issued double `302` redirects to expiring GitHub SAS URLs. | Same-origin `/estimate-ai-release.apk` (and `/api/download/latest`) proxy streams directly with **0 redirects**, RFC 5987 headers, HTML/size integrity guards, and Mirror 2 GitHub CDN fallback. |
| **Startup crash (`v1.0.0`)** | `MainActivity.kt` compiled under `com.estimateai.estimate_ai` instead of `com.estimateai.app`. | Moved to `com/estimateai/app/MainActivity.kt`, added ProGuard `-keep` rules, and enforced `dexdump` CI gate. |
| **Adaptive icon recursion (`v1.0.0`)** | `mipmap-anydpi-v26/ic_launcher.xml` self-referenced `@mipmap/ic_launcher`. | Fixed with non-recursive `drawable/ic_launcher_foreground.xml` + `aapt2` anti-recursion CI gate. |
| **Compact-screen overflow (`v2.1.0`)** | 16-category breakdown row overflowed by 25 px at `392×872` dp with large/Ahem glyphs; tab switches retained scroll offset. | Wrapped label in `Expanded` + ellipsis and added per-tab `ValueKey`s in `interior_studio_view.dart`. |

---

## 3. Executed Verification Results

### A. Static Analysis, Tests & Android Forensic Checks
- `flutter analyze`: **`No issues found!`**
- `flutter test`: **`12/12` passed** (including all 8 themes, backward-compatible `AppSettings` JSON, 22 rooms, 16 styles, 48 interior materials, unit conversions, 16-bucket 4-tier cost math, 11 `%PDF` report types, retry/backoff HTTPS checks, diagnostics, and `392×872` dp widget test).
- `git tag v2.1.0` CI (`52727191800`): **all 7 gates passed** (debug APK, signed release APK, signed Play Store AAB, manifest, icon, DEX, align, signature).
- `apksigner verify`: **v2 = true, v3 = true**, RSA 2048 cert `0fc5861247ade486fca43b2f7adcd43f87a8acb819b540b465eea0088d8e5200`.
- `zipalign -c -P 16 4`: **`ZIPALIGN_16KB_OK`**.
- `aapt2 dump badging`: `com.estimateai.app`, `versionCode='5'`, `versionName='2.1.0'`, `minSdkVersion='24'`, `targetSdkVersion='36'`, only `android.permission.INTERNET` (+ AndroidX `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`).
- `dexdump`: `Lcom/estimateai/app/MainActivity;` confirmed in `classes.dex`.
- `jarsigner -verify` on AAB: `jar verified.`.

### B. Live Portal & Multi-Browser Verification (`estimate-ai-portal-00011-nx9`)
- Portal `vitest run`: **`13/13` passed**, `tsc --noEmit` & `next build` OK.
- `HEAD /estimate-ai-release.apk` (HTTP/2 & HTTP/1.1): `200`, `content-type: application/vnd.android.package-archive`, `accept-ranges: bytes`, `content-length: 56150141`, `x-expected-content-length: 56150141`, `cache-control: public, max-age=300, must-revalidate, no-transform`.
- `GET` with `Range: bytes=0-65535`: `HTTP/2 206`, `content-length: 65536`, `content-range: bytes 0-65535/56150141`, magic bytes `504b0304` (`PK\x03\x04`).
- `GET` with `Range: bytes=999999999-`: `HTTP/2 416`, `content-type: text/plain; charset=utf-8`, `content-length: 0`, `content-range: bytes */56150141`.
- Full zero-redirect `GET /estimate-ai-release.apk`: **`HTTP=200 REDIRECTS=0 BYTES=56150141 TIME=5.93s`**, SHA-256 `308ef8952db687103307b10d4f9e8ac2f061edf09203ca64a8dc131c01f864da`.
- `/api/download/latest`: `HTTP/2 200`, `content-length: 56150141`.
- `/api/download/1`: `HTTP=404` (`v1.0.0` stays revoked).
- `/download`, `/privacy`, `/terms`, `/api/health`: all `HTTP=200`.
- `/api/update-check`: build `4` + matching cert → `updateAvailable: true, safeToInstall: true, certificateMatch: true`; mismatching cert → `safeToInstall: false, downloadUrl: null`.
- Browser User-Agent `HEAD` checks (`Chrome`, `Brave`, `Edge`, `Firefox`, `Samsung Internet`): all 5 returned identical `HTTP/2 200`, `application/vnd.android.package-archive`, `nosniff`, `content-length: 56150141`.

---

## 4. Security Summary & Remaining Honest Limitations

- **Security:** `allowBackup="false"`, `backup_rules.xml`, `data_extraction_rules.xml`, `cleartextTrafficPermitted="false"`, `usesCleartextTraffic="false"`, zero hardcoded API keys, v2+v3 signing, HTTPS-only update checks with cert matching, and `X-Content-Type-Options: nosniff` + `X-Frame-Options: DENY` on the portal.
- **Physical Android Device / Emulator:** No physical phone or KVM emulator exists inside this Linux VM; final on-device install/launch/restart testing across OEM Android builds remains required on real hardware.
- **Real Browser GUI Downloads:** Tested via automated `curl` User-Agent header probes (`Chrome`, `Brave`, `Edge`, `Firefox`, `Samsung Internet`) and `HEAD`/`206`/`416`/full-body verification; interactive browser UI download warnings vary by device security settings.
- **Cloud Auth, Vision AI & OS Print/Share Plugins:** Firebase cloud login, server-side photorealistic room Image-Gen/Vision API, camera/gallery picker, and native OS file-saver/print dialogs are not bundled in this offline-first APK (clearly disclosed in-app).
- **Unused Legacy File:** `lib/ui/features/home/views/estimate_home_view.dart` remains unused in source (tree-shaken by R8 in release builds).
- **Google Play Store:** Signed `v2.1.0` AAB is ready for upload; approval requires Play Console submission, store graphics, and Google review.
