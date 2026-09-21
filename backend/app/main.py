from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.core.config import settings
from app.core.database import Base, engine
from app.modules.cabinet.router import router as cabinet_router
from app.modules.chatbot.router import router as chatbot_router
from app.modules.inventory.router import router as inventory_router
from app.modules.medication.router import router as medication_router
from app.modules.sync.router import router as sync_router

# Keep the legacy SQLite prototype convenient, but never let SQLAlchemy silently
# create a second schema in PostgreSQL. PostgreSQL is managed by database/Alembic.
if getattr(settings, "AUTO_CREATE_LEGACY_SCHEMA", False):
    Base.metadata.create_all(bind=engine)

app = FastAPI(
    title=settings.PROJECT_NAME,
    version=settings.VERSION,
    description="""
    ### 💊 MediTwin Backend - Dịch vụ Tủ Thuốc Gia Đình (Family Medicine Cabinet API)
    """,
    openapi_url=f"{settings.API_V1_STR}/openapi.json",
    docs_url="/docs",
    redoc_url="/redoc"
)

# CORS configuration for Flutter client (Mobile/Web)
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Include module routers under API prefix
app.include_router(inventory_router, prefix=settings.API_V1_STR)
app.include_router(medication_router, prefix=settings.API_V1_STR)
app.include_router(sync_router, prefix=settings.API_V1_STR)
app.include_router(cabinet_router, prefix=settings.API_V1_STR)
app.include_router(chatbot_router)


@app.get("/", tags=["Root"])
def root():
    return {
        "message": "MediTwin Family Medicine Cabinet API Service is running!",
        "docs": "/docs",
        "version": settings.VERSION
    }
