# Claude Code Session Handoff — DFX / JROS Flutter Refactor

Last updated: 2026-08-06

This file exists so a **new chat window** can resume this work with full context, without re-deriving it from scratch. Paste/reference this file at the start of a new session.

---

## 1. What this project is

- `lib/` — a Flutter app for "JROS", a jewellery/gold-savings-scheme business app (calculators, schemes, digital passbook, payments, shop/catalogue, profile, auth).
- `backend/` — a separately-built FastAPI backend (also branded JROS / "DFX Solution Enterprise SaaS API") that was originally built for a **Next.js frontend that does not exist in this repo**. It is **not currently integrated** with the Flutter app. See section 5.

---

## 2. Flutter refactor — COMPLETE

### Original state
`lib/main.dart` was a single monolithic file, **16,612 lines**, containing the entire app (all screens, models, widgets, theme, static "stores" acting as ad-hoc shared state).

### Goal
Pure structural refactor into a multi-file architecture:
- No behavior change (UI, business logic, navigation, constructors preserved exactly).
- No state-management library introduced (no Provider/Riverpod/BLoC/GetX) — kept imperative `Navigator.push(MaterialPageRoute(...))` and `setState`.
- Verified after every phase with `flutter analyze` (0 errors) and `flutter build web`.

### Phases (all completed, each explicitly authorized by user before proceeding)

| Phase | Scope | Result |
|---|---|---|
| 1 | Theme + utils | `lib/theme/jros_colors.dart`, `lib/utils/formatters.dart` |
| 2 | Models + data stores | `lib/models/{user_model,scheme_models,payment_models,product_models}.dart`; `lib/data/{scheme_store,support_store,payment_store,passbook_store,notification_store}.dart` |
| 3 | Reusable widgets | `lib/widgets/{premium_product_card,metal_tab_content,filter_bottom_sheet,sticky_toolbar_delegate}.dart` |
| 4A | Calculator screens | `lib/screens/calculators/*.dart` (6 files) |
| 4B | Profile + support screens | `lib/screens/profile/*.dart` (11 files) |
| 4C | Shop/catalogue screens | `lib/screens/shop/*.dart` (7 files) |
| 4D | Schemes + payments screens (high-risk: payment/store mutation logic) | `lib/screens/schemes/*.dart` (5), `lib/screens/payments/*.dart` (6) |
| 4E | Dashboard/home screens | `lib/screens/dashboard/*.dart` (5: `main_navigation.dart`, `home_screen.dart`, `live_rates_screen.dart`, `branch_locator_screen.dart`, `refer_earn_screen.dart`) |
| 4F | Auth/onboarding screens (final extraction) | `lib/screens/auth/*.dart` (6: `splash_screen.dart`, `welcome_screen.dart`, `language_screen.dart`, `auth_screen.dart`, `otp_screen.dart`, `role_selection_screen.dart`) |
| 5 | Stabilization/cleanup/audit (not extraction) | Safe analyzer fixes only (const additions), `dart format`, import cleanup, documentation + health report |

### Final state of `lib/main.dart`
Reduced to **31 lines**: just imports, `void main() { runApp(const JROSApp()); }`, and `class JROSApp extends StatelessWidget` (the `MaterialApp` root, `home: const SplashScreen()`).

**62 files total** across the new domain-based folder structure. Zero duplicate classes. Zero unused/duplicate imports. Only one pre-existing, intentional, navigation-driven circular import left (flagged, not fixed — see below).

### Notable mid-refactor corrections
- **Phase 4C**: Almost broke `LiveRatesScreen` by removing `models/product_models.dart` import from `main.dart` on the assumption it was unused — `flutter analyze` caught it immediately (15 errors). Re-added. **Lesson: never assume an import is dead — always verify with the analyzer.**
- **Phase 4E**: I initially started this phase using my own guessed folder split (`lib/screens/rates/` for LiveRates/BranchLocator/ReferEarn, separate from `dashboard/`) before the user's detailed instructions arrived. **User explicitly corrected this** — all 5 dashboard-domain files must live under `lib/screens/dashboard/`, no separate `rates/` folder. Fixed by moving the files and deleting the empty `rates/` dir.
- **Phase 4F**: `profile_screen.dart` had a lingering `import '../../main.dart'` (kept only for `WelcomeScreen`) that broke once `WelcomeScreen` moved to `screens/auth/`. Fixed with a direct import — this also eliminated the last circular import to `main.dart` project-wide.

### Explicit constraints that must keep being honored in any follow-up work
- Don't introduce Provider/Riverpod/BLoC/GetX or named routes/GoRouter.
- Don't auto-apply deprecated-API renames (e.g. `activeColor` → `activeThumbColor`) unless behavior is guaranteed identical — declined this in Phase 5 because Flutter's rename isn't guaranteed visually identical (thumb-only vs thumb+track coloring) without manual visual verification.
- Don't remove "dead code" without explicit confirmation it's unused.
- Always verify import removals via grep/analyzer before deleting, never assume.

