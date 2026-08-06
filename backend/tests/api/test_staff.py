"""
DFX Solution API Tests — Admin Staff Management (Phase 6C / Module 33)
====================================================================

Covers:
  GET  /api/v1/admin/staff
  POST /api/v1/admin/staff
  PUT  /api/v1/admin/staff/{staff_id}/status
"""

import uuid
from httpx import AsyncClient

BASE = "/api/v1"


def _staff_payload(name: str = "New Staff Member") -> dict:
    uid = uuid.uuid4().hex[:8]
    return {
        "name": name,
        "email": f"staff_{uid}@jros-test.com",
        "phone": None,
        "password": "StaffPass@123",
    }


class TestCreateStaff:
    async def test_create_returns_201(self, client: AsyncClient, admin_auth_headers: dict):
        r = await client.post(f"{BASE}/admin/staff", headers=admin_auth_headers, json=_staff_payload())
        assert r.status_code == 201, r.text
        body = r.json()["data"]["staff"]
        assert body["is_active"] is True
        assert "hashed_password" not in body

    async def test_duplicate_email_returns_409(self, client: AsyncClient, admin_auth_headers: dict):
        payload = _staff_payload()
        r1 = await client.post(f"{BASE}/admin/staff", headers=admin_auth_headers, json=payload)
        assert r1.status_code == 201, r1.text
        r2 = await client.post(f"{BASE}/admin/staff", headers=admin_auth_headers, json=payload)
        assert r2.status_code == 409, r2.text

    async def test_created_user_has_staff_role_only(
        self, client: AsyncClient, admin_auth_headers: dict, db_session
    ):
        """StaffCreateRequest has no role field at all — confirm the created
        row is actually Staff, not silently something else."""
        from sqlalchemy import select
        from app.models.auth import User, Role

        r = await client.post(f"{BASE}/admin/staff", headers=admin_auth_headers, json=_staff_payload())
        assert r.status_code == 201, r.text
        staff_id = r.json()["data"]["staff"]["id"]

        row = (await db_session.execute(
            select(User).join(Role, User.role_id == Role.id).where(User.id == staff_id)
        )).scalar_one()
        assert row.role.name == "Staff"

    async def test_customer_role_forbidden(self, client: AsyncClient, customer_auth_headers: dict):
        r = await client.post(f"{BASE}/admin/staff", headers=customer_auth_headers, json=_staff_payload())
        assert r.status_code == 403, r.text

    async def test_no_auth_returns_401(self, client: AsyncClient):
        r = await client.post(f"{BASE}/admin/staff", json=_staff_payload())
        assert r.status_code == 401, r.text


class TestListStaff:
    async def test_list_includes_created_staff(self, client: AsyncClient, admin_auth_headers: dict):
        create_r = await client.post(f"{BASE}/admin/staff", headers=admin_auth_headers, json=_staff_payload())
        staff_id = create_r.json()["data"]["staff"]["id"]

        r = await client.get(f"{BASE}/admin/staff", headers=admin_auth_headers)
        assert r.status_code == 200, r.text
        assert any(s["id"] == staff_id for s in r.json()["data"]["staff"])

    async def test_list_no_auth_returns_401(self, client: AsyncClient):
        r = await client.get(f"{BASE}/admin/staff")
        assert r.status_code == 401, r.text


class TestUpdateStaffStatus:
    async def test_deactivate_and_reactivate(self, client: AsyncClient, admin_auth_headers: dict):
        create_r = await client.post(f"{BASE}/admin/staff", headers=admin_auth_headers, json=_staff_payload())
        staff_id = create_r.json()["data"]["staff"]["id"]

        deactivate = await client.put(
            f"{BASE}/admin/staff/{staff_id}/status", headers=admin_auth_headers, json={"is_active": False}
        )
        assert deactivate.status_code == 200, deactivate.text
        assert deactivate.json()["data"]["staff"]["is_active"] is False

        reactivate = await client.put(
            f"{BASE}/admin/staff/{staff_id}/status", headers=admin_auth_headers, json={"is_active": True}
        )
        assert reactivate.status_code == 200, reactivate.text
        assert reactivate.json()["data"]["staff"]["is_active"] is True

    async def test_status_update_nonexistent_returns_404(self, client: AsyncClient, admin_auth_headers: dict):
        r = await client.put(
            f"{BASE}/admin/staff/usr_nonexistent/status", headers=admin_auth_headers, json={"is_active": False}
        )
        assert r.status_code == 404, r.text

    async def test_cannot_target_customer_account(
        self, client: AsyncClient, admin_auth_headers: dict, customer_user
    ):
        """The status endpoint only ever resolves Staff-role users — a
        Customer's id must 404, not silently deactivate a customer."""
        r = await client.put(
            f"{BASE}/admin/staff/{customer_user.id}/status", headers=admin_auth_headers, json={"is_active": False}
        )
        assert r.status_code == 404, r.text


class TestStaffTenantIsolation:
    async def test_other_tenant_admin_cannot_see_or_update_staff(
        self, client: AsyncClient, admin_auth_headers: dict, db_session, test_tenant
    ):
        from sqlalchemy import select
        from app.core.security import hash_password, create_access_token
        from app.core.constants import ROLE_ADMIN
        from app.models.auth import Tenant, Role, User

        create_r = await client.post(f"{BASE}/admin/staff", headers=admin_auth_headers, json=_staff_payload())
        staff_id = create_r.json()["data"]["staff"]["id"]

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

        list_r = await client.get(f"{BASE}/admin/staff", headers=other_headers)
        assert list_r.status_code == 200, list_r.text
        assert not any(s["id"] == staff_id for s in list_r.json()["data"]["staff"])

        status_r = await client.put(
            f"{BASE}/admin/staff/{staff_id}/status", headers=other_headers, json={"is_active": False}
        )
        assert status_r.status_code == 404, status_r.text

        await db_session.delete(other_admin)
        await db_session.delete(other_tenant)
        await db_session.commit()
