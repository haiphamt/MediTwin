"""
Backward compatibility layer for legacy cabinet models.
All domain models are now centralized under their canonical schema packages:
- app.modules.inventory.models (Cabinet, StockLot, StockMovement, CurrentStock)
- app.modules.sharing.models (Family, FamilyMember, CaregiverGrant, ProfileShare)
"""

from app.modules.inventory.models import Cabinet, StockLot, StockMovement, CurrentStock
from app.modules.sharing.models import Family, FamilyMember, CaregiverGrant, ProfileShare

# Legacy aliases
MedicineCabinet = Cabinet
CabinetItem = StockLot
CabinetItemTransaction = StockMovement

__all__ = [
    "Cabinet",
    "StockLot",
    "StockMovement",
    "CurrentStock",
    "MedicineCabinet",
    "CabinetItem",
    "CabinetItemTransaction",
    "Family",
    "FamilyMember",
    "CaregiverGrant",
    "ProfileShare",
]
