"""
DFX Solution API Tests — Customer Dashboard (Phase 6B / Module 32)
====================================================================

Covers:
  GET /api/v1/customer/dashboard
"""

import uuid
from httpx import AsyncClient

BASE = "/api/v1"


class TestGetDashboard:
    async def test_returns_200_with_full_shape(self, client: AsyncClient, customer_auth_headers: dict):
        r = await client.get(f"{BASE}/customer/dashboard", headers=customer_auth_headers)
        assert r.status_code == 200, r.text
        data = r.json()["data"]

        for key in (
            "profile", "gold_rate", "schemes", "passbook", "payments",
            "wishlist_count", "support", "notifications", "featured_products",
        ):
            assert key in data, f"missing key: {key}"

        assert isinstance(data["profile"]["profile_completion_percent"], int)
        assert data["schemes"]["active_enrollment_count"] == 0
        assert data["payments"]["recent_payments"] == []
        assert data["wishlist_count"] == 0
        assert data["support"]["open_ticket_count"] == 0
        # Honest "not available" marker — never a fabricated 0.
        assert data["notifications"]["unread_count"] is None

    async def test_no_auth_returns_401(self, client: AsyncClient):
        r = await client.get(f"{BASE}/customer/dashboard")
        assert r.status_code == 401, r.text

    async def test_wishlist_count_reflects_real_wishlist(
        self, client: AsyncClient, customer_auth_headers: dict, admin_auth_headers: dict
    ):
        r = await client.post(
            f"{BASE}/catalogue/products",
            headers=admin_auth_headers,
            json={"name": "Dashboard API Test Ring", "category": "Rings", "price": 15000.0},
        )
        assert r.status_code == 201, r.text
        product_id = r.json()["data"]["product"]["id"]

        add = await client.post(f"{BASE}/customer/wishlist/{product_id}", headers=customer_auth_headers)
        assert add.status_code == 201, add.text

        dash = await client.get(f"{BASE}/customer/dashboard", headers=customer_auth_headers)
        assert dash.status_code == 200, dash.text
        assert dash.json()["data"]["wishlist_count"] == 1

    async def test_featured_products_includes_active_product(
        self, client: AsyncClient, customer_auth_headers: dict, admin_auth_headers: dict
    ):
        r = await client.post(
            f"{BASE}/catalogue/products",
            headers=admin_auth_headers,
            json={"name": "Featured Test Necklace", "category": "Necklaces", "price": 30000.0},
        )
        assert r.status_code == 201, r.text
        product_id = r.json()["data"]["product"]["id"]

        dash = await client.get(f"{BASE}/customer/dashboard", headers=customer_auth_headers)
        assert dash.status_code == 200, dash.text
        featured_ids = [p["id"] for p in dash.json()["data"]["featured_products"]]
        assert product_id in featured_ids


class TestDashboardTenantIsolation:
    async def test_second_customer_sees_own_empty_dashboard_not_first_customers_data(
        self, client: AsyncClient, customer_auth_headers: dict, admin_auth_headers: dict, db_session, test_tenant
    ):
        # First customer wishlists a product.
        r = await client.post(
            f"{BASE}/catalogue/products",
            headers=admin_auth_headers,
            json={"name": "Isolation Dashboard Item", "category": "Rings", "price": 10000.0},
        )
        assert r.status_code == 201, r.text
        product_id = r.json()["data"]["product"]["id"]
        await client.post(f"{BASE}/customer/wishlist/{product_id}", headers=customer_auth_headers)

        # A second, freshly-created customer under the same tenant must see
        # their own (empty) wishlist count, not the first customer's.
        from sqlalchemy import select
        from app.core.security import hash_password, create_access_token
        from app.core.constants import ROLE_CUSTOMER
        from app.models.auth import Role, User

        uid = uuid.uuid4().hex[:8]
        role = (await db_session.execute(select(Role).where(Role.name == ROLE_CUSTOMER))).scalar_one()
        second_user = User(
            id=f"usr_test_{uid}",
            tenant_id=test_tenant.id,
            role_id=role.id,
            email=f"second_dash_{uid}@jros-test.com",
            hashed_password=hash_password("TestPass@123"),
            name="Second Dashboard Customer",
            kyc_status="Pending",
            is_active=True,
        )
        db_session.add(second_user)
        await db_session.commit()

        second_token = create_access_token(subject=second_user.id, tenant_id=test_tenant.id, role=ROLE_CUSTOMER)
        second_headers = {"Authorization": f"Bearer {second_token}"}

        r = await client.get(f"{BASE}/customer/dashboard", headers=second_headers)
        assert r.status_code == 200, r.text
        assert r.json()["data"]["wishlist_count"] == 0
