"""
DFX Solution API Tests — Customer-facing Catalogue (Phase 6A / Module 31, Part 2)
====================================================================================

Covers:
  GET /api/v1/customer/catalogue/products              → paginated list
  GET /api/v1/customer/catalogue/categories             → distinct categories
  GET /api/v1/customer/catalogue/products/{id}          → detail
  GET /api/v1/customer/catalogue/search?q=              → search

Read-only over the EXISTING Product/ProductImage tables — products are
created via the pre-existing admin catalogue endpoint (untouched by this
module) to seed data for these tests.
"""

import pytest
from httpx import AsyncClient

BASE = "/api/v1"


async def _create_product(
    client: AsyncClient, admin_auth_headers: dict, name: str, category: str = "Rings",
    price: float = 15000.0, weight_grams: float = None,
) -> str:
    body = {"name": name, "category": category, "price": price, "description": f"{name} description"}
    if weight_grams is not None:
        body["weight_grams"] = weight_grams
    r = await client.post(f"{BASE}/catalogue/products", headers=admin_auth_headers, json=body)
    assert r.status_code == 201, r.text
    return r.json()["data"]["product"]["id"]


class TestListProducts:
    async def test_list_returns_only_active_products(self, client: AsyncClient, customer_auth_headers: dict, admin_auth_headers: dict):
        product_id = await _create_product(client, admin_auth_headers, "Diamond Ring")

        r = await client.get(f"{BASE}/customer/catalogue/products", headers=customer_auth_headers)
        assert r.status_code == 200, r.text
        body = r.json()
        assert any(p["id"] == product_id for p in body["data"]["products"])
        assert "pagination" in body["meta"]

        deactivated = await client.delete(f"{BASE}/catalogue/products/{product_id}", headers=admin_auth_headers)
        assert deactivated.status_code == 200, deactivated.text

        r2 = await client.get(f"{BASE}/customer/catalogue/products", headers=customer_auth_headers)
        assert not any(p["id"] == product_id for p in r2.json()["data"]["products"])

    async def test_pagination_meta_shape(self, client: AsyncClient, customer_auth_headers: dict):
        r = await client.get(f"{BASE}/customer/catalogue/products?page=1&limit=5", headers=customer_auth_headers)
        assert r.status_code == 200, r.text
        pagination = r.json()["meta"]["pagination"]
        assert pagination["page"] == 1
        assert pagination["page_size"] == 5
        assert "total_items" in pagination
        assert "total_pages" in pagination

    async def test_list_no_auth_returns_401(self, client: AsyncClient):
        r = await client.get(f"{BASE}/customer/catalogue/products")
        assert r.status_code == 401, r.text

    async def test_list_filters_by_category(self, client: AsyncClient, customer_auth_headers: dict, admin_auth_headers: dict):
        await _create_product(client, admin_auth_headers, "Gold Necklace", category="Necklaces")
        r = await client.get(f"{BASE}/customer/catalogue/products?category=Necklaces", headers=customer_auth_headers)
        assert r.status_code == 200, r.text
        assert all(p["category"] == "Necklaces" for p in r.json()["data"]["products"])


class TestCategories:
    async def test_categories_returns_distinct_list(self, client: AsyncClient, customer_auth_headers: dict, admin_auth_headers: dict):
        await _create_product(client, admin_auth_headers, "Silver Bangle", category="Bangles")
        r = await client.get(f"{BASE}/customer/catalogue/categories", headers=customer_auth_headers)
        assert r.status_code == 200, r.text
        assert "Bangles" in r.json()["data"]["categories"]

    async def test_categories_no_auth_returns_401(self, client: AsyncClient):
        r = await client.get(f"{BASE}/customer/catalogue/categories")
        assert r.status_code == 401, r.text


class TestProductDetail:
    async def test_get_detail_returns_200(self, client: AsyncClient, customer_auth_headers: dict, admin_auth_headers: dict):
        product_id = await _create_product(client, admin_auth_headers, "Emerald Pendant", category="Pendants")
        r = await client.get(f"{BASE}/customer/catalogue/products/{product_id}", headers=customer_auth_headers)
        assert r.status_code == 200, r.text
        body = r.json()["data"]["product"]
        assert body["name"] == "Emerald Pendant"
        assert "images" in body

    async def test_get_detail_nonexistent_returns_404(self, client: AsyncClient, customer_auth_headers: dict):
        r = await client.get(f"{BASE}/customer/catalogue/products/prod_nonexistent", headers=customer_auth_headers)
        assert r.status_code == 404, r.text


