-- Existing installations only. Run once if the view is missing.
USE campus_sports;
-- Read-only availability for browsing. Recheck under lock when booking.
CREATE SQL SECURITY INVOKER VIEW available_facility_slots AS
SELECT s.slot_id, s.facility_id, f.facility_name, s.slot_date, s.start_time, s.end_time, f.hourly_rate
FROM time_slots s JOIN facilities f ON f.facility_id = s.facility_id
WHERE f.status = 'ACTIVE' AND s.status = 'OPEN' AND s.reserved_booking_id IS NULL
  AND s.start_time >= f.opening_time AND s.end_time <= f.closing_time
  AND TIMESTAMP(s.slot_date, s.start_time) > UTC_TIMESTAMP() + INTERVAL 8 HOUR;
