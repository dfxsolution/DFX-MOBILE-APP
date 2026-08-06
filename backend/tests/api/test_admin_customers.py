"""
DFX Solution API Tests — Admin Customer Management (Phase 6C / Module 33)
====================================================================

Covers:
  GET /api/v1/admin/customers
  GET /api/v1/admin/customers/{customer_id}
"""

import uuid
from httpx import AsyncClient

BASE = "/api/v1"


class TestListCustomers:
    async def test_list_returns_own_tenant_customer(
        self, client: AsyncClient, admin_auth_headers: dict, customer_user
    ):
        r = await client.get(f"{BASE}/admin/customers", headers=admin_auth_headers)
        assert r.status_code == 200, r.text
        body = r.json()
        assert any(c["id"] == customer_user.id for c in body["data"]["customers"])
        assert "pagination" in body["meta"]

    async def test_search_filters_by_name(
        self, client: AsyncClient, admin_auth_headers: dict, customer_user
    ):
        r = await client.get(
            f"{BASE}/admin/customers?search={customer_user.name.replace(' ', '%20')}",
            headers=admin_auth_headers,
        )
        assert r.status_code == 200, r.text
        assert any(c["id"] == customer_user.id for c in r.json()["data"]["customers"])

    async def test_customer_role_forbidden(self, client: AsyncClient, customer_auth_headers: dict):
        r = await client.get(f"{BASE}/admin/customers", headers=customer_auth_headers)
        assert r.status_code == 403, r.text

    async def test_no_auth_returns_401(self, client: AsyncClient):
        r = await client.get(f"{BASE}/admin/customers")
        assert r.status_code == 401, r.text

    async def test_empty_state_for_tenant_with_no_customers(
        self, client: AsyncClient, db_session, test_tenant
    ):
        """A tenant with only an Admin (no Customer users yet) gets an empty list, not an error."""
        import uuid as _uuid
        from sqlalchemy import select
        from app.core.security import hash_password, create_access_token
        from app.core.constants import ROLE_ADMIN
        from app.models.auth import Role, User

        uid = _uuid.uuid4().hex[:8]
        role = (await db_session.execute(select(Role).where(Role.name == ROLE_ADMIN))).scalar_one()
        lonely_admin = User(
            id=f"usr_test_{uid}",
            tenant_id=test_tenant.id,
            role_id=role.id,
            email=f"lonely_{uid}@jros-test.com",
            hashed_password=hash_password("TestPass@123"),
            name="Lonely Admin",
            kyc_status="Verified",
            is_active=True,
        )
        db_session.add(lonely_admin)
        await db_session.commit()
        token = create_access_token(subject=lonely_admin.id, tenant_id=test_tenant.id, role=ROLE_ADMIN)
        headers = {"Authorization": f"Bearer {token}"}

        r = await client.get(f"{BASE}/admin/customers", headers=headers)
        assert r.status_code == 200, r.text
        assert r.json()["data"]["customers"] == []


class TestGetCustomerDetail:
    async def test_detail_includes_kyc_and_enrollment_summary(
        self, client: AsyncClient, admin_auth_headers: dict, customer_user
    ):
        r = await client.get(f"{BASE}/admin/customers/{customer_user.id}", headers=admin_auth_headers)
        assert r.status_code == 200, r.text
        body = r.json()["data"]["customer"]
        assert body["id"] == customer_user.id
        assert body["kyc_status"] == customer_user.kyc_status
        assert body["enrollment_count"] == 0
        assert body["total_invested"] == 0

    async def test_detail_nonexistent_returns_404(self, client: AsyncClient, admin_auth_headers: dict):
        r = await client.get(f"{BASE}/admin/customers/usr_nonexistent", headers=admin_auth_headers)
        assert r.status_code == 404, r.text

    async def test_detail_of_admin_account_returns_404(
        self, client: AsyncClient, admin_auth_headers: dict, admin_user
    ):
        """This endpoint only ever returns Customer-role users — even a
        valid user ID under the same tenant 404s if it isn't a Customer."""
        r = await client.get(f"{BASE}/admin/customers/{admin_user.id}", headers=admin_auth_headers)
        assert r.status_code == 404, r.text

    async def test_no_auth_returns_401(self, client: AsyncClient, customer_user):
        r = await client.get(f"{BASE}/admin/customers/{customer_user.id}")
        assert r.status_code == 401, r.text


class TestAdminCustomerTenantIsolation:
    async def test_other_tenant_admin_cannot_see_customer(
        self, client: AsyncClient, customer_user, db_session, test_tenant
    ):
        from sqlalchemy import select
        from app.core.security import hash_password, create_access_token
        from app.core.constants import ROLE_ADMIN
        from app.models.auth import Tenant, Role, User

        uid = uuid.uuid4().hex[:8]
        other_tenant = Tenant(id=f"tnt_test_{uid}", name=f"Other Store {uid}", slug=f"other-{uid}", status="Active")
        db_session.add(other_tenant)
        await db_session.commit()

        role = (await db_session.execute(select(Role).where(Role.name == ROLE_ADMIN))).scalar_one()
        other_admin = User(
            id=f"usr_test_{uid}",
            tenant_id=other_tenant.id,
            role_id=role.id,
            email=f"other_{uid}@jros-test.com",
            hashed_password=hash_password("TestPass@123"),
            name=f"Other Admin {uid}",
            kyc_status="Verified",
            is_active=True,
        )
        db_session.add(other_admin)
        await db_session.commit()

        other_token = create_access_token(subject=other_admin.id, tenant_id=other_tenant.id, role=ROLE_ADMIN)
        other_headers = {"Authorization": f"Bearer {other_token}"}

        list_r = await client.get(f"{BASE}/admin/customers", headers=other_headers)
        assert list_r.status_code == 200, list_r.text
        assert not any(c["id"] == customer_user.id for c in list_r.json()["data"]["customers"])

        detail_r = await client.get(f"{BASE}/admin/customers/{customer_user.id}", headers=other_headers)
        assert detail_r.status_code == 404, detail_r.text

        await db_session.delete(other_admin)
        await db_session.delete(other_tenant)
        await db_session.commit()
