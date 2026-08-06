# Phase 6A — Backend Customer Feature Completion

**Status: VERIFIED.** Migration applied to the live Supabase DB, backend starts cleanly, Swagger/`/health` confirmed, and the full Phase 6A test suite ran with 159/161 passing (0 failed — the 2 errors are pre-existing, unrelated to this module; see §6). This document is a permanent record of what was added and how it was verified.

**Date**: 2026-08-06 (written), verified 2026-08-06
**Scope**: Customer Support System, Customer-facing Catalogue (read-only), Wishlist, Change Password, KYC Document metadata — per the Phase 6A spec. No changes to auth/JWT, payments, the admin catalogue module, or any existing API contract.

---

## 1. Verification summary

A working Python 3.11.9 venv and a real `.env` were provisioned after this document was first written (when neither was available). All verification steps below were then actually run — see §6 for the full log.

---

## 2. Files Created / Modified

### New files

```
app/models/support.py                          SupportTicket, SupportMessage, FAQ
app/models/wishlist.py                          WishlistItem
app/schemas/support.py
app/schemas/customer_catalogue.py
app/schemas/wishlist.py
app/repositories/support_repository.py
app/repositories/customer_catalogue_repository.py   (new — separate from admin's catalogue_repository.py, which is untouched)
app/repositories/wishlist_repository.py
app/services/support_service.py
app/services/customer_catalogue_service.py
app/services/wishlist_service.py
app/api/v1/endpoints/support.py
app/api/v1/endpoints/customer_catalogue.py
app/api/v1/endpoints/wishlist.py
alembic/versions/2026_08_06_1200-b66741d7c121_add_phase_6a_customer_feature_tables.py

tests/api/test_support.py
tests/api/test_customer_catalogue.py
tests/api/test_wishlist.py
tests/repositories/test_support_repository.py
tests/repositories/test_wishlist_repository.py
tests/services/test_support_service.py
tests/services/test_customer_catalogue_service.py
tests/services/test_wishlist_service.py
```

### Modified (existing files extended in place, not rewritten)

```
app/models/customer.py           + KycDocument model
app/models/__init__.py           + re-exports for the 4 new model classes
app/schemas/customer.py          + ChangePasswordRequest, KycDocumentSubmitRequest, KycDocumentResponse
app/repositories/customer_repository.py   + create_kyc_document()
app/services/customer_service.py          + change_password(), submit_kyc_document()
app/api/v1/endpoints/customer.py          + PUT /customer/change-password, POST /customer/kyc/documents
app/api/v1/router.py             + support, customer_catalogue, wishlist routers registered
tests/api/test_customer.py                + change-password / kyc-document tests
tests/services/test_customer_service.py   + change-password / kyc-document tests
SESSION_HANDOFF.md               + changelog line + full "§31 Module 31" section appended
```

**Untouched, as required**: `auth_service.py`, `core/security.py`'s JWT logic, `app/models/catalogue.py`, `app/schemas/catalogue.py`, `app/repositories/catalogue_repository.py`, `app/services/catalogue_service.py`, `app/api/v1/endpoints/catalogue.py`, the payment module, and every existing response envelope.

---

## 3. Database Changes

**Migration**: `b66741d7c121` (`add_phase_6a_customer_feature_tables`), `down_revision = 7a63facd02af` (the real, verified prior head — `add_tenant_contact_and_branding_fields`). Reversible — `downgrade()` drops everything in reverse order.

**Applied and confirmed**: `alembic upgrade head` ran cleanly; `alembic current` returns `b66741d7c121 (head)`. All 5 tables exist in the live Supabase DB.

| Table | Key columns | Constraints |
|---|---|---|
| `support_tickets` | id, tenant_id, user_id, ticket_number, subject, description, category, priority, status, created_at, updated_at | FK → tenants, users (CASCADE); unique `(tenant_id, ticket_number)`; indexes on tenant_id, user_id, status |
| `support_messages` | id, ticket_id, sender_id, message, created_at, updated_at | FK → support_tickets, users (CASCADE); index on ticket_id |
| `faqs` | id, tenant_id, question, answer, category, is_active, created_at, updated_at | FK → tenants (CASCADE); indexes on tenant_id, is_active |
| `wishlist_items` | id, tenant_id, user_id, product_id, created_at, updated_at | FK → tenants, users, products (CASCADE); unique `(user_id, product_id)`; indexes on tenant_id, user_id, product_id |
| `kyc_documents` | id, tenant_id, user_id, document_type, document_url, verification_status, created_at, updated_at | FK → tenants, users (CASCADE); indexes on tenant_id, user_id |

All string primary/foreign keys use the same `String(50)` ID convention as every existing table in this schema.

---

## 4. New API Endpoints

All under `/api/v1`. All follow the existing `StandardSuccessResponse{success,message,data,meta}` / error-envelope convention — no new envelope shape introduced.

