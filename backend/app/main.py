from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.core.config import settings
from app.core.database import Base, engine
from app.modules.cabinet.router import router as cabinet_router
from app.modules.chatbot.router import router as chatbot_router

# Keep the legacy SQLite prototype convenient, but never let SQLAlchemy silently
# create a second schema in PostgreSQL. PostgreSQL is managed by database/Alembic.
if settings.AUTO_CREATE_LEGACY_SCHEMA:
    Base.metadata.create_all(bind=engine)

app = FastAPI(
    title=settings.PROJECT_NAME,
    version=settings.VERSION,
    description="""
    ### 💊 MediTwin Backend - Dịch vụ Tủ Thuốc Gia Đình (Family Medicine Cabinet API)
    
    Cung cấp đầy đủ các API nghiệp vụ theo đặc tả `MediTwinUI` & `CSDL.md`:
    - **Quản lý Tủ thuốc (Cá nhân & Gia đình)**
    - **Thêm/Sửa/Xóa thuốc (Kê đơn, OTC, Custom)**
    - **Tăng/Giảm kho nhanh (Stepper `[-] [+]` & Bottom Sheet `+5, +10, +20`)**
    - **Tự động trừ tồn kho khi uống thuốc (`Auto-Deduct`)**
    - **Import thuốc tự động từ Đơn thuốc OCR**
    - **Cảnh báo Hạn sử dụng & Tồn kho thấp**
    - **Nhật ký biến động kho (Audit Transaction Log)**
    - **Trợ lý AI sức khỏe, ảnh đa phương thức và ngữ cảnh đơn thuốc**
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

# Include Cabinet module router
app.include_router(cabinet_router, prefix=settings.API_V1_STR)
app.include_router(chatbot_router)


@app.get("/", tags=["Root"])
def root():
    return {
        "message": "MediTwin Family Medicine Cabinet API Service is running!",
        "docs": "/docs",
        "version": settings.VERSION
    }
