# Campus Sports Facility Booking Website

The Maven WAR combines the PlayOn public pages with the shared account system, database, and administrator tools.

## Local setup

1. Import `database/database.sql` into a fresh MySQL 8 database, then run `database/verify.sql` to check the sample records. The database is named `campus_sports`.
2. Set `CAMPUS_DB_USER` and `CAMPUS_DB_PASSWORD` in the Tomcat launch configuration. The application connects to MySQL on `127.0.0.1:3306`.
3. Build with Java 21 through `mvn clean package`, or import as an existing Maven project in Eclipse. Deploy the generated `PE_project_group.war` to Tomcat 10.1.
4. Open `/PE_project_group/`. Use the public **Login** form. Administrator accounts go to **Admin Dashboard**, and regular accounts go to the home page. **Facilities** reads the same database as the administrator list.

The example credentials are for the local coursework seed:

| Role | Email | Password |
| --- | --- | --- |
| Administrator | `admin@example.test` | `AdminDemo!306` |
| Regular user | `user@example.test` | `UserDemo!306` |

## Booking integration

The shared session supplies `userId`, `fullName`, and `role`. Public registration always assigns `USER`. The administrator filter authorizes the admin routes and validates the session token on writes.

Group C can show a slot when its start is in the future in campus time (UTC+08:00), the facility is `ACTIVE`, the slot is `OPEN` and within operating hours, and `reserved_booking_id` is null. When creating or cancelling reservations, lock the facility row before the booking and slot rows, then verify availability in the same transaction. Cancelling clears occupancy and retains `booking_slots` as history. The administrator screens exercise this database contract with seeded bookings.
