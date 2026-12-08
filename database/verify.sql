USE campus_sports;
SHOW TABLES;
SELECT role,COUNT(*) FROM users GROUP BY role;
SELECT facility_id,facility_name,status FROM facilities;
SELECT booking_reference,total_fee,status FROM bookings;
SELECT slot_id,facility_id,slot_date,start_time,reserved_booking_id FROM time_slots WHERE reserved_booking_id IS NOT NULL;
-- Must return zero: a non-cancelled reservation pointer with wrong scope/status or no history row.
SELECT COUNT(*) AS inconsistent_active_slots FROM time_slots s JOIN bookings b ON s.reserved_booking_id=b.booking_id
LEFT JOIN booking_slots bs ON bs.booking_id=b.booking_id AND bs.slot_id=s.slot_id
WHERE b.status='CANCELLED' OR b.facility_id<>s.facility_id OR b.booking_date<>s.slot_date OR bs.booking_id IS NULL;
