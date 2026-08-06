"""
DFX Solution API Tests — Vendor/Tenant Self-Service Profile (Phase 6C / Module 33)
====================================================================

Covers:
  GET /api/v1/admin/tenant/profile
  PUT /api/v1/admin/tenant/profile
"""

import uuid
from httpx import AsyncClient

BASE = "/api/v1"


class TestGetTenantProfile:
    async def test_get_returns_own_tenant(self, client: AsyncClient, admin_auth_headers: dict, test_tenant):
        r = await client.get(f"{BASE}/admin/tenant/profile", headers=admin_auth_headers)
        assert r.status_code == 200, r.text
        body = r.json()["data"]["tenant"]
        assert body["id"] == test_tenant.id
        assert body["name"] == test_tenant.name

    async def test_customer_role_forbidden(self, client: AsyncClient, customer_auth_headers: dict):
        r = await client.get(f"{BASE}/admin/tenant/profile", headers=customer_auth_headers)
        assert r.status_code == 403, r.text

    async def test_no_auth_returns_401(self, client: AsyncClient):
        r = await client.get(f"{BASE}/admin/tenant/profile")
        assert r.status_code == 401, r.text


class TestUpdateTenantProfile:
    async def test_update_contact_and_branding(self, client: AsyncClient, admin_auth_headers: dict):
        uid = uuid.uuid4().hex[:8]
        payload = {
            "contact_email": f"store_{uid}@example.com",
            "contact_phone": "9876543210",
            "gst_number": f"GST{uid}",
            "brand_color": "#A6763B",
            "logo_url": "https://example.com/logo.png",
        }
        r = await client.put(f"{BASE}/admin/tenant/profile", headers=admin_auth_headers, json=payload)
        assert r.status_code == 200, r.text
        body = r.json()["data"]["tenant"]
        assert body["contact_email"] == payload["contact_email"]
        assert body["brand_color"] == "#A6763B"

        confirm = await client.get(f"{BASE}/admin/tenant/profile", headers=admin_auth_headers)
        assert confirm.json()["data"]["tenant"]["contact_phone"] == "9876543210"

    async def test_partial_update_leaves_other_fields_untouched(
        self, client: AsyncClient, admin_auth_headers: dict
    ):
        uid = uuid.uuid4().hex[:8]
        first = await client.put(
            f"{BASE}/admin/tenant/profile", headers=admin_auth_headers,
            json={"brand_color": "#111111"},
        )
        assert first.status_code == 200, first.text

        second = await client.put(
            f"{BASE}/admin/tenant/profile", headers=admin_auth_headers,
            json={"logo_url": "https://example.com/new-logo.png"},
        )
        assert second.status_code == 200, second.text
        assert second.json()["data"]["tenant"]["brand_color"] == "#111111"

    async def test_duplicate_contact_email_returns_409(
        self, client: AsyncClient, admin_auth_headers: dict, db_session, test_tenant
    ):
        from app.models.auth import Tenant

        uid = uuid.uuid4().hex[:8]
        taken_email = f"taken_{uid}@example.com"
        other_tenant = Tenant(
            id=f"tnt_test_{uid}", name=f"Taken Store {uid}", slug=f"taken-{uid}",
            status="Active", contact_email=taken_email,
        )
        db_session.add(other_tenant)
        await db_session.commit()

        r = await client.put(
            f"{BASE}/admin/tenant/profile", headers=admin_auth_headers,
            json={"contact_email": taken_email},
        )
        assert r.status_code == 409, r.text

        await db_session.delete(other_tenant)
        await db_session.commit()

    async def test_customer_role_forbidden(self, client: AsyncClient, customer_auth_headers: dict):
        r = await client.put(
            f"{BASE}/admin/tenant/profile", headers=customer_auth_headers, json={"brand_color": "#000000"}
        )
        assert r.status_code == 403, r.text

    async def test_no_auth_returns_401(self, client: AsyncClient):
        r = await client.put(f"{BASE}/admin/tenant/profile", json={"brand_color": "#000000"})
        assert r.status_code == 401, r.text


class TestTenantProfileIsolation:
    async def test_admin_cannot_edit_a_different_tenant(
        self, client: AsyncClient, admin_auth_headers: dict, db_session, test_tenant
    ):
        """No tenant_id is ever accepted from the request — an Admin editing
        their own profile can never affect another tenant's row, by
        construction (the endpoint has no way to target another tenant)."""
        from app.models.auth import Tenant

        uid = uuid.uuid4().hex[:8]
        other_tenant = Tenant(id=f"tnt_test_{uid}", name=f"Untouched Store {uid}", slug=f"untouched-{uid}", status="Active")
        db_session.add(other_tenant)
        await db_session.commit()

        r = await client.put(
            f"{BASE}/admin/tenant/profile", headers=admin_auth_headers,
            json={"brand_color": "#ABCDEF"},
        )
        assert r.status_code == 200, r.text
        assert r.json()["data"]["tenant"]["id"] == test_tenant.id

        await db_session.refresh(other_tenant)
        assert other_tenant.brand_color != "#ABCDEF"

        await db_session.delete(other_tenant)
        await db_session.commit()
