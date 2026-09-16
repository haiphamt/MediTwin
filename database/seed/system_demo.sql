SELECT set_config('app.user_id', '10000000-0000-0000-0000-000000000001', true);
SELECT set_config('app.device_id', '20000000-0000-0000-0000-000000000001', true);
SELECT set_config('app.request_id', 'system-demo-seed', true);

INSERT INTO identity.users(id, email, display_name, timezone)
VALUES (
    '10000000-0000-0000-0000-000000000001',
    'patient.demo@meditwin.local',
    'Bệnh nhân Demo',
    'Asia/Ho_Chi_Minh'
) ON CONFLICT (id) DO NOTHING;

INSERT INTO identity.devices(id, user_id, platform, device_name)
VALUES (
    '20000000-0000-0000-0000-000000000001',
    '10000000-0000-0000-0000-000000000001',
    'android',
    'Demo Android'
) ON CONFLICT (id) DO NOTHING;

INSERT INTO health.profiles(id, owner_user_id, profile_type, display_name)
VALUES (
    '30000000-0000-0000-0000-000000000001',
    '10000000-0000-0000-0000-000000000001',
    'self',
    'Bệnh nhân Demo'
) ON CONFLICT (id) DO NOTHING;

INSERT INTO medication.prescriptions(id, profile_id, status)
VALUES (
    '40000000-0000-0000-0000-000000000001',
    '30000000-0000-0000-0000-000000000001',
    'draft'
) ON CONFLICT (id) DO NOTHING;

INSERT INTO medication.prescription_items(
    id, profile_id, prescription_id, drug_id, drug_release_id,
    drug_name_snapshot, strength_snapshot, dosage_form_snapshot,
    dose_amount, dose_unit, instructions
) VALUES (
    '50000000-0000-0000-0000-000000000001',
    '30000000-0000-0000-0000-000000000001',
    '40000000-0000-0000-0000-000000000001',
    'd0000000-0000-0000-0000-000000000001',
    'f0000000-0000-0000-0000-000000000001',
    'Paracetamol Demo 500 mg', '500 mg', 'tablet', 1, 'tablet', 'Uống sau ăn'
) ON CONFLICT (id) DO NOTHING;

INSERT INTO medication.schedule_rules(
    id, profile_id, prescription_item_id, drug_id, drug_release_id,
    drug_name_snapshot, dose_amount, dose_unit, recurrence_type,
    meal_relation, start_date, timezone
) VALUES (
    '60000000-0000-0000-0000-000000000001',
    '30000000-0000-0000-0000-000000000001',
    '50000000-0000-0000-0000-000000000001',
    'd0000000-0000-0000-0000-000000000001',
    'f0000000-0000-0000-0000-000000000001',
    'Paracetamol Demo 500 mg', 1, 'tablet', 'daily', 'after', current_date,
    'Asia/Ho_Chi_Minh'
) ON CONFLICT (id) DO NOTHING;

INSERT INTO medication.schedule_times(id, profile_id, schedule_id, local_time)
VALUES (
    '61000000-0000-0000-0000-000000000001',
    '30000000-0000-0000-0000-000000000001',
    '60000000-0000-0000-0000-000000000001',
    '08:00'
) ON CONFLICT (id) DO NOTHING;

INSERT INTO inventory.cabinets(id, profile_id, name, cabinet_type)
VALUES (
    '80000000-0000-0000-0000-000000000001',
    '30000000-0000-0000-0000-000000000001',
    'Tủ thuốc cá nhân', 'personal'
) ON CONFLICT (id) DO NOTHING;

INSERT INTO inventory.stock_lots(
    id, profile_id, cabinet_id, source_type, prescription_item_id, drug_id, drug_release_id,
    drug_name_snapshot, strength_snapshot, unit, lot_number, expires_on
) VALUES (
    '90000000-0000-0000-0000-000000000001',
    '30000000-0000-0000-0000-000000000001',
    '80000000-0000-0000-0000-000000000001',
    'prescription',
    '50000000-0000-0000-0000-000000000001',
    'd0000000-0000-0000-0000-000000000001',
    'f0000000-0000-0000-0000-000000000001',
    'Paracetamol Demo 500 mg', '500 mg', 'tablet', 'DEMO-LOT', current_date + 180
) ON CONFLICT (id) DO NOTHING;

INSERT INTO inventory.stock_movements(
    id, profile_id, stock_lot_id, movement_type, quantity_delta,
    recorded_by_user_id, device_id, mutation_id, reason
) VALUES (
    '91000000-0000-0000-0000-000000000001',
    '30000000-0000-0000-0000-000000000001',
    '90000000-0000-0000-0000-000000000001',
    'receive', 20,
    '10000000-0000-0000-0000-000000000001',
    '20000000-0000-0000-0000-000000000001',
    '92000000-0000-0000-0000-000000000001',
    'Demo seed only'
) ON CONFLICT (id) DO NOTHING;