### Known, deliberately-unfixed items (flagged across phases, out of scope unless user asks)
- `activeColor` → `activeThumbColor` deprecation — needs visual verification first.
- `_isSearching` / `_StickyToolbarDelegate` — confirmed dead code, not removed (never got explicit go-ahead to delete).
- Duplicated helper logic (`_formatCurrency`, `_buildSectionLabel`, `_buildDropdownContainer`, `_buildDetailRow`) repeated across several calculator/profile/schemes files — flagged as technical debt, not consolidated.
- One remaining circular import: `schemes_list_screen.dart` ↔ `digital_passbook_screen.dart` — flagged, not fixed.
- `WishlistScreen` mock-data isolation bug — flagged repeatedly, never in scope to fix.

### Verification method used throughout
`flutter analyze` (0 errors required) + `flutter build web` after every phase as a compile-verification proxy. **No interactive browser-automation tooling is available in this environment**, so manual `flutter run` / visual click-through verification could not be performed by Claude — this was disclosed transparently at each phase rather than claimed as done.

---

## 3. Phase 5 audit/health report — COMPLETE

Delivered: full project audit (imports, dead code, duplicate logic, circular imports), a formatting pass, import cleanup, a documentation report, and a final project health report (scored 1–10 across dimensions). This was explicitly **not** a refactor phase — no behavior-affecting changes were made beyond safe const additions and formatting.

---

## 4. `backend/` folder — analyzed, read-only, NOT integrated with Flutter app

User added this folder mid-session and asked for a full read-only analysis ("tell me everything about the folder"). No files were modified.

### What it is
A fully-built FastAPI backend, also for a "JROS"/DFX Solution gold-savings-scheme business domain, but **architecturally independent from `lib/`**:

- **Stack**: FastAPI, SQLAlchemy 2.0 async, Alembic, Pydantic v2, JWT auth (access + rotating refresh tokens), RBAC, multi-tenant SaaS design (`tenant_id` isolation), Supabase Postgres (falls back to local SQLite `jros_dev.db` / local disk storage when unset), pytest test suite.
- **Entry point**: `backend/app/main.py` — FastAPI app w/ lifespan DB check, CORS, security headers middleware, custom exception handlers (`JROSException`, validation errors, global fallback), routers mounted under `/api/v1`, `/docs` + `/redoc`, `/media` static mount for local file uploads.
- **Config**: `backend/app/core/config.py` — `Settings` (pydantic-settings), reads `.env` (only `.env.example` present in this repo copy, so no live secrets committed here). Notable: `ALLOWED_ORIGINS` defaults to `localhost:3000`/`8000` (Next.js-style dev ports), `FRONTEND_URL` defaults to `http://localhost:3000` — confirms it targets a Next.js frontend.
- **API modules** (`backend/app/api/v1/router.py`): health, auth, customer, goldrate, scheme, enrollment, passbook, payment, report, audit, superadmin, catalogue (Catalogue Studio / Module 20 — design/PDF/QR generation via `reportlab`, `qrcode`, `opencv-python-headless`, `Pillow`).
- **Models** (`backend/app/models/__init__.py`): `Tenant`, `Subscription`, `Role`/`Permission`/`RolePermission`, `User`, `RefreshToken`, `PasswordResetToken`, `EmailVerificationToken`, `KYCRecord`, `UserAddress`, `Branch`, `AuditLog`, `GoldRate`, `Scheme`, `SchemeEnrollment`, `PassbookEntry`, `Payment`, `Product`/`ProductImage`/`CatalogueDesign`.
- **Dev history**: `backend/SESSION_HANDOFF.md` (1,190 lines) — its own separate dev handoff log for backend-only work (modules built, test credentials, known bugs fixed, known gaps). This is a **different document for a different purpose** than this file — don't conflate them.
- **Stray artifact**: `backend/.eslintrc.json` contains `{"extends": "next/core-web-vitals"}` — leftover from a monorepo that used to include the Next.js frontend, now absent from this repo.
- **Referenced but missing**: a `docs/` folder mentioned in the handoff doc isn't present here.

### Open decision for the user (not yet answered)
Whether to:
(a) investigate API-shape integration feasibility between this backend and the Flutter app's screens, or
(b) leave the backend archived/unused for now.

**No action has been taken on this — awaiting user direction.**

---

## 5. Conversation housekeeping notes

- User previously asked "is this the final report??" twice — once about the Phase 5 audit deliverable (confirmed yes, complete), once about the backend-folder analysis (clarified: that was a separate one-off analysis, not part of Phase 5, and is complete for what was asked; offered to go deeper on specific backend files/flows or check integration feasibility if wanted).
- This handoff file was requested explicitly so a new chat window could continue without re-deriving the above context.
