"""
DFX Solution Service Tests — SupportService (Phase 6A / Module 31)
"""

import pytest

from app.exceptions.base import ResourceNotFoundException
from app.schemas.support import SupportTicketCreateRequest, SupportMessageCreateRequest
from app.services.support_service import SupportService, _generate_ticket_number


class TestGenerateTicketNumber:
    def test_format(self):
        number = _generate_ticket_number()
        assert number.startswith("TCK-")
        parts = number.split("-")
        assert len(parts) == 3
        assert len(parts[1]) == 6  # YYMMDD
        assert len(parts[2]) == 6  # HEX6

    def test_uniqueness(self):
        numbers = {_generate_ticket_number() for _ in range(20)}
        assert len(numbers) == 20


class TestSupportServiceTickets:
    async def test_create_ticket_creates_open_status(self, db_session, customer_user):
        req = SupportTicketCreateRequest(
            subject="Test issue", description="Something broke", category="Technical", priority="LOW"
        )
        ticket = await SupportService.create_ticket(db_session, customer_user, req)
        assert ticket.status == "OPEN"
        assert ticket.priority == "LOW"

    async def test_get_my_ticket_detail_raises_not_found_for_missing(self, db_session, customer_user):
        with pytest.raises(ResourceNotFoundException):
            await SupportService.get_my_ticket_detail(db_session, customer_user, "tck_does_not_exist")

    async def test_add_message_raises_not_found_for_missing_ticket(self, db_session, customer_user):
        with pytest.raises(ResourceNotFoundException):
            await SupportService.add_message(
                db_session, customer_user, "tck_does_not_exist", SupportMessageCreateRequest(message="hi")
            )

    async def test_get_my_tickets_returns_created_ticket(self, db_session, customer_user):
        req = SupportTicketCreateRequest(
            subject="Another issue", description="Details here", category="Billing", priority="MEDIUM"
        )
        created = await SupportService.create_ticket(db_session, customer_user, req)

        tickets = await SupportService.get_my_tickets(db_session, customer_user)
        assert any(t.id == created.id for t in tickets)
