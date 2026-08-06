"""
DFX Solution Repository Tests — WishlistRepository (Phase 6A / Module 31)
"""

import uuid
import pytest

from app.models.catalogue import Product
from app.models.wishlist import WishlistItem
from app.repositories.wishlist_repository import WishlistRepository


async def _make_product(db_session, tenant_id: str, created_by: str) -> Product:
    product = Product(
        id=f"prod_test_{uuid.uuid4().hex[:8]}",
        tenant_id=tenant_id,
        name="Repo Test Product",
        is_active=True,
        created_by=created_by,
    )
    db_session.add(product)
    await db_session.commit()
    return product


class TestWishlistRepository:
    async def test_create_and_get_by_user_and_product(self, db_session, customer_user, test_tenant):
        product = await _make_product(db_session, test_tenant.id, customer_user.id)
        item = WishlistItem(
            id=f"wsh_test_{uuid.uuid4().hex[:8]}",
            tenant_id=test_tenant.id,
            user_id=customer_user.id,
            product_id=product.id,
        )
        await WishlistRepository.create_item(db_session, item)
        await db_session.commit()

        fetched = await WishlistRepository.get_item_by_user_and_product(
            db_session, customer_user.id, product.id, test_tenant.id
        )
        assert fetched is not None
        assert fetched.id == item.id

    async def test_get_items_by_user_empty_by_default(self, db_session, customer_user, test_tenant):
        items = await WishlistRepository.get_items_by_user(db_session, customer_user.id, test_tenant.id)
        assert items == []

    async def test_delete_item(self, db_session, customer_user, test_tenant):
        product = await _make_product(db_session, test_tenant.id, customer_user.id)
        item = WishlistItem(
            id=f"wsh_test_{uuid.uuid4().hex[:8]}",
            tenant_id=test_tenant.id,
            user_id=customer_user.id,
            product_id=product.id,
        )
        await WishlistRepository.create_item(db_session, item)
        await db_session.commit()

        await WishlistRepository.delete_item(db_session, item)
        await db_session.commit()

        fetched = await WishlistRepository.get_item_by_user_and_product(
            db_session, customer_user.id, product.id, test_tenant.id
        )
        assert fetched is None
