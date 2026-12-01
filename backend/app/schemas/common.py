from typing import Generic, TypeVar

from pydantic import BaseModel

T = TypeVar("T")


class PageMeta(BaseModel):
    page: int
    limit: int
    total: int
    pages: int


class Page(BaseModel, Generic[T]):  # noqa: UP046 - Pydantic generic syntax
    data: list[T]
    meta: PageMeta


def build_page_meta(page: int, limit: int, total: int) -> PageMeta:
    pages = (total + limit - 1) // limit if total > 0 else 0
    return PageMeta(page=page, limit=limit, total=total, pages=pages)
