"""
DFX Solution Repository Tests — SupportRepository (Phase 6A / Module 31)
"""

import uuid
import pytest

from app.models.support import SupportTicket
from app.repositories.support_repository import SupportRepository


def _ticket(tenant_id: str, user_id: str, number: str) -> SupportTicket:
    return SupportTicket(
        id=f"tck_test_{uuid.uuid4().hex[:8]}",
        tenant_id=tenant_id,
        user_id=user_id,
        ticket_number=number,
        subject="Test subject",
        description="Test description",
        category="General",
        priority="MEDIUM",
        status="OPEN",
    )


class TestSupportRepository:
    async def test_create_and_get_by_user(self, db_session, customer_user, test_tenant):
        ticket = _ticket(test_tenant.id, customer_user.id, f"TCK-TEST-{uuid.uuid4().hex[:6]}")
        await SupportRepository.create_ticket(db_session, ticket)
        await db_session.commit()

        fetched = await SupportRepository.get_ticket_by_id_for_user(
            db_session, ticket.id, customer_user.id, test_tenant.id
        )
        assert fetched is not None
        assert fetched.subject == "Test subject"

    async def test_get_by_id_for_user_returns_none_for_other_user(self, db_session, customer_user, test_tenant):
        ticket = _ticket(test_tenant.id, customer_user.id, f"TCK-TEST-{uuid.uuid4().hex[:6]}")
        await SupportRepository.create_ticket(db_session, ticket)
        await db_session.commit()

        fetched = await SupportRepository.get_ticket_by_id_for_user(
            db_session, ticket.id, "usr_someone_else", test_tenant.id
        )
        assert fetched is None

    async def test_get_tickets_by_tenant(self, db_session, customer_user, test_tenant):
        ticket = _ticket(test_tenant.id, customer_user.id, f"TCK-TEST-{uuid.uuid4().hex[:6]}")
        await SupportRepository.create_ticket(db_session, ticket)
        await db_session.commit()

        tickets = await SupportRepository.get_tickets_by_tenant(db_session, test_tenant.id)
        assert any(t.id == ticket.id for t in tickets)

    async def test_get_active_faqs_by_tenant_empty_by_default(self, db_session, test_tenant):
        faqs = await SupportRepository.get_active_faqs_by_tenant(db_session, test_tenant.id)
        assert faqs == []
