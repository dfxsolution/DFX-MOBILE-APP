"""
JROS Repository Tests — PassbookRepository
==============================================
"""

import uuid
from datetime import date
from app.models.scheme import Scheme
from app.models.enrollment import SchemeEnrollment
from app.models.passbook import PassbookEntry
from app.repositories.scheme_repository import SchemeRepository
from app.repositories.enrollment_repository import EnrollmentRepository
from app.repositories.passbook_repository import PassbookRepository


async def _create_enrollment(db_session, admin_user, customer_user):
    scheme = Scheme(
        id=f"sch_test_{uuid.uuid4().hex[:12]}",
        tenant_id=admin_user.tenant_id,
        name="Test Plan",
        monthly_amount=1000.0,
        duration_months=12,
        is_active=True,
        created_by=admin_user.id,
    )
    await SchemeRepository.create_scheme(db_session, scheme)
    await db_session.commit()

    enrollment = SchemeEnrollment(
        id=f"enr_test_{uuid.uuid4().hex[:12]}",
        tenant_id=admin_user.tenant_id,
        customer_id=customer_user.id,
        scheme_id=scheme.id,
        enrollment_number=f"ENR-TEST-{uuid.uuid4().hex[:6].upper()}",
        joined_date=date.today(),
        status="ACTIVE",
        maturity_date=date(2028, 1, 1),
    )
    await EnrollmentRepository.create_enrollment(db_session, enrollment)
    await db_session.commit()
    return scheme, enrollment


class TestPassbookRepository:

    async def test_get_entries_returns_empty_for_new_enrollment(self, db_session, admin_user, customer_user):
        _, enrollment = await _create_enrollment(db_session, admin_user, customer_user)

        entries = await PassbookRepository.get_entries_by_enrollment(db_session, enrollment.id, admin_user.tenant_id)
        assert entries == []

    async def test_create_entry_persists_and_orders_by_entry_number(self, db_session, admin_user, customer_user):
        _, enrollment = await _create_enrollment(db_session, admin_user, customer_user)

        entry2 = PassbookEntry(
            id=f"pbe_test_{uuid.uuid4().hex[:12]}",
            tenant_id=admin_user.tenant_id,
            enrollment_id=enrollment.id,
            entry_number=2,
            entry_date=date.today(),
            description="Second installment",
            amount=1000.0,
            gold_rate=9800.0,
            gold_weight=0.102,
            running_installment_count=2,
            created_by=admin_user.id,
        )
        entry1 = PassbookEntry(
            id=f"pbe_test_{uuid.uuid4().hex[:12]}",
            tenant_id=admin_user.tenant_id,
            enrollment_id=enrollment.id,
            entry_number=1,
            entry_date=date.today(),
            description="First installment",
            amount=1000.0,
            gold_rate=9700.0,
            gold_weight=0.103,
            running_installment_count=1,
            created_by=admin_user.id,
        )
        # Insert out of order to verify the repository sorts by entry_number, not insertion order.
        await PassbookRepository.create_entry(db_session, entry2)
        await PassbookRepository.create_entry(db_session, entry1)
        await db_session.commit()

        entries = await PassbookRepository.get_entries_by_enrollment(db_session, enrollment.id, admin_user.tenant_id)
        assert [e.entry_number for e in entries] == [1, 2]

    async def test_entries_scoped_to_enrollment(self, db_session, admin_user, customer_user):
        _, enrollment_a = await _create_enrollment(db_session, admin_user, customer_user)
        _, enrollment_b = await _create_enrollment(db_session, admin_user, customer_user)

        entry = PassbookEntry(
            id=f"pbe_test_{uuid.uuid4().hex[:12]}",
            tenant_id=admin_user.tenant_id,
            enrollment_id=enrollment_a.id,
            entry_number=1,
            entry_date=date.today(),
            description="Installment",
            amount=1000.0,
            gold_rate=9700.0,
            gold_weight=0.103,
            running_installment_count=1,
            created_by=admin_user.id,
        )
        await PassbookRepository.create_entry(db_session, entry)
        await db_session.commit()

        entries_b = await PassbookRepository.get_entries_by_enrollment(db_session, enrollment_b.id, admin_user.tenant_id)
        assert entries_b == []


