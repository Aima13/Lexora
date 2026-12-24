# LEXORA — AI-Powered Legal Case Preparation & Evidence Intelligence Platform

A full-stack Flutter mobile application + Node.js/Express REST API + MongoDB Atlas + Google Gemini multi-agent backend for everyday legal dispute case preparation.

Design faithfully follows `Lexora mobile app design.html` (Navy `#172B4D`, Warm Ivory `#F7F6F2`, Muted Gold `#B89A63`, Manrope headings, Inter body, crisp minimal L-mark logo with folded gold corner).

---

## Project Structure

```
c:\scd lab final\
├── Lexora mobile app design.html   # Primary UI/UX design reference (25 screens)
├── backend/                        # Node.js + Express + MongoDB + Gemini + OCR + PDFKit
│   ├── .env.example                # Environment variable template
│   ├── package.json
│   └── src/
│       ├── server.js               # REST API entry point
│       ├── config/                 # Env validation & MongoDB connection
│       ├── models/                 # 13 Mongoose schemas (Users, Cases, Documents, Facts, Evidence, TimelineEvents, AgentTasks, Reports, LawyerReviews, Payments, Notifications, LegalSources, PasswordResetTokens)
│       ├── middleware/             # JWT auth, role guard, multer upload limits, error handling
│       ├── knowledge/              # Curated Pakistan legal framework sources (no invented citations)
│       ├── services/
│       │   ├── geminiService.js    # Google Gemini API + JSON validation + prompt-injection framing
│       │   ├── ocrService.js       # PDF text extraction + Gemini Vision / Tesseract OCR
│       │   ├── legalRetrievalService.js # Indexed passage retrieval (RAG)
│       │   ├── agentOrchestrator.js     # 8-agent backend state machine with retries & task logs
│       │   ├── pdfReportService.js # Branded Lexora PDF report generator
│       │   └── caseHelpers.js      # Real database-derived progress tracking
│       ├── routes/                 # auth, cases, intake, documents, ai, reports, reviews, subscription, notifications
│       └── tests/                  # Automated service tests
└── lexora_app/                     # Flutter Android app (all core workflows & design tokens)
    └── lib/
        ├── core/                   # Theme, API client (Dio + secure storage), AppConfig
        ├── models/                 # Dart data models
        ├── providers/              # AuthProvider, CaseProvider (Provider)
        ├── widgets/                # Lexora logo mark (CustomPainter), components
        └── screens/                # Splash, Onboarding (3 slides), SignIn, SignUp, ForgotPassword, Home, My Cases, Global Documents, Notifications, Profile, 2-step New Case, AI Intake Chat, 6-tab Case Workspace, Document Detail, Missing Info, Lawyer Review, Pricing, Sandbox Receipt
```

---

## Backend Setup

1. Install dependencies:
   ```bash
   cd backend
   npm install
   ```
2. Copy `.env.example` to `.env` and fill in your credentials:
   - `MONGODB_URI`: Your MongoDB Atlas connection string
   - `JWT_SECRET`: Strong random secret
   - `GEMINI_API_KEY`: Google Gemini API key (for live AI intake, document analysis, agents)
   - Optional: `SMTP_*` for Forgot Password emails; `STRIPE_SECRET_KEY` for live checkout (defaults to `sandbox`)
3. Run tests:
   ```bash
   npm test
   ```
4. Start the server:
   ```bash
   npm start
   ```
5. Check integration status:
   `GET /api/health` returns honest live status for MongoDB, Gemini AI, SMTP, and payment mode.

---

## Main API Endpoints

- **Auth:** `POST /api/auth/register`, `POST /api/auth/login`, `POST /api/auth/logout`, `GET /api/auth/me`, `PUT /api/auth/me`, `DELETE /api/auth/me`, `POST /api/auth/forgot-password`
- **Cases:** `POST /api/cases`, `GET /api/cases`, `GET /api/cases/:id`, `PUT /api/cases/:id`, `DELETE /api/cases/:id`
- **Intake:** `GET /api/cases/:id/intake`, `POST /api/cases/:id/intake/message`, `POST /api/cases/:id/intake/complete`
- **Documents:** `GET /api/documents`, `POST /api/cases/:id/documents`, `GET /api/cases/:id/documents`, `GET /api/documents/:docId`, `GET /api/documents/:docId/download`, `POST /api/documents/:docId/analyze`, `POST /api/documents/:docId/confirm`, `DELETE /api/documents/:docId`
- **AI Agents:** `POST /api/cases/:id/analyze`, `POST /api/cases/:id/reconstruct`, `POST /api/cases/:id/evidence-map`, `POST /api/cases/:id/gap-analysis`, `POST /api/cases/:id/legal-research`, `GET /api/cases/:id/agent-tasks`
- **Reports:** `POST /api/cases/:id/reports`, `GET /api/cases/:id/reports`, `GET /api/reports/:reportId`, `GET /api/reports/:reportId/download`
- **Lawyer Review:** `POST /api/cases/:id/review-request`, `GET /api/review-requests`
- **Billing (Sandbox):** `GET /api/subscription`, `POST /api/subscription/checkout`, `GET /api/payments`
- **Notifications:** `GET /api/notifications`, `POST /api/notifications/read-all`

---

## Building the Android APK

Build with your deployed **HTTPS** backend URL:
```bash
cd lexora_app
flutter build apk --release --dart-define=API_BASE_URL=https://your-deployed-backend.example.com/api
```
Output APK:
`lexora_app/build/app/outputs/flutter-apk/app-release.apk`

You can also change the backend URL live inside the app via the **server icon** on the Sign In screen or **Profile → Backend server**.

---

## Important Accuracy & Credentials Status

- **External credentials required for live cloud operation:** `MONGODB_URI`, `GEMINI_API_KEY`, deployed HTTPS backend URL, and optional `SMTP_*` / live payment gateway keys.
- **Honest fallbacks:**
  - Without `MONGODB_URI`, DB-backed routes return HTTP `503` (never fake auth).
  - Without `GEMINI_API_KEY`, OCR/PDF parsing and deterministic timeline/evidence/gap builders run and clearly label results as fallback mode requiring manual review.
  - Password reset honestly reports HTTP `501` when SMTP isn't configured.
  - Checkout clearly records `sandbox_succeeded` transactions (`TEST-xxxx`) and never charges or claims real payments.
  - Lawyer review requests clearly state demonstration mode (`pending_assignment`).
  - Legal knowledge base avoids invented section numbers/case citations and flags verification requirements.