class TestPriceAndWeightFilters:
    """Phase 6C / Module 33 — price_min/price_max/weight_min/weight_max."""

    async def test_price_filter_excludes_out_of_range(
        self, client: AsyncClient, customer_auth_headers: dict, admin_auth_headers: dict
    ):
        cheap_id = await _create_product(client, admin_auth_headers, "Cheap Filter Ring", price=1000.0)
        expensive_id = await _create_product(client, admin_auth_headers, "Expensive Filter Ring", price=90000.0)

        r = await client.get(
            f"{BASE}/customer/catalogue/products?price_min=50000&price_max=100000",
            headers=customer_auth_headers,
        )
        assert r.status_code == 200, r.text
        ids = [p["id"] for p in r.json()["data"]["products"]]
        assert expensive_id in ids
        assert cheap_id not in ids

    async def test_weight_filter_excludes_out_of_range(
        self, client: AsyncClient, customer_auth_headers: dict, admin_auth_headers: dict
    ):
        light_id = await _create_product(client, admin_auth_headers, "Light Filter Ring", weight_grams=2.0)
        heavy_id = await _create_product(client, admin_auth_headers, "Heavy Filter Ring", weight_grams=25.0)

        r = await client.get(
            f"{BASE}/customer/catalogue/products?weight_min=20&weight_max=30",
            headers=customer_auth_headers,
        )
        assert r.status_code == 200, r.text
        ids = [p["id"] for p in r.json()["data"]["products"]]
        assert heavy_id in ids
        assert light_id not in ids

    async def test_combined_price_and_weight_filters(
        self, client: AsyncClient, customer_auth_headers: dict, admin_auth_headers: dict
    ):
        match_id = await _create_product(
            client, admin_auth_headers, "Combined Match Ring", price=60000.0, weight_grams=12.0
        )
        wrong_weight_id = await _create_product(
            client, admin_auth_headers, "Combined Wrong Weight Ring", price=60000.0, weight_grams=1.0
        )

        r = await client.get(
            f"{BASE}/customer/catalogue/products?price_min=50000&price_max=70000&weight_min=10&weight_max=15",
            headers=customer_auth_headers,
        )
        assert r.status_code == 200, r.text
        ids = [p["id"] for p in r.json()["data"]["products"]]
        assert match_id in ids
        assert wrong_weight_id not in ids

    async def test_invalid_range_returns_400(self, client: AsyncClient, customer_auth_headers: dict):
        r = await client.get(
            f"{BASE}/customer/catalogue/products?price_min=1000&price_max=100",
            headers=customer_auth_headers,
        )
        assert r.status_code == 400, r.text

    async def test_no_filters_behaves_as_before(self, client: AsyncClient, customer_auth_headers: dict, admin_auth_headers: dict):
        """Backward compatibility — omitting the new params must behave
        exactly as the pre-existing (Phase 6A) endpoint did."""
        product_id = await _create_product(client, admin_auth_headers, "Unfiltered Ring")
        r = await client.get(f"{BASE}/customer/catalogue/products", headers=customer_auth_headers)
        assert r.status_code == 200, r.text
        assert any(p["id"] == product_id for p in r.json()["data"]["products"])


class TestSearch:
    async def test_search_matches_name(self, client: AsyncClient, customer_auth_headers: dict, admin_auth_headers: dict):
        await _create_product(client, admin_auth_headers, "Unique Ruby Earrings", category="Earrings")
        r = await client.get(f"{BASE}/customer/catalogue/search?q=Ruby", headers=customer_auth_headers)
        assert r.status_code == 200, r.text
        assert any("Ruby" in p["name"] for p in r.json()["data"]["products"])

    async def test_search_no_auth_returns_401(self, client: AsyncClient):
        r = await client.get(f"{BASE}/customer/catalogue/search?q=Ruby")
        assert r.status_code == 401, r.text
