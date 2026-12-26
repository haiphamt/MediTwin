from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.core.config import settings
from app.core.database import Base, engine
from app.modules.cabinet.router import router as cabinet_router
from app.modules.chatbot.router import router as chatbot_router
from app.modules.inventory.router import router as inventory_router
from app.modules.medication.router import router as medication_router
from app.modules.medication.mobile_router import router as mobile_medication_router
from app.modules.community.router import router as community_router
from app.modules.community.admin_router import router as community_admin_router
from app.modules.auth.router import router as auth_router
from app.modules.community.errors import install_community_errors
from app.modules.sync.mobile_router import router as sync_router
from app.modules.notification.router import router as notification_router
from app.modules.identity.router import router as identity_router
from app.modules.health.router import router as health_router
from app.modules.sharing.router import router as family_router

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
if settings.ENABLE_LEGACY_API:
    # Prototype endpoints trust caller-provided identity. Keep them off in deployments.
    app.include_router(inventory_router, prefix=settings.API_V1_STR)
    app.include_router(medication_router, prefix=settings.API_V1_STR)
    app.include_router(cabinet_router, prefix=settings.API_V1_STR)
app.include_router(sync_router, prefix=settings.API_V1_STR)
app.include_router(mobile_medication_router, prefix=settings.API_V1_STR)
app.include_router(notification_router, prefix=settings.API_V1_STR)
app.include_router(identity_router, prefix=settings.API_V1_STR)
app.include_router(health_router, prefix=settings.API_V1_STR)
app.include_router(family_router, prefix=settings.API_V1_STR)
app.include_router(chatbot_router)
app.include_router(community_router, prefix=settings.API_V1_STR)
app.include_router(community_admin_router, prefix=settings.API_V1_STR)
app.include_router(auth_router, prefix=settings.API_V1_STR)
install_community_errors(app)


@app.get("/", tags=["Root"])
def root():
    return {
        "message": "MediTwin Family Medicine Cabinet API Service is running!",
        "docs": "/docs",
        "version": settings.VERSION
    }
