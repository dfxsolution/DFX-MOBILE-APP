"""
DFX Solution API Tests — Wishlist (Phase 6A / Module 31, Part 3)
====================================================================

Covers:
  POST   /api/v1/customer/wishlist/{product_id}   → add
  DELETE /api/v1/customer/wishlist/{product_id}   → remove
  GET    /api/v1/customer/wishlist                → list, with joined product info
"""

import pytest
from httpx import AsyncClient

BASE = "/api/v1"


async def _create_product(client: AsyncClient, admin_auth_headers: dict, name: str = "Wishlist Test Ring") -> str:
    r = await client.post(
        f"{BASE}/catalogue/products",
        headers=admin_auth_headers,
        json={"name": name, "category": "Rings", "price": 25000.0},
    )
    assert r.status_code == 201, r.text
    return r.json()["data"]["product"]["id"]


class TestAddToWishlist:
    async def test_add_returns_201(self, client: AsyncClient, customer_auth_headers: dict, admin_auth_headers: dict):
        product_id = await _create_product(client, admin_auth_headers)
        r = await client.post(f"{BASE}/customer/wishlist/{product_id}", headers=customer_auth_headers)
        assert r.status_code == 201, r.text
        body = r.json()["data"]["item"]
        assert body["product_id"] == product_id
        assert body["product_name"] == "Wishlist Test Ring"

    async def test_add_duplicate_returns_409(self, client: AsyncClient, customer_auth_headers: dict, admin_auth_headers: dict):
        product_id = await _create_product(client, admin_auth_headers)
        await client.post(f"{BASE}/customer/wishlist/{product_id}", headers=customer_auth_headers)
        r = await client.post(f"{BASE}/customer/wishlist/{product_id}", headers=customer_auth_headers)
        assert r.status_code == 409, r.text

    async def test_add_nonexistent_product_returns_404(self, client: AsyncClient, customer_auth_headers: dict):
        r = await client.post(f"{BASE}/customer/wishlist/prod_nonexistent", headers=customer_auth_headers)
        assert r.status_code == 404, r.text

    async def test_add_no_auth_returns_401(self, client: AsyncClient):
        r = await client.post(f"{BASE}/customer/wishlist/prod_x")
        assert r.status_code == 401, r.text


class TestListWishlist:
    async def test_list_includes_product_info(self, client: AsyncClient, customer_auth_headers: dict, admin_auth_headers: dict):
        product_id = await _create_product(client, admin_auth_headers, "Listed Necklace")
        await client.post(f"{BASE}/customer/wishlist/{product_id}", headers=customer_auth_headers)

        r = await client.get(f"{BASE}/customer/wishlist", headers=customer_auth_headers)
        assert r.status_code == 200, r.text
        items = r.json()["data"]["items"]
        assert any(i["product_id"] == product_id and i["product_name"] == "Listed Necklace" for i in items)

    async def test_list_no_auth_returns_401(self, client: AsyncClient):
        r = await client.get(f"{BASE}/customer/wishlist")
        assert r.status_code == 401, r.text


class TestRemoveFromWishlist:
    async def test_remove_returns_200_and_no_longer_listed(
        self, client: AsyncClient, customer_auth_headers: dict, admin_auth_headers: dict
    ):
        product_id = await _create_product(client, admin_auth_headers)
        await client.post(f"{BASE}/customer/wishlist/{product_id}", headers=customer_auth_headers)

        r = await client.delete(f"{BASE}/customer/wishlist/{product_id}", headers=customer_auth_headers)
        assert r.status_code == 200, r.text

        listing = await client.get(f"{BASE}/customer/wishlist", headers=customer_auth_headers)
        assert not any(i["product_id"] == product_id for i in listing.json()["data"]["items"])

    async def test_remove_not_in_wishlist_returns_404(self, client: AsyncClient, customer_auth_headers: dict, admin_auth_headers: dict):
        product_id = await _create_product(client, admin_auth_headers)
        r = await client.delete(f"{BASE}/customer/wishlist/{product_id}", headers=customer_auth_headers)
        assert r.status_code == 404, r.text

    async def test_remove_no_auth_returns_401(self, client: AsyncClient):
        r = await client.delete(f"{BASE}/customer/wishlist/prod_x")
        assert r.status_code == 401, r.text


class TestWishlistIsolation:
    """Two customers under the same tenant must each see only their own
    wishlist — user_id, not just tenant_id, scopes every query."""

    async def test_second_customer_does_not_see_first_customers_wishlist(
        self, client: AsyncClient, customer_auth_headers: dict, admin_auth_headers: dict, db_session, test_tenant
    ):
        product_id = await _create_product(client, admin_auth_headers, "Isolation Test Item")
        await client.post(f"{BASE}/customer/wishlist/{product_id}", headers=customer_auth_headers)

        import uuid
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
            email=f"second_{uid}@jros-test.com",
            hashed_password=hash_password("TestPass@123"),
            name="Second Customer",
            kyc_status="Pending",
            is_active=True,
        )
        db_session.add(second_user)
        await db_session.commit()

        second_token = create_access_token(subject=second_user.id, tenant_id=test_tenant.id, role=ROLE_CUSTOMER)
        second_headers = {"Authorization": f"Bearer {second_token}"}

        r = await client.get(f"{BASE}/customer/wishlist", headers=second_headers)
        assert r.status_code == 200, r.text
        assert not any(i["product_id"] == product_id for i in r.json()["data"]["items"])