### Support (Customer)
| Method | Path | Auth | Body |
|---|---|---|---|
| POST | `/customer/support/tickets` | JWT | `{subject, description, category, priority?}` |
| GET | `/customer/support/tickets` | JWT | — (own tickets only) |
| GET | `/customer/support/tickets/{ticket_id}` | JWT | — (own only, 404 not 403 if not theirs; includes messages) |
| POST | `/customer/support/tickets/{ticket_id}/messages` | JWT | `{message}` (own ticket only) |
| GET | `/customer/support/faqs` | JWT | — (active FAQs for tenant) |

### Support (Admin)
| Method | Path | Auth | Body |
|---|---|---|---|
| GET | `/admin/support/tickets` | `require_admin_only` | — (tenant-wide) |
| PUT | `/admin/support/tickets/{ticket_id}` | `require_admin_only` | `{status?, priority?}` |

### Customer Catalogue (read-only, separate from admin Catalogue Studio)
| Method | Path | Auth | Notes |
|---|---|---|---|
| GET | `/customer/catalogue/products` | JWT | `page`, `limit` (1–100), `search`, `category`, `sort` — paginated, `meta.pagination` in response |
| GET | `/customer/catalogue/categories` | JWT | distinct categories among active products |
| GET | `/customer/catalogue/search` | JWT | `q` (required) |
| GET | `/customer/catalogue/products/{product_id}` | JWT | full detail incl. images |

### Wishlist
| Method | Path | Auth | Notes |
|---|---|---|---|
| POST | `/customer/wishlist/{product_id}` | JWT | 409 if already present |
| DELETE | `/customer/wishlist/{product_id}` | JWT | |
| GET | `/customer/wishlist` | JWT | joined product info |

### Profile-adjacent (added into the existing customer.py chain)
| Method | Path | Auth | Body |
|---|---|---|---|
| PUT | `/customer/change-password` | JWT | `{old_password, new_password (min 8 chars)}` — verifies old hash, revokes existing refresh tokens, audit-logged |
| POST | `/customer/kyc/documents` | JWT | `{document_type, document_url}` — metadata only, no upload/storage integration |

**16 new endpoints total.**

---

## 5. Flutter Integration Mapping

| Flutter screen | New backend endpoint(s) |
|---|---|
| `SupportScreen` | `GET /customer/support/faqs`, links into the two below |
| `RaiseTicketScreen` | `POST /customer/support/tickets` |
| `MyTicketsScreen` | `GET /customer/support/tickets`, `GET /customer/support/tickets/{id}` |
| `FaqScreen` | `GET /customer/support/faqs` |
| `CatalogueScreen`, `CategoriesScreen` | `GET /customer/catalogue/products`, `GET /customer/catalogue/categories` |
| `SearchScreen` | `GET /customer/catalogue/search` |
| `ProductDetailsScreen`, `ProductShowcaseScreen` | `GET /customer/catalogue/products/{id}` |
| `WishlistScreen` | `POST/DELETE /customer/wishlist/{product_id}`, `GET /customer/wishlist` |
| `ChangePasswordScreen` | `PUT /customer/change-password` |
| `KycScreen` | `POST /customer/kyc/documents` (in addition to the pre-existing `POST/GET /customer/kyc`) |

---

## 6. Verification Log

| Check | Result |
|---|---|
| `alembic upgrade head` | **Passed** — applied cleanly; `alembic current` confirms `b66741d7c121 (head)` |
| Backend startup | **Passed** — `uvicorn app.main:app --reload` starts with no errors |
| Swagger UI | **Passed** — `/docs` loads, lists all 16 new Phase 6A routes |
| `/health` | **Passed** — responds successfully |
| `pytest` (new module tests) | **159 passed, 0 failed, 0 skipped, 2 errors, 161 warnings** — 161 collected, ~32m20s against live Supabase |

Command run (from `backend/`, real venv + `.env`):
```
alembic upgrade head
pytest tests/api/test_support.py tests/api/test_customer_catalogue.py tests/api/test_wishlist.py ^
       tests/repositories/test_support_repository.py tests/repositories/test_wishlist_repository.py ^
       tests/services/test_support_service.py tests/services/test_wishlist_service.py tests/services/test_customer_catalogue_service.py ^
       tests/api/test_customer.py tests/services/test_customer_service.py -v
```

**The 2 errors are not Phase 6A bugs.** Both are in pre-existing Module 11 tests (`TestAdminListKYC::test_list_superadmin_role_returns_403`, `TestApproveKYC::test_approve_superadmin_role_returns_403`), and both fail during fixture setup — `conftest.py`'s `superadmin_user` fixture raises `sqlalchemy.exc.NoResultFound` because this live DB has no seeded SuperAdmin row (`core/seed.py` was apparently never run against it). This is an environment/seed-data gap, unrelated to anything Phase 6A added or changed. Every Phase 6A-authored test passed, and the rest of the pre-existing `test_customer.py`/`test_customer_service.py` suites passed unchanged, confirming no regression.

**Phase 6A is production-ready as scoped.** The only caveat is external to this module: run `core/seed.py` against whichever DB is the real production target if SuperAdmin-role functionality is needed there.

---

## 7. Explicitly Out of Scope (not built, per spec)

OTP provider, Google login, Apple login, payment gateway, push notifications, public customer-initiated payment creation, storage-provider integration for KYC documents and wishlist/product images.
