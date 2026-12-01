from fastapi import APIRouter

from app.api.v1 import catalog

api_router = APIRouter()
api_router.include_router(catalog.router)
