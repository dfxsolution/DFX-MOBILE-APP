"""
DFX Solution Service Tests — WishlistService (Phase 6A / Module 31)
"""

import uuid
import pytest

from app.models.catalogue import Product
from app.exceptions.base import ResourceNotFoundException, ConflictException
from app.services.wishlist_service import WishlistService


async def _make_product(db_session, tenant_id: str, created_by: str) -> Product:
    product = Product(
        id=f"prod_test_{uuid.uuid4().hex[:8]}",
        tenant_id=tenant_id,
        name="Service Test Product",
        price=9999.0,
        is_active=True,
        created_by=created_by,
    )
    db_session.add(product)
    await db_session.commit()
    return product


class TestWishlistService:
    async def test_add_to_wishlist_success(self, db_session, customer_user, test_tenant):
        product = await _make_product(db_session, test_tenant.id, customer_user.id)
        item = await WishlistService.add_to_wishlist(db_session, customer_user, product.id)
        assert item.product_id == product.id
        assert item.product_name == "Service Test Product"

    async def test_add_to_wishlist_nonexistent_product_raises_404(self, db_session, customer_user):
        with pytest.raises(ResourceNotFoundException):
            await WishlistService.add_to_wishlist(db_session, customer_user, "prod_does_not_exist")

    async def test_add_duplicate_raises_conflict(self, db_session, customer_user, test_tenant):
        product = await _make_product(db_session, test_tenant.id, customer_user.id)
        await WishlistService.add_to_wishlist(db_session, customer_user, product.id)
        with pytest.raises(ConflictException):
            await WishlistService.add_to_wishlist(db_session, customer_user, product.id)

    async def test_remove_nonexistent_raises_404(self, db_session, customer_user, test_tenant):
        product = await _make_product(db_session, test_tenant.id, customer_user.id)
        with pytest.raises(ResourceNotFoundException):
            await WishlistService.remove_from_wishlist(db_session, customer_user, product.id)

    async def test_get_wishlist_returns_added_items(self, db_session, customer_user, test_tenant):
        product = await _make_product(db_session, test_tenant.id, customer_user.id)
        await WishlistService.add_to_wishlist(db_session, customer_user, product.id)

        items = await WishlistService.get_wishlist(db_session, customer_user)
        assert any(i.product_id == product.id for i in items)
