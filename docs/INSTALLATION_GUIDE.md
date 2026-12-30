# ESTIMATE AI — Android Installation & Troubleshooting Guide

**App Version:** `2.1.0` (`versionCode: 5`)  
**Package ID:** `com.estimateai.app`  
**Minimum Android Version:** Android 7.0 (API 24)  
**Target Android Version:** Android 16 (API 36)  
**Official Download Page:** https://estimate-ai-portal-877129088835.asia-southeast1.run.app/download  
**Direct Zero-Redirect APK URL:** https://estimate-ai-portal-877129088835.asia-southeast1.run.app/estimate-ai-release.apk  
**Mirror 2 (GitHub CDN):** https://github.com/abhaygaikwad369-dotcom/estimate-ai/releases/download/v2.1.0/estimate-ai-release.apk  
**Verified SHA-256 (`56,150,141` bytes / `53.5 MB`):** `308ef8952db687103307b10d4f9e8ac2f061edf09203ca64a8dc131c01f864da`  
**Signing Certificate SHA-256:** `0fc5861247ade486fca43b2f7adcd43f87a8acb819b540b465eea0088d8e5200`

---

## Step-by-Step Installation

1. Open the official download page above in **Google Chrome**, **Brave**, **Microsoft Edge**, **Firefox**, or **Samsung Internet**.
2. Tap **DOWNLOAD ESTIMATE AI APK**.
   - The file is served directly over HTTPS with the `.apk` extension, `application/vnd.android.package-archive` MIME type, exact `Content-Length` on `HEAD` and Range probes, and resumable `206 Partial Content` streaming.
   - If your connection drops mid-download, tap **Resume** in your browser or use **Mirror 2 (GitHub CDN)** on the download page (which also serves `Content-Length` directly on HTTP/2).
3. Wait until the download finishes completely (`53.5 MB` / `56,150,141` bytes). Do not open partial files.
4. Tap the downloaded `estimate-ai-v2.1.0-release.apk` file from your notification bar or **Files** app.
5. If Android asks, enable **Install unknown apps** for **only** that browser or file manager.
6. Review the Android confirmation prompt and tap **Install** (or **Update** when upgrading from `v1.0.1`, `v1.0.2`, or `v2.0.0`).
7. Open **ESTIMATE AI** from your app drawer and set up your local profile & projects.

> **Security & Google Play Protect Notice:** Android displays a standard warning when installing apps downloaded outside Google Play. Always verify that the **SHA-256 checksum** matches the value above. **Do not disable Google Play Protect.**

---

## Browser-Specific Notes

| Browser | What to Expect |
| :--- | :--- |
| **Google Chrome** | May show *"File might be harmful"*. Tap **Download anyway**, wait for completion, then open from **Downloads**. |
| **Brave Browser** | Same-origin `/estimate-ai-release.apk` avoids cross-domain redirect blocks. Allow the download if Brave Shields prompts. |
| **Microsoft Edge** | If SmartScreen asks about APKs, confirm **Keep** after checking you are on the official `estimate-ai-portal` HTTPS URL. |
| **Firefox for Android** | Supports paused/resumed downloads cleanly. Open the completed `.apk` from **Menu → Downloads**. |
| **Samsung Internet** | Supports resumable Range downloads. Grant *"Install unknown apps"* for Samsung Internet on first install. |

---

## Troubleshooting

- **"App not installed" / Package Conflict:** If an older differently signed test/debug APK is installed, uninstall it first (back up any needed data), then install this official signed APK. All official releases (`v1.0.1`, `v1.0.2`, `v2.0.0`, `v2.1.0`) share cert SHA-256 `0fc5861247ade486fca43b2f7adcd43f87a8acb819b540b465eea0088d8e5200` and update in place.
- **Download stops halfway:** Switch between Wi-Fi and mobile data, tap **Resume**, or tap **Mirror 2 (GitHub CDN)**.
- **Verify file integrity (computer / Termux):**
  ```bash
  sha256sum estimate-ai-release.apk
  ```
  Expected output: `308ef8952db687103307b10d4f9e8ac2f061edf09203ca64a8dc131c01f864da`.
- **Works offline:** All 8 themes, 22-room AI Interior Design Studio (offline 2D concept preview), 12-cat Material List, 15 Engineering Calculators, 59 Structure Types, Project Notes, 30-trade BOQ, offline AI Estimation Assistant, and 11 PDF Report types work offline.
- **Support / Diagnostics:** Inside the app, go to **Drawer → Settings → Startup & Runtime Diagnostics → Copy Log** and share the diagnostic report when reporting an issue.

---

Created & Developed by Abhay Gaikwad ♥️
