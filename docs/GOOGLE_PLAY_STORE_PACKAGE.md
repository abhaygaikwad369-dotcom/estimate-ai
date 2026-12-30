# ESTIMATE AI — Google Play Store Submission Package

> **Important Status Note:** The signed Android App Bundle (`estimate-ai-release.aab`) is prepared and verified for upload to Google Play Console. **Play Store publication is NOT complete until Google reviews and approves the release.**

---

## 1. App Identity & Technical Configuration

- **App Title:** `ESTIMATE AI`
- **Package Name / Application ID:** `com.estimateai.app`
- **Current Version:** `1.0.2` (`versionCode: 3`)
- **Min SDK:** `24` (Android 7.0)
- **Target / Compile SDK:** `36` (Android 16 — meets Google Play's August 2026+ API 36 requirement)
- **ABI Support:** `arm64-v8a`, `armeabi-v7a`, `x86_64` (16 KB page-size aligned via `zipalign -c -P 16 4`)
- **Upload Key Certificate SHA-256:** `0fc5861247ade486fca43b2f7adcd43f87a8acb819b540b465eea0088d8e5200` (RSA 2048)
- **Category Recommendation:** **Productivity** or **Business** (secondary tags: Construction, Calculator)
- **Privacy Policy URL:** https://estimate-ai-portal-877129088835.asia-southeast1.run.app/privacy
- **Terms of Service URL:** https://estimate-ai-portal-877129088835.asia-southeast1.run.app/terms
- **Support Email:** `<add your verified developer support email before submitting>`

---

## 2. Store Listing Copy

### Short Description (max 80 chars)
`Construction, interior & exterior cost estimator with BOQ and PDF export.`

### Full Description
```text
ESTIMATE AI helps homeowners, contractors, civil engineers, architects, and interior designers calculate structured construction, interior, and exterior cost estimates right from Android.

KEY FEATURES
• 30 Trade Cost Calculators across Construction, Interior, and Exterior modules — including Residential, Commercial, Industrial, Civil & Concrete, Steel / TMT, Brickwork, Plastering, Labour, Electrical, Plumbing, Roofing, Waterproofing, Living Room, Bedroom, Modular Kitchen, Bathroom, False Ceiling, Flooring, Painting, Wardrobes, Furniture, Elevation, Landscaping, Compound Wall, Paving, and Outdoor Lighting.
• Interactive BOQ Builder with line-item search, editing, wastage %, contingency %, GST / tax %, and INR/USD currency toggle.
• Site / Room Measurement Helper (Photo Prep) to compute floor, ceiling, perimeter, net wall area after door/window deductions, and estimated 2-coat paint coverage.
• Client-Ready PDF Report Generation (%PDF verified) and instant WhatsApp/Email formatted estimate summary copy.
• In-Session Project Snapshots with JSON backup export.
• Light & Dark Themes plus built-in Startup & Runtime Diagnostics.
• Verified HTTPS Update Checker with signing certificate matching.

PRIVACY & SECURITY
• Calculations run offline on your device.
• Only android.permission.INTERNET is requested (used solely for user-initiated HTTPS health/update checks).
• Android cloud backup and cleartext HTTP traffic are disabled.
• Preliminary estimates are for planning only and require site measurement and contractor quotes before execution.
```

---

## 3. Permissions Justification

| Permission | Declared By | Justification |
| :--- | :--- | :--- |
| `android.permission.INTERNET` | App Manifest | User-initiated HTTPS checks to `/api/health` and `/api/update-check`. No background tracking or third-party ad SDKs. |
| `com.estimateai.app.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` | AndroidX Core | Standard platform isolation permission added automatically by AndroidX. |

No camera, microphone, location, contacts, or storage permissions are requested by this standalone release.

---

## 4. Data Safety Form Guidance (Current Standalone Build)

- **Does your app collect or share user data?** **No** (no accounts, analytics, advertising IDs, location, photos, or financial data leave the device in `v1.0.2`).
- **Is data encrypted in transit?** **Yes** (HTTPS/TLS only; cleartext traffic disabled via `network_security_config.xml`).
- **Can users request data deletion?** Since all project snapshots and BOQs are kept strictly in local session memory (nothing uploaded to a server), closing the app or deleting snapshots clears user data immediately. *(Update this declaration BEFORE adding Firebase Auth/Firestore or Vision AI uploads in a future version.)*

---

## 5. Content Rating Questionnaire & App Access

- **Violence / Sexual / Drugs / Gambling / UGC / Ads:** **No** across all categories (expected rating: **Everyone / PEGI 3 / USK 0**).
- **App Access:** *All functionality is available without special access* (no login wall in `v1.0.2`).

---

## 6. Release Notes (`v1.0.2`, Build `3`)

```text
• Repaired MainActivity launcher mismatch and adaptive icon resource recursion identified in v1.0.0 audit
• Added exponential-backoff retry and HTTPS backend health/latency checks
• Expanded catalog to 30 trades adding Steel / TMT, Brickwork, Plastering, and Labour Contracting
• Added navy & gold splash screen, Light/Dark themes, Photo Prep room calculator, saved snapshots, and runtime diagnostics
• Hardened Android security (allowBackup=false, HTTPS-only network config, v2+v3 signing, 16 KB page alignment)
```

---

## 7. Play Console Submission & Required Graphic Assets

Before submitting to production:
1. Create a **Google Play Console** account ($25 one-time fee) and complete identity verification.
2. Prepare store artwork (not yet generated in this CLI build):
   - **App icon:** `512 × 512` PNG (32-bit, no alpha) matching the navy & gold house mark.
   - **Feature graphic:** `1024 × 500` PNG/JPEG.
   - **Phone screenshots:** At least 2 screenshots (recommended 4–6 covering Calculator, BOQ & Saved, Photo Prep, and More/Diagnostics).
3. Enroll in **Play App Signing** and upload `estimate-ai-release.aab` (signed with your upload keystore — back up `estimate-upload-keystore.jks` securely off-VM).
4. **Personal developer account rule (Google Play 2024–2026):** Run a **Closed Testing** track with at least **12 opted-in testers for 14 continuous days** before applying for Production access.
5. Note: Never claim Play Store approval or public listing completion until Google Play Console reports **Published**.
