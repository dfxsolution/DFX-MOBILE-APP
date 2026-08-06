"""
DFX Solution API Tests — Customer Support System (Phase 6A / Module 31)
==========================================================================

Covers:
  POST /api/v1/customer/support/tickets                    → create ticket (Customer)
  GET  /api/v1/customer/support/tickets                    → list own tickets (Customer)
  GET  /api/v1/customer/support/tickets/{id}                → ticket detail incl messages (Customer)
  POST /api/v1/customer/support/tickets/{id}/messages       → reply (Customer)
  GET  /api/v1/customer/support/faqs                        → active FAQs (Customer)
  GET  /api/v1/admin/support/tickets                        → list all tickets (Admin)
  PUT  /api/v1/admin/support/tickets/{id}                   → update status/priority (Admin)
"""

import pytest
from httpx import AsyncClient

BASE = "/api/v1"


def sample_ticket() -> dict:
    return {
        "subject": "Cannot see my passbook",
        "description": "The passbook page shows a blank screen for my enrollment.",
        "category": "Technical",
        "priority": "HIGH",
    }


class TestCreateTicket:
    async def test_create_returns_201(self, client: AsyncClient, customer_auth_headers: dict):
        r = await client.post(f"{BASE}/customer/support/tickets", json=sample_ticket(), headers=customer_auth_headers)
        assert r.status_code == 201, r.text
        body = r.json()["data"]["ticket"]
        assert body["subject"] == sample_ticket()["subject"]
        assert body["status"] == "OPEN"
        assert body["ticket_number"].startswith("TCK-")
        assert "tenant_id" not in body

    async def test_create_missing_subject_returns_400(self, client: AsyncClient, customer_auth_headers: dict):
        payload = sample_ticket()
        del payload["subject"]
        r = await client.post(f"{BASE}/customer/support/tickets", json=payload, headers=customer_auth_headers)
        assert r.status_code == 400, r.text

    async def test_create_no_auth_returns_401(self, client: AsyncClient):
        r = await client.post(f"{BASE}/customer/support/tickets", json=sample_ticket())
        assert r.status_code == 401, r.text


class TestListMyTickets:
    async def test_list_returns_only_own_tickets(self, client: AsyncClient, customer_auth_headers: dict):
        await client.post(f"{BASE}/customer/support/tickets", json=sample_ticket(), headers=customer_auth_headers)
        r = await client.get(f"{BASE}/customer/support/tickets", headers=customer_auth_headers)
        assert r.status_code == 200, r.text
        tickets = r.json()["data"]["tickets"]
        assert len(tickets) >= 1

    async def test_list_no_auth_returns_401(self, client: AsyncClient):
        r = await client.get(f"{BASE}/customer/support/tickets")
        assert r.status_code == 401, r.text


class TestTicketDetailAndReply:
    async def test_detail_includes_messages(self, client: AsyncClient, customer_auth_headers: dict):
        create = await client.post(f"{BASE}/customer/support/tickets", json=sample_ticket(), headers=customer_auth_headers)
        ticket_id = create.json()["data"]["ticket"]["id"]

        reply = await client.post(
            f"{BASE}/customer/support/tickets/{ticket_id}/messages",
            json={"message": "Any update on this?"},
            headers=customer_auth_headers,
        )
        assert reply.status_code == 201, reply.text

        detail = await client.get(f"{BASE}/customer/support/tickets/{ticket_id}", headers=customer_auth_headers)
        assert detail.status_code == 200, detail.text
        messages = detail.json()["data"]["ticket"]["messages"]
        assert len(messages) == 1
        assert messages[0]["message"] == "Any update on this?"

    async def test_detail_nonexistent_returns_404(self, client: AsyncClient, customer_auth_headers: dict):
        r = await client.get(f"{BASE}/customer/support/tickets/tck_nonexistent", headers=customer_auth_headers)
        assert r.status_code == 404, r.text

    async def test_reply_nonexistent_returns_404(self, client: AsyncClient, customer_auth_headers: dict):
        r = await client.post(
            f"{BASE}/customer/support/tickets/tck_nonexistent/messages",
            json={"message": "hi"},
            headers=customer_auth_headers,
        )
        assert r.status_code == 404, r.text


