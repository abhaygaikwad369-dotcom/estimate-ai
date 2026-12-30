# ESTIMATE AI — Android Installation & Troubleshooting Guide

**Package ID:** `com.estimateai.app`  
**Minimum Android Version:** Android 7.0 (API 24)  
**Target Android Version:** Android 16 (API 36)  
**Official Download Page:** https://estimate-ai-portal-877129088835.asia-southeast1.run.app/download  
**Direct Same-Origin APK URL:** https://estimate-ai-portal-877129088835.asia-southeast1.run.app/estimate-ai-release.apk

---

## Step-by-Step Installation

1. Open the official download page above in **Google Chrome**, **Brave**, **Microsoft Edge**, **Firefox**, or **Samsung Internet**.
2. Tap **DOWNLOAD ESTIMATE AI APK**.
   - The file is served directly over HTTPS with the `.apk` extension, `application/vnd.android.package-archive` MIME type, exact `Content-Length`, and HTTP Range resume support.
   - If your connection drops mid-download, use your browser's **Resume** button or tap **Mirror 2 (GitHub CDN)** on the download page.
3. Wait until the download finishes completely (`~50 MB`). Do not open partial/incomplete files.
4. Tap the downloaded `estimate-ai-v*.apk` file from your notification bar or **Files** app.
5. If Android asks, enable **Install unknown apps** for **only** that browser or file manager.
6. Review the Android confirmation prompt and tap **Install** (or **Update** if upgrading from an earlier signed ESTIMATE AI release).
7. Open **ESTIMATE AI** from your app drawer.

> **Security & Google Play Protect Notice:** Android displays a standard warning when installing apps downloaded outside Google Play. Always check that the **SHA-256 checksum** on the download page matches your downloaded file. **Do not disable Google Play Protect.**

---

## Browser-Specific Notes

| Browser | What to Expect |
| :--- | :--- |
| **Google Chrome** | May show *"File might be harmful"*. Tap **Download anyway**, wait for completion, then open from **Downloads**. |
| **Brave Browser** | Our same-origin `/estimate-ai-release.apk` URL avoids cross-domain redirect blocking. If Brave Shields pauses the download, tap **Allow / Download**. |
| **Microsoft Edge** | If SmartScreen asks about APKs, confirm **Keep** after verifying you are on the official `estimate-ai-portal` HTTPS URL. |
| **Firefox for Android** | Supports paused/resumed downloads cleanly. Open the completed `.apk` from **Menu → Downloads**. |
| **Samsung Internet** | Supports resumable Range downloads. Grant *"Install unknown apps"* for Samsung Internet if prompted on first install. |

---

## Troubleshooting

- **"App not installed" / Package Conflict:** If you previously installed a differently signed test/debug build, uninstall the old build first (export any needed JSON snapshots beforehand), then install the official signed release APK. Official releases signed with cert SHA-256 `0fc5861247ade486fca43b2f7adcd43f87a8acb819b540b465eea0088d8e5200` upgrade in place.
- **Download stops halfway:** Switch between Wi-Fi and mobile data, tap **Resume**, or use **Mirror 2 (GitHub CDN)**.
- **Verify file integrity (optional, on computer/Termux):**
  ```bash
  sha256sum estimate-ai-release.apk
  ```
  Compare the output with the **SHA-256 Checksum** shown on the download page.
- **App opens offline:** All 30 trade calculators, Photo Prep room dimension tools, BOQ editing, JSON snapshot export, and PDF report generation work offline. Update checks and backend health checks show an honest offline message until connectivity returns.
- **Support / Diagnostics:** Inside the app, go to **More → Startup & Runtime Diagnostics → Copy Log** and share the diagnostic text when reporting an issue.
