"""Personal cabinet regressions against the canonical authenticated sync contract.
The removed prototype REST contract trusted caller identity and no longer ships by default.
"""
from datetime import datetime, timezone
from sqlalchemy import func
from tests.test_mobile_sync import mobile, send, mutation, uid
from app.modules.inventory.models import Cabinet, StockLot, StockMovement
from app.modules.medication.models import Prescription, PrescriptionItem


def setup_lot(mobile, quantity=10):
    profile=mobile[3]
    cabinet,lot=uid(),uid()
    changes=[mutation('inventory.cabinets',cabinet,profile,{'name':'QA cabinet','cabinet_type':'personal'}),
        mutation('inventory.stock_lots',lot,profile,{'cabinet_id':cabinet,'drug_name_snapshot':'QA medicine','unit':'tablet','expires_on':'2027-01-01'}),
        mutation('inventory.stock_movements',uid(),profile,{'stock_lot_id':lot,'movement_type':'receive','quantity_delta':quantity})]
    result=send(mobile,changes)
    assert result.status_code==200,result.text
    assert all(r['status']=='applied' for r in result.json()['data'])
    return cabinet,lot


def balance(mobile,lot):
    with mobile[1]() as db:
        return float(db.query(func.sum(StockMovement.quantity_delta)).filter_by(stock_lot_id=lot).scalar())


def test_create_personal_cabinet(mobile):
    cabinet,_=setup_lot(mobile)
    with mobile[1]() as db:
        record=db.get(Cabinet,cabinet)
        assert record.profile_id==mobile[3]
        assert record.cabinet_type=='personal'


def test_medicine_add_delete_preserves_stock_audit(mobile):
    _,lot=setup_lot(mobile)
    assert balance(mobile,lot)==10
    result=send(mobile,[mutation('inventory.stock_lots',lot,mobile[3],{},'delete',1)])
    assert result.json()['data'][0]['status']=='applied'
    with mobile[1]() as db:
        assert db.get(StockLot,lot).deleted_at
        assert db.query(StockMovement).filter_by(stock_lot_id=lot).count()==1


def test_stepper_adjustment_does_not_double_apply_on_retry(mobile):
    _,lot=setup_lot(mobile,5)
    change=mutation('inventory.stock_movements',uid(),mobile[3],{'stock_lot_id':lot,'movement_type':'adjust','quantity_delta':1})
    assert send(mobile,[change]).status_code==200
    assert send(mobile,[change]).status_code==200
    assert balance(mobile,lot)==6


def test_negative_quantity_is_rejected_without_corrupting_stock(mobile):
    _,lot=setup_lot(mobile,5)
    change=mutation('inventory.stock_movements',uid(),mobile[3],{'stock_lot_id':lot,'movement_type':'adjust','quantity_delta':-6})
    assert send(mobile,[change]).status_code==422
    assert balance(mobile,lot)==5


def test_prescription_import_uses_correct_source_link(mobile):
    cabinet,_=setup_lot(mobile)
    rx,item,lot=uid(),uid(),uid()
    profile=mobile[3]
    changes=[mutation('medication.prescriptions',rx,profile,{'diagnosis':'QA','prescribed_on':'2026-10-14'}),
        mutation('medication.prescription_items',item,profile,{'prescription_id':rx,'drug_name_snapshot':'QA Rx','dose_amount':2,'dose_unit':'tablet'}),
        mutation('inventory.stock_lots',lot,profile,{'cabinet_id':cabinet,'prescription_item_id':item,'source_type':'prescription','drug_name_snapshot':'QA Rx','unit':'tablet'})]
    result=send(mobile,changes)
    assert result.status_code==200,result.text
    assert all(r['status']=='applied' for r in result.json()['data'])
    with mobile[1]() as db:
        assert db.get(StockLot,lot).prescription_item_id==item
        assert db.get(PrescriptionItem,item).prescription_id==rx
    invalid=mutation('inventory.stock_lots',uid(),profile,{'cabinet_id':cabinet,'source_type':'prescription','drug_name_snapshot':'Broken Rx'})
    assert send(mobile,[invalid]).status_code==422


def test_append_only_stock_events_cannot_be_edited(mobile):
    _,lot=setup_lot(mobile)
    with mobile[1]() as db:
        movement=db.query(StockMovement).filter_by(stock_lot_id=lot).one().id
    assert send(mobile,[mutation('inventory.stock_movements',movement,mobile[3],{'stock_lot_id':lot,'quantity_delta':100},'update',1)]).status_code==422
    assert balance(mobile,lot)==10
