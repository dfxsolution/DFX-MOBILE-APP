"""
DFX Solution Service Tests — StaffService (Phase 6C / Module 33)
"""

import uuid
import pytest
from sqlalchemy.ext.asyncio import AsyncSession

from app.models.auth import User
from app.exceptions.base import ConflictException, ResourceNotFoundException
from app.schemas.staff import StaffCreateRequest, StaffStatusUpdateRequest
from app.services.staff_service import StaffService


def _req(name: str = "Service Test Staff") -> StaffCreateRequest:
    uid = uuid.uuid4().hex[:8]
    return StaffCreateRequest(name=name, email=f"staffsvc_{uid}@jros-test.com", password="StaffPass@123")


class TestCreateStaff:
    async def test_create_returns_staff_role_response(
        self, db_session: AsyncSession, admin_user: User
    ):
        result = await StaffService.create_staff(db_session, admin_user, _req())
        assert result.is_active is True

    async def test_duplicate_email_raises_conflict(
        self, db_session: AsyncSession, admin_user: User
    ):
        req = _req()
        await StaffService.create_staff(db_session, admin_user, req)
        with pytest.raises(ConflictException):
            await StaffService.create_staff(db_session, admin_user, req)

    async def test_created_row_has_staff_role(
        self, db_session: AsyncSession, admin_user: User
    ):
        from sqlalchemy import select
        from app.models.auth import Role

        result = await StaffService.create_staff(db_session, admin_user, _req())
        row = (await db_session.execute(
            select(User).join(Role, User.role_id == Role.id).where(User.id == result.id)
        )).scalar_one()
        assert row.role.name == "Staff"


class TestListStaff:
    async def test_list_includes_created_staff(
        self, db_session: AsyncSession, admin_user: User
    ):
        created = await StaffService.create_staff(db_session, admin_user, _req())
        staff = await StaffService.list_staff(db_session, admin_user)
        assert any(s.id == created.id for s in staff)


class TestUpdateStaffStatus:
    async def test_deactivate_and_reactivate(
        self, db_session: AsyncSession, admin_user: User
    ):
        created = await StaffService.create_staff(db_session, admin_user, _req())

        deactivated = await StaffService.update_staff_status(
            db_session, admin_user, created.id, StaffStatusUpdateRequest(is_active=False)
        )
        assert deactivated.is_active is False

        reactivated = await StaffService.update_staff_status(
            db_session, admin_user, created.id, StaffStatusUpdateRequest(is_active=True)
        )
        assert reactivated.is_active is True

    async def test_status_update_nonexistent_raises_404(
        self, db_session: AsyncSession, admin_user: User
    ):
        with pytest.raises(ResourceNotFoundException):
            await StaffService.update_staff_status(
                db_session, admin_user, "usr_nonexistent", StaffStatusUpdateRequest(is_active=False)
            )

    async def test_cannot_target_customer_account(
        self, db_session: AsyncSession, admin_user: User, customer_user: User
    ):
        with pytest.raises(ResourceNotFoundException):
            await StaffService.update_staff_status(
                db_session, admin_user, customer_user.id, StaffStatusUpdateRequest(is_active=False)
            )
