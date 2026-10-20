"""Isolated legacy contract harness. Production explicitly disables these prototype APIs."""
from fastapi import FastAPI
from app.modules.inventory.router import router as inventory
from app.modules.medication.router import router as medication
from app.modules.sync.router import router as sync

app = FastAPI()
for router in (inventory, medication, sync):
    app.include_router(router, prefix='/api/v1')
