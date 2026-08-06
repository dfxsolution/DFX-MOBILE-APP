# DFX Solution / JROS Enterprise SaaS — Complete Project Context

**Purpose of this file**: a single, high-level document that lets any future developer, Claude session, ChatGPT session, or engineer understand this project's purpose, architecture, build history, current status, hard rules, and next step — without needing the rest of this conversation. `SESSION_HANDOFF.md` (module-by-module build log, ~1200+ lines) is untouched and remains the detailed record; this file is the map that points into it.

**Last updated**: 2026-08-06, after Phase 6C implementation (verification in progress — see §7).

---

## 1. Project Overview

**DFX Solution / JROS ("Jewellery Relationship Operating System")** is a white-label, multi-tenant SaaS platform that lets jewellers (tenants) run digital gold-savings schemes under their own brand. Business model: DFX Solution → Jeweller (tenant) → Consumer. DFX never touches physical gold or sells directly to consumers.

Core capabilities: customer gold-savings scheme enrollment, digital passbook, payment tracking, KYC verification, a customer product catalogue with wishlist, a customer support ticketing system, a customer dashboard, and a full admin/vendor side (scheme management, catalogue/marketing studio, reports & analytics, staff management) plus a platform-level SuperAdmin layer (tenant provisioning, audit logs, platform analytics).

**Architecture**:

```
Backend:
  FastAPI
  SQLAlchemy 2.0 (async)
  Alembic
  PostgreSQL (Supabase, live — no local/Docker DB)
  JWT Authentication (access + rotating refresh tokens)
  pytest (runs against the live Supabase DB, no mocking)

Frontend:
  Next.js Admin Portal (separate repo/codebase — the vendor/admin dashboard)
  Flutter Customer App (this repo's root — lib/, android/, ios/, web/)
```

The Flutter app and the FastAPI backend live in the same working tree (`DFX/` at repo root = Flutter app, `DFX/backend/` = FastAPI backend) but were originally built somewhat independently — the backend was originally designed against a Next.js frontend, and connecting it to this Flutter app is an explicit, still-in-progress integration effort (see `CLAUDE_SESSION_HANDOFF.md` at the repo root for the Flutter-side refactor history and the Flutter↔backend integration planning).

---

## 2. Backend Architecture

Every module in this backend follows the same layered pattern, without exception:

```
Model (SQLAlchemy)
      ↓
Repository (thin, tenant-scoped data access — no business logic)
      ↓
Service (business logic, validation, audit logging on writes)
      ↓
Schema (Pydantic request/response DTOs)
      ↓
API Endpoint (FastAPI route — auth dependency, calls service, wraps in envelope)
      ↓
Tests (repository + service + api layers, always all three)
```

- `app/models/` — SQLAlchemy ORM tables.
- `app/repositories/` — one file per domain, static methods, tenant-scoped queries only, no business rules.
- `app/services/` — business logic, orchestrates repositories, owns audit logging (writes only, never reads), raises the shared exception types.
- `app/schemas/` — Pydantic DTOs, one file per domain, admin-facing responses are richer (include derived names via eager-loaded relationships), customer-facing responses are lean (no `tenant_id`, no internal actor IDs).
- `app/api/v1/endpoints/` — one file per domain, thin — decode nothing itself, just wires the auth dependency and calls the service.
- `app/api/v1/router.py` — every endpoint module is registered here.
- `alembic/versions/` — one migration per schema change, chronological, reversible.
- `tests/{api,services,repositories}/` — mirrors the same domain-file split.

**New modules must follow this exact structure — this has been enforced without exception across every phase (Phase 6A, 6B, 6C) and is not open for reinterpretation per-module.**

---

## 3. Authentication & Security

- **JWT**: `HTTPBearer`, HS256, access + rotating refresh tokens. Payload carries `sub` (user id), `tenant_id`, `role`.
- **Password hashing**: bcrypt via `app/core/security.py`'s `hash_password`/`verify_password` — every module that needs password hashing imports these two functions; none reimplement hashing.
- **RBAC roles**: `SuperAdmin`, `Admin`, `Staff`, `Customer` (`app/core/constants.py`).
- **Key dependencies** (`app/permissions/dependencies.py`): `get_current_user` (any authenticated active user, sets tenant context), `require_admin_only` (Admin role exactly — excludes Staff, Customer, **and SuperAdmin**), `require_superadmin`, `require_permission(code)`.