class TestPassbookRepositoryDashboardMethods:
    """Phase 6B / Module 32 — cross-enrollment queries backing the customer
    dashboard's passbook tile."""

    async def test_recent_entries_spans_multiple_enrollments_for_same_customer(
        self, db_session, admin_user, customer_user
    ):
        _, enrollment_a = await _create_enrollment(db_session, admin_user, customer_user)
        _, enrollment_b = await _create_enrollment(db_session, admin_user, customer_user)

        entry_a = PassbookEntry(
            id=f"pbe_test_{uuid.uuid4().hex[:12]}",
            tenant_id=admin_user.tenant_id,
            enrollment_id=enrollment_a.id,
            entry_number=1,
            entry_date=date(2026, 1, 1),
            description="Enrollment A installment",
            amount=1000.0,
            gold_rate=9700.0,
            gold_weight=0.103,
            running_installment_count=1,
            created_by=admin_user.id,
        )
        entry_b = PassbookEntry(
            id=f"pbe_test_{uuid.uuid4().hex[:12]}",
            tenant_id=admin_user.tenant_id,
            enrollment_id=enrollment_b.id,
            entry_number=1,
            entry_date=date(2026, 2, 1),
            description="Enrollment B installment",
            amount=1500.0,
            gold_rate=9800.0,
            gold_weight=0.153,
            running_installment_count=1,
            created_by=admin_user.id,
        )
        await PassbookRepository.create_entry(db_session, entry_a)
        await PassbookRepository.create_entry(db_session, entry_b)
        await db_session.commit()

        recent = await PassbookRepository.get_recent_entries_for_customer(
            db_session, admin_user.tenant_id, customer_user.id, limit=5
        )
        ids = {e.id for e in recent}
        assert entry_a.id in ids
        assert entry_b.id in ids
        # newest entry_date first
        assert recent[0].id == entry_b.id

    async def test_recent_entries_respects_limit(self, db_session, admin_user, customer_user):
        _, enrollment = await _create_enrollment(db_session, admin_user, customer_user)
        for i in range(1, 8):
            entry = PassbookEntry(
                id=f"pbe_test_{uuid.uuid4().hex[:12]}",
                tenant_id=admin_user.tenant_id,
                enrollment_id=enrollment.id,
                entry_number=i,
                entry_date=date(2026, 1, i),
                description=f"Installment {i}",
                amount=1000.0,
                gold_rate=9700.0,
                gold_weight=0.1,
                running_installment_count=i,
                created_by=admin_user.id,
            )
            await PassbookRepository.create_entry(db_session, entry)
        await db_session.commit()

        recent = await PassbookRepository.get_recent_entries_for_customer(
            db_session, admin_user.tenant_id, customer_user.id, limit=3
        )
        assert len(recent) == 3

    async def test_recent_entries_excludes_other_customers(self, db_session, admin_user, customer_user):
        _, enrollment_a = await _create_enrollment(db_session, admin_user, customer_user)

        uid = uuid.uuid4().hex[:8]
        from sqlalchemy import select
        from app.core.security import hash_password
        from app.core.constants import ROLE_CUSTOMER
        from app.models.auth import Role, User

        role = (await db_session.execute(select(Role).where(Role.name == ROLE_CUSTOMER))).scalar_one()
        other_customer = User(
            id=f"usr_test_{uid}",
            tenant_id=admin_user.tenant_id,
            role_id=role.id,
            email=f"other_{uid}@jros-test.com",
            hashed_password=hash_password("TestPass@123"),
            name="Other Customer",
            kyc_status="Pending",
            is_active=True,
        )
        db_session.add(other_customer)
        await db_session.commit()

        entry = PassbookEntry(
            id=f"pbe_test_{uuid.uuid4().hex[:12]}",
            tenant_id=admin_user.tenant_id,
            enrollment_id=enrollment_a.id,
            entry_number=1,
            entry_date=date.today(),
            description="Installment",
            amount=1000.0,
            gold_rate=9700.0,
            gold_weight=0.103,
            running_installment_count=1,
            created_by=admin_user.id,
        )
        await PassbookRepository.create_entry(db_session, entry)
        await db_session.commit()

        recent_for_other = await PassbookRepository.get_recent_entries_for_customer(
            db_session, admin_user.tenant_id, other_customer.id, limit=5
        )
        assert recent_for_other == []

    async def test_gold_totals_sums_across_enrollments(self, db_session, admin_user, customer_user):
        _, enrollment_a = await _create_enrollment(db_session, admin_user, customer_user)
        _, enrollment_b = await _create_enrollment(db_session, admin_user, customer_user)

        for enrollment, weight, amount in [(enrollment_a, 0.1, 1000.0), (enrollment_b, 0.2, 2000.0)]:
            entry = PassbookEntry(
                id=f"pbe_test_{uuid.uuid4().hex[:12]}",
                tenant_id=admin_user.tenant_id,
                enrollment_id=enrollment.id,
                entry_number=1,
                entry_date=date.today(),
                description="Installment",
                amount=amount,
                gold_rate=9700.0,
                gold_weight=weight,
                running_installment_count=1,
                created_by=admin_user.id,
            )
            await PassbookRepository.create_entry(db_session, entry)
        await db_session.commit()

        totals = await PassbookRepository.get_gold_totals_for_customer(
            db_session, admin_user.tenant_id, customer_user.id
        )
        assert round(totals["total_gold_weight"], 3) == 0.3
        assert totals["total_amount_paid"] == 3000.0
        assert totals["entry_count"] == 2

    async def test_gold_totals_zero_for_customer_with_no_entries(self, db_session, admin_user, customer_user):
        totals = await PassbookRepository.get_gold_totals_for_customer(
            db_session, admin_user.tenant_id, customer_user.id
        )
        assert totals == {"total_gold_weight": 0.0, "total_amount_paid": 0.0, "entry_count": 0}
