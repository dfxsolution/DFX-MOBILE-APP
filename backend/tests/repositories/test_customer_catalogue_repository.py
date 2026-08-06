"""
DFX Solution Repository Tests — CustomerCatalogueRepository price/weight
filters (Phase 6C / Module 33)
"""

import uuid

from app.models.catalogue import Product
from app.repositories.customer_catalogue_repository import CustomerCatalogueRepository


async def _make_product(db_session, tenant_id: str, created_by: str, **overrides) -> Product:
    defaults = dict(
        id=f"prod_test_{uuid.uuid4().hex[:8]}",
        tenant_id=tenant_id,
        name="Catalogue Repo Filter Test Product",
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


class TestCustomerCatalogueRepositoryFilters:
    async def test_price_min_max_filters(self, db_session, customer_user, test_tenant):
        cheap = await _make_product(db_session, test_tenant.id, customer_user.id, price=500.0)
        mid = await _make_product(
            db_session, test_tenant.id, customer_user.id,
            id=f"prod_test_{uuid.uuid4().hex[:8]}", price=5000.0,
        )
        expensive = await _make_product(
            db_session, test_tenant.id, customer_user.id,
            id=f"prod_test_{uuid.uuid4().hex[:8]}", price=50000.0,
        )

        products, total = await CustomerCatalogueRepository.list_products(
            db_session, test_tenant.id, page=1, limit=50, search=None, category=None, sort=None,
            price_min=1000.0, price_max=10000.0,
        )
        ids = [p.id for p in products]
        assert mid.id in ids
        assert cheap.id not in ids
        assert expensive.id not in ids

    async def test_weight_min_max_filters(self, db_session, customer_user, test_tenant):
        light = await _make_product(db_session, test_tenant.id, customer_user.id, weight_grams=1.0)
        heavy = await _make_product(
            db_session, test_tenant.id, customer_user.id,
            id=f"prod_test_{uuid.uuid4().hex[:8]}", weight_grams=15.0,
        )

        products, _ = await CustomerCatalogueRepository.list_products(
            db_session, test_tenant.id, page=1, limit=50, search=None, category=None, sort=None,
            weight_min=10.0, weight_max=20.0,
        )
        ids = [p.id for p in products]
        assert heavy.id in ids
        assert light.id not in ids

    async def test_combined_price_and_weight_filters(self, db_session, customer_user, test_tenant):
        match = await _make_product(
            db_session, test_tenant.id, customer_user.id, price=8000.0, weight_grams=12.0,
        )
        wrong_price = await _make_product(
            db_session, test_tenant.id, customer_user.id,
            id=f"prod_test_{uuid.uuid4().hex[:8]}", price=800.0, weight_grams=12.0,
        )

        products, _ = await CustomerCatalogueRepository.list_products(
            db_session, test_tenant.id, page=1, limit=50, search=None, category=None, sort=None,
            price_min=5000.0, price_max=10000.0, weight_min=10.0, weight_max=15.0,
        )
        ids = [p.id for p in products]
        assert match.id in ids
        assert wrong_price.id not in ids

    async def test_no_filters_returns_same_as_before(self, db_session, customer_user, test_tenant):
        product = await _make_product(db_session, test_tenant.id, customer_user.id)
        products, total = await CustomerCatalogueRepository.list_products(
            db_session, test_tenant.id, page=1, limit=50, search=None, category=None, sort=None
        )
        assert any(p.id == product.id for p in products)