**Hard security rules, enforced in every module so far**:
- Tenant isolation is mandatory — every repository query filters by `tenant_id`; every service method checks `if not current_user.tenant_id: raise ForbiddenException(...)` first.
- Customers get 404 (never 403) for resources that exist but aren't theirs or belong to another tenant — never leak resource existence.
- Admins can create Staff accounts but **can never create Admin or SuperAdmin accounts** — enforced structurally (the staff-creation request schema has no role field at all, not just a runtime check) as of Phase 6C.
- Never bypass `get_current_user`/`require_admin_only`/`require_superadmin` — no endpoint reimplements auth inline.

**Files that must not be modified casually** (touching these requires explicit, separate approval — every phase since 6A has treated these as off-limits by default):
```
app/services/auth_service.py
app/core/security.py
JWT creation/decoding logic
app/permissions/dependencies.py (RBAC dependencies)
```

---

## 4. Completed Modules

| Module | Status |
|---|---|
| Authentication (login/refresh/logout/forgot-reset-password/email-verify) | Completed |
| Customer Profile | Completed |
| Address Management | Completed |
| KYC (identity verification + document metadata) | Completed |
| Gold Rate | Completed |
| Schemes (admin CRUD + customer browse) | Completed |
| Enrollment | Completed |
| Passbook (read-only ledger) | Completed |
| Payments (admin manual entry + customer read) | Completed |
| Support System (tickets/messages/FAQs, customer + admin) | Completed |
| Customer Catalogue (read-only, + price/weight filters) | Completed |
| Wishlist | Completed |
| Customer Dashboard | Completed |
| Admin Customer Management | Completed — verification pending (§7) |
| Admin Staff Management | Completed — verification pending (§7) |
| Vendor/Tenant Self-Service Profile | Completed — verification pending (§7) |
| Admin Reports & Analytics | Completed |
| Admin Dashboard | Completed |
| SuperAdmin Platform (tenant mgmt, provisioning, audit logs) | Completed |
| Catalogue/Marketing Studio (admin product+image+Design Studio) | Completed |
| Export Infrastructure (CSV/Excel/Markdown) | Completed |

