"""
DFX Solution Service Tests — CustomerCatalogueService (Phase 6A / Module 31, Part 2)
"""

import uuid
import pytest

from app.models.catalogue import Product
from app.exceptions.base import ResourceNotFoundException, ValidationException
from app.services.customer_catalogue_service import CustomerCatalogueService


async def _make_product(db_session, tenant_id: str, created_by: str, **overrides) -> Product:
    defaults = dict(
        id=f"prod_test_{uuid.uuid4().hex[:8]}",
        tenant_id=tenant_id,
        name="Catalogue Service Test Product",
        category="Rings",
        price=12000.0,
        is_active=True,
        created_by=created_by,
    )
    defaults.update(overrides)
    product = Product(**defaults)
    db_session.add(product)
    await db_session.commit()
    return product


class TestCustomerCatalogueService:
    async def test_list_products_returns_active_only(self, db_session, customer_user, test_tenant):
        active = await _make_product(db_session, test_tenant.id, customer_user.id)
        inactive = await _make_product(
            db_session, test_tenant.id, customer_user.id,
            id=f"prod_test_{uuid.uuid4().hex[:8]}", name="Inactive Product", is_active=False,
        )

        products, pagination = await CustomerCatalogueService.list_products(
            db_session, customer_user, page=1, limit=20, search=None, category=None, sort=None
        )
        ids = [p.id for p in products]
        assert active.id in ids
        assert inactive.id not in ids
        assert pagination.page == 1

    async def test_get_product_detail_raises_404_for_missing(self, db_session, customer_user):
        with pytest.raises(ResourceNotFoundException):
            await CustomerCatalogueService.get_product_detail(db_session, customer_user, "prod_missing")

    async def test_get_categories_includes_created_category(self, db_session, customer_user, test_tenant):
        await _make_product(db_session, test_tenant.id, customer_user.id, category="Bracelets")
        categories = await CustomerCatalogueService.get_categories(db_session, customer_user)
        assert "Bracelets" in categories

    async def test_search_matches_name(self, db_session, customer_user, test_tenant):
        await _make_product(db_session, test_tenant.id, customer_user.id, name="Very Unique Diamond Tiara")
        results = await CustomerCatalogueService.search_products(db_session, customer_user, "Unique Diamond")
        assert any("Unique Diamond" in p.name for p in results)


class TestCatalogueRangeFilters:
    """Phase 6C / Module 33."""

    async def test_price_range_filters_products(self, db_session, customer_user, test_tenant):
        cheap = await _make_product(db_session, test_tenant.id, customer_user.id, price=1000.0)
        expensive = await _make_product(
            db_session, test_tenant.id, customer_user.id,
            id=f"prod_test_{uuid.uuid4().hex[:8]}", price=90000.0,
        )

        products, _ = await CustomerCatalogueService.list_products(
            db_session, customer_user, page=1, limit=20, search=None, category=None, sort=None,
            price_min=50000.0, price_max=100000.0,
        )
        ids = [p.id for p in products]
        assert expensive.id in ids
        assert cheap.id not in ids

    async def test_weight_range_filters_products(self, db_session, customer_user, test_tenant):
        light = await _make_product(
            db_session, test_tenant.id, customer_user.id, weight_grams=2.0,
        )
        heavy = await _make_product(
            db_session, test_tenant.id, customer_user.id,
            id=f"prod_test_{uuid.uuid4().hex[:8]}", weight_grams=25.0,
        )

        products, _ = await CustomerCatalogueService.list_products(
            db_session, customer_user, page=1, limit=20, search=None, category=None, sort=None,
            weight_min=20.0, weight_max=30.0,
        )
        ids = [p.id for p in products]
        assert heavy.id in ids
        assert light.id not in ids

    async def test_invalid_price_range_raises_validation_error(self, db_session, customer_user):
        with pytest.raises(ValidationException):
            await CustomerCatalogueService.list_products(
                db_session, customer_user, page=1, limit=20, search=None, category=None, sort=None,
                price_min=1000.0, price_max=100.0,
            )

    async def test_invalid_weight_range_raises_validation_error(self, db_session, customer_user):
        with pytest.raises(ValidationException):
            await CustomerCatalogueService.list_products(
                db_session, customer_user, page=1, limit=20, search=None, category=None, sort=None,
                weight_min=50.0, weight_max=10.0,
            )

    async def test_no_filters_backward_compatible(self, db_session, customer_user, test_tenant):
        product = await _make_product(db_session, test_tenant.id, customer_user.id)
        products, _ = await CustomerCatalogueService.list_products(
            db_session, customer_user, page=1, limit=20, search=None, category=None, sort=None
        )
        assert any(p.id == product.id for p in products)