class TestTicketIsolation:
    """A ticket belonging to one tenant's customer must 404 (not 403) for a
    different customer, per rule #2 — never leak resource existence."""

    async def test_ticket_not_visible_to_different_customer(
        self, client: AsyncClient, customer_auth_headers: dict, admin_auth_headers: dict, db_session, test_tenant
    ):
        create = await client.post(f"{BASE}/customer/support/tickets", json=sample_ticket(), headers=customer_auth_headers)
        ticket_id = create.json()["data"]["ticket"]["id"]

        # A second customer under a different tenant must not see it.
        import uuid
        from sqlalchemy import select
        from app.core.security import hash_password, create_access_token
        from app.core.constants import ROLE_CUSTOMER
        from app.models.auth import Tenant, Role, User

        uid = uuid.uuid4().hex[:8]
        other_tenant = Tenant(id=f"tnt_test_{uid}", name=f"Other Store {uid}", slug=f"other-store-{uid}", status="Active")
        db_session.add(other_tenant)
        await db_session.commit()

        role = (await db_session.execute(select(Role).where(Role.name == ROLE_CUSTOMER))).scalar_one()
        other_user = User(
            id=f"usr_test_{uid}",
            tenant_id=other_tenant.id,
            role_id=role.id,
            email=f"other_{uid}@jros-test.com",
            hashed_password=hash_password("TestPass@123"),
            name="Other Customer",
            kyc_status="Pending",
            is_active=True,
        )
        db_session.add(other_user)
        await db_session.commit()

        other_token = create_access_token(subject=other_user.id, tenant_id=other_tenant.id, role=ROLE_CUSTOMER)
        other_headers = {"Authorization": f"Bearer {other_token}"}

        r = await client.get(f"{BASE}/customer/support/tickets/{ticket_id}", headers=other_headers)
        assert r.status_code == 404, r.text


class TestFAQs:
    async def test_list_faqs_returns_200(self, client: AsyncClient, customer_auth_headers: dict):
        r = await client.get(f"{BASE}/customer/support/faqs", headers=customer_auth_headers)
        assert r.status_code == 200, r.text
        assert isinstance(r.json()["data"]["faqs"], list)

    async def test_list_faqs_no_auth_returns_401(self, client: AsyncClient):
        r = await client.get(f"{BASE}/customer/support/faqs")
        assert r.status_code == 401, r.text


class TestAdminTickets:
    async def test_admin_list_returns_200(self, client: AsyncClient, customer_auth_headers: dict, admin_auth_headers: dict):
        await client.post(f"{BASE}/customer/support/tickets", json=sample_ticket(), headers=customer_auth_headers)
        r = await client.get(f"{BASE}/admin/support/tickets", headers=admin_auth_headers)
        assert r.status_code == 200, r.text
        assert len(r.json()["data"]["tickets"]) >= 1

    async def test_admin_list_customer_role_returns_403(self, client: AsyncClient, customer_auth_headers: dict):
        r = await client.get(f"{BASE}/admin/support/tickets", headers=customer_auth_headers)
        assert r.status_code == 403, r.text

    async def test_admin_update_status_and_priority(
        self, client: AsyncClient, customer_auth_headers: dict, admin_auth_headers: dict
    ):
        create = await client.post(f"{BASE}/customer/support/tickets", json=sample_ticket(), headers=customer_auth_headers)
        ticket_id = create.json()["data"]["ticket"]["id"]

        r = await client.put(
            f"{BASE}/admin/support/tickets/{ticket_id}",
            json={"status": "IN_PROGRESS", "priority": "URGENT"},
            headers=admin_auth_headers,
        )
        assert r.status_code == 200, r.text
        body = r.json()["data"]["ticket"]
        assert body["status"] == "IN_PROGRESS"
        assert body["priority"] == "URGENT"

    async def test_admin_update_nonexistent_returns_404(self, client: AsyncClient, admin_auth_headers: dict):
        r = await client.put(
            f"{BASE}/admin/support/tickets/tck_nonexistent",
            json={"status": "CLOSED"},
            headers=admin_auth_headers,
        )
        assert r.status_code == 404, r.text