**Not built** (see §8 for what's explicitly off-limits, §10.7 in `SESSION_HANDOFF.md` for the full known-gaps list): payment gateway, OTP, Google/Apple login, real notification system, referral program, redemption/maturity payout logic, KYC document real storage upload.

---

## 5. Phase 6A Completion Record

**Status: VERIFIED**

Implemented (all additive, zero changes to auth/payments/admin catalogue):

**Support** — Customer: `POST /customer/support/tickets`, `GET /customer/support/tickets`, `GET /customer/support/tickets/{id}`, `POST /customer/support/tickets/{id}/messages`, `GET /customer/support/faqs`. Admin: `GET /admin/support/tickets`, `PUT /admin/support/tickets/{id}`.

**Customer Catalogue** (read-only, separate from admin Catalogue Studio) — `GET /customer/catalogue/products`, `GET /customer/catalogue/categories`, `GET /customer/catalogue/search`, `GET /customer/catalogue/products/{id}`.

**Wishlist** — `POST /customer/wishlist/{product_id}`, `DELETE /customer/wishlist/{product_id}`, `GET /customer/wishlist`.

**Customer Security additions** — `PUT /customer/change-password`, `POST /customer/kyc/documents` (metadata only, no upload).

**Testing result**: 159 passed, 0 failed, 0 skipped, 2 fixture errors, 161 warnings, ~32 min against live Supabase. The 2 errors are `TestAdminListKYC`/`TestApproveKYC`'s `superadmin_role_returns_403` tests, both pre-existing (Module 11, not Phase 6A) and both failing at fixture setup — `conftest.py`'s `superadmin_user` fixture can't find a seeded SuperAdmin row in this particular database. **Not caused by Phase 6A** — an environment/seed-data gap (`core/seed.py` apparently never run against this DB).

Migration `b66741d7c121` applied and confirmed at head. Server starts cleanly, Swagger lists all new routes, `/health` responds.

---

## 6. Phase 6B Completion Record

**Status: VERIFIED**

**Dashboard endpoint**: `GET /api/v1/customer/dashboard` — single-call aggregation of profile, gold rate, scheme/enrollment summary, recent passbook activity, recent payments, wishlist count, open support ticket count, and featured products.

**Created**: `app/schemas/dashboard.py`, `app/services/dashboard_service.py`, `app/api/v1/endpoints/dashboard.py`.
**Modified**: `app/repositories/passbook_repository.py` (+2 methods: `get_recent_entries_for_customer`, `get_gold_totals_for_customer`), `app/api/v1/router.py`.

**Testing result**: 22 passed, 0 failed, 0 skipped, 0 errors, 9 warnings, ~9 min against live Supabase.

**Two decisions made before implementation, per explicit instruction**:
- **Gold accumulation is lifetime-accurate** — a dedicated `SUM()`/`COUNT()` repository method, never derived from the bounded "recent entries" window.
- **Notifications are not implemented.** The response includes the tile shape (`notifications: {unread_count}`) but `unread_count` is always `null` — an honest "not available" marker, never a fabricated `0`. No `Notification`/`NotificationPreference` model exists anywhere in this codebase. **Do not fabricate notification data in any future module** — either build the real system or keep returning `null`.

---

## 7. Current Phase — Phase 6C

**Status: IMPLEMENTATION COMPLETE — VERIFICATION IN PROGRESS (2 known test failures, root cause diagnosed, fix not yet applied)**

Goal: close four confirmed, low-risk backend gaps (Admin Customer Management, Admin Staff Management, Vendor/Tenant Self-Service Profile, Catalogue price/weight filters) — all additive, no schema risk, no business-rule invention.

### Admin Customer Management — implemented
`GET /admin/customers` (paginated, searchable, own-tenant only), `GET /admin/customers/{id}` (profile + KYC status + enrollment count + total invested, composed from existing `EnrollmentRepository`/`PaymentRepository` methods — no new aggregation queries). Added to the existing `customer.py`/`customer_service.py`/`schemas/customer.py` chain (not a new file family), matching where admin KYC routes already live.

### Admin Staff Management — implemented
New files: `app/schemas/staff.py`, `app/services/staff_service.py`, `app/api/v1/endpoints/staff.py`. `GET /admin/staff`, `POST /admin/staff`, `PUT /admin/staff/{id}/status`. **`StaffCreateRequest` has no role field at all** — Staff role is hardcoded server-side, so there is no input path that could create an Admin or SuperAdmin account. Repository methods added to the existing `CustomerRepository` (no new repository file).

### Vendor/Tenant Self-Service Profile — implemented
`GET /admin/tenant/profile`, `PUT /admin/tenant/profile` — reuses the 5 existing nullable `Tenant` columns from Module 29 (`contact_email`, `contact_phone`, `gst_number`, `brand_color`, `logo_url`). **No migration** — pure additive write endpoint. `tenant_id` is never accepted from the request body, always `current_user.tenant_id`. Uniqueness pre-checked (contact_email/phone/gst are DB-unique) before write, raising `ConflictException` (409) rather than a raw `IntegrityError`.

### Customer Catalogue Filters — implemented
`price_min`, `price_max`, `weight_min`, `weight_max` — all optional, all default `None`, fully backward compatible (omitting them behaves exactly as the pre-Phase-6C endpoint did). Invalid ranges (`min > max`) raise `ValidationException` (400).

### Testing result (this run — NOT yet clean)
**128 passed, 2 failed, 0 skipped, 0 errors, 73 warnings, ~37 min against live Supabase.**

**Both failures are a test-code bug, not an application bug**: `tests/api/test_staff.py::TestCreateStaff::test_created_user_has_staff_role_only` and `tests/services/test_staff_service.py::TestCreateStaff::test_created_row_has_staff_role` both query `User` joined with `Role` without eager-loading the `role` relationship, then access `row.role.name` afterward — this triggers a lazy-load that SQLAlchemy's async driver cannot perform outside a greenlet context (`sqlalchemy.exc.MissingGreenlet`). The actual `POST /admin/staff` call itself succeeds (`201 Created` confirmed in the test log) — only the test's own verification query is broken.

**Fix required** (not yet applied — code changes were out of scope for the task that produced this document): add `.options(joinedload(User.role))` to the `select(User).join(Role, ...)` query in both test files. This is a test-only change, `app/repositories/customer_repository.py`'s actual `get_staff_by_tenant`/`get_staff_by_id_for_tenant`/`create_staff_user` methods already correctly use `joinedload(User.role)` (confirmed by reading the repository source) — the bug is isolated to these two test assertions, nowhere else.

**Migration**: none created — Phase 6C required zero schema changes, confirmed correct.

**Backend was pushed to `https://github.com/digitalfasi/Jros-Mobile-App` (branch `main`, commit `0974e35`) with Phase 6C's code included, before this test run's failures were known.** The pushed code is functionally correct (per the analysis above); only the test assertions need fixing.

---

## 8. Explicitly Forbidden Changes (without separate approval)

```
Authentication / JWT / RBAC logic
Payment gateway (Razorpay/Stripe/etc.)
OTP
Google Login
Apple Login
Notifications (real system)
Referral system
Redemption / maturity payout logic
KYC document real storage upload
```

None of these have been built. Do not add any of them as a side effect of another task — each needs its own explicit scope approval, per every phase's instructions so far.

---

## 9. Testing Standards

Every new feature requires all three layers:
- **Repository tests** — query correctness, tenant scoping.
- **Service tests** — business logic, empty states, edge cases.
- **API tests** — authorization, tenant isolation, response shape, validation.

Must always include: authorization tests (401/403), tenant isolation tests (a second tenant's Admin must never see/affect the first tenant's data), validation tests (invalid input → 400/422), empty-state tests (a brand-new tenant/customer with no data gets a zeroed/empty structure, never an error).

**Testing methodology**: pytest runs against the **live Supabase DB** — no test DB, no mocking. This is slow (10–40+ min per module) and the established policy (since "Module 8" in `SESSION_HANDOFF.md`) is to run **only the new/changed module's own tests**, not a full regression sweep, unless explicitly asked.

---

## 10. Development Rules

**Always**:
- Inspect the actual current repository state before creating files or assuming something is missing — never rely solely on a prior report or this document without verifying against real code first (this document itself can go stale).
- Reuse existing patterns and existing repository/service methods wherever they already cover the need (e.g. Phase 6B's dashboard reused `EnrollmentRepository`/`PaymentRepository` as-is; Phase 6C's admin customer detail did the same).
- Preserve the `StandardSuccessResponse{success, message, data, meta}` envelope and the existing error envelope — never invent a new response shape.
- Preserve tenant isolation and RBAC exactly as established.

**Never**:
- Invent business rules (GST/fees/discounts/redemption terms/referral rewards) — if something is ambiguous or undecided, build the extension point and flag it, don't guess.
- Modify unrelated modules as a side effect of an approved task.
- Create migrations unless a genuine schema change is required — prefer existing tables/columns (Phase 6B and three of Phase 6C's four features required zero migrations).

---

## 11. Current Next Step

1. Fix the two Phase 6C test-code bugs (`joinedload(User.role)` missing in two test queries — see §7 for exact locations and root cause). This is a test-only change.
2. Re-run only `tests/api/test_staff.py` and `tests/services/test_staff_service.py` to confirm the fix (not the full Phase 6C suite again — those other 128 tests already passed and don't need re-running).
3. Update this document's §7 status to `VERIFIED` with the corrected test count, and update `SESSION_HANDOFF.md`'s Phase 6C section the same way.
4. Push the fix.
5. Wait for explicit approval before starting any further phase — nothing beyond Phase 6C's four approved features has been authorized.

---

*See `SESSION_HANDOFF.md` for the complete module-by-module build history (Modules 1–33) and every business-logic decision's full reasoning. This document is the map; that document is the territory.*
