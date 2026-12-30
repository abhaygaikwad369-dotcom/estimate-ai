# ESTIMATE AI — Google Play Store Submission Package (`v2.1.0`)

> **Important Status Note:** The signed Android App Bundle (`estimate-ai-release.aab`) is built, verified, and ready for upload to Google Play Console. **Play Store publication is NOT complete until Google reviews and approves the release.**

---

## 1. App Identity & Technical Configuration

- **App Title:** `ESTIMATE AI`
- **Package Name / Application ID:** `com.estimateai.app`
- **Current Version:** `2.1.0` (`versionCode: 5`)
- **Min SDK:** `24` (Android 7.0)
- **Target / Compile SDK:** `36` (Android 16 — meets current Play Console API 36 requirement)
- **ABI Support:** `arm64-v8a`, `armeabi-v7a`, `x86_64` (16 KB page-size aligned via `zipalign -c -P 16 4`)
- **AAB File:** `releases/android/aab/estimate-ai-release.aab` (`55,400,511` bytes / `52.8 MB`)
- **AAB SHA-256:** `9d6a595e4ed7a7926954556428ff2e8381303a1b5c89f45520b3c8429f7fd55a`
- **Upload Key Certificate SHA-256:** `0fc5861247ade486fca43b2f7adcd43f87a8acb819b540b465eea0088d8e5200` (RSA 2048)
- **Category Recommendation:** **Productivity** or **Business** (secondary tags: Construction, Calculator, Interior Design)
- **Privacy Policy URL:** https://estimate-ai-portal-877129088835.asia-southeast1.run.app/privacy
- **Terms of Service URL:** https://estimate-ai-portal-877129088835.asia-southeast1.run.app/terms
- **Support Email:** `<add your verified developer support email before submitting>`
- **Developer Credit:** `Created & Developed by Abhay Gaikwad`

---

## 2. Store Listing Copy

### Short Description (max 80 chars)
`Construction & interior estimator with 8 themes, AI Studio, BOQ & PDF.`

### Full Description
```text
ESTIMATE AI helps homeowners, contractors, civil engineers, architects, and interior designers plan projects, design rooms, and calculate structured construction, interior, and exterior cost estimates on Android.

KEY FEATURES
• 8 Customisable Themes: Premium Light, Premium Dark, Architectural, Luxury Gold, Modern Blue, Nature Green, Minimal Grey, and AMOLED Black — with Live Preview, accent overrides, font scaling, text styles, and System Auto mode.
• Complete AI Interior Design Studio: 22 room/commercial workspaces, 16 design styles with curated 4-color palettes, offline Before/After concept visualiser, unit-converting Room Dimension Calculator (ft/in/m/mm, sq ft/sq m), 48 editable interior materials, and 16-category 4-tier (Budget/Standard/Premium/Luxury) cost breakdowns.
• Full Construction & Project Suite: 30 trades, 12-category Material Database, 15 formula-based Engineering Calculators, 59 Structure Types, Project Notes notebook, BOQ Generator, Labour Calculator, and offline AI Estimation Assistant.
• 11 PDF Report Types: Project, Cost, BOQ, Material List, Labour, Interior, Interior Design Concept (with colour swatches), Exterior, Progress, Expenditure, and Site Inspection reports, plus Excel CSV export and shareable summaries.
• Offline-First & Private: All projects, BOQs, notes, concepts, and theme preferences persist locally on device with one-tap Delete All Local Data control.

PRIVACY & SECURITY
• Only android.permission.INTERNET is requested (used solely for user-initiated HTTPS health and certificate-pinned update checks).
• Android cloud backup and cleartext HTTP traffic are disabled.
• Estimates and visualisations are preliminary planning aids, not working construction drawings or binding contractor quotes.

Created & Developed by Abhay Gaikwad
```

---

## 3. Release Notes (`v2.1.0` — Build `5`)
```text
• Added 8 signature themes with live preview-before-apply, accent overrides, font scaling & system auto mode.
• Added complete AI Interior Design Studio: 22 room workspaces, 16 styles, offline Before/After concept preview, unit-converting room calculator, 48 editable materials & 16-category 4-tier cost breakdowns.
• Upgraded Home Dashboard (5 KPI cards, 6 quick actions, favourites, progress bar) and 5-tab navigation (Home, Projects, AI Studio, Estimates, Profile).
• Added Interior Design Concept PDF report (11 report types total).
• Hardened download portal streaming with exact HEAD/Range Content-Length and Cloud Run 32 MiB compatibility.
```

---

## 4. Play Console Checklist & Required Assets

Before clicking **Submit for Review**, prepare in Google Play Console:
- [ ] **App Icon:** 512×512 PNG (export from `android/app/src/main/res/drawable/ic_launcher_foreground.xml` over `#061022`).
- [ ] **Feature Graphic:** 1024×500 PNG (navy & gold brand banner).
- [ ] **Phone Screenshots:** 2–8 screenshots captured from a real Android device (Dashboard, AI Studio Visualiser, Theme Customiser, BOQ Generator, Room Calculator, PDF Reports).
- [ ] **Data Safety Form:** Declare *No data collected or shared off-device* for the current offline-first standalone build (update declarations before adding Firebase Auth/Firestore or cloud Vision AI).
- [ ] **Content Rating Questionnaire:** Complete IARC questionnaire (expected **Everyone / PEGI 3**).
- [ ] **App Access Instructions:** No login wall required in this build (`All functionality accessible without special credentials`).
- [ ] **Permissions Justification:** Only `android.permission.INTERNET` for HTTPS backend health/update checks.
- [ ] **Account / Data Deletion:** Local-only profile & workspace data — erased in-app via **Profile → Delete All Local Data** (no remote server accounts exist in this standalone build).
- [ ] **Testing Requirement:** Complete Play Console's Internal / Closed Testing requirements (12+ opted-in testers for 14 days for personal developer accounts created after Nov 2023) before requesting Production access.
