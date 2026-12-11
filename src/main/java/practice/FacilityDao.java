package practice;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Time;
import java.time.LocalTime;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

public class FacilityDao {
    public record PublicFacility(int id, String name, String category, String location, int capacity,
                                 LocalTime opening, LocalTime closing, BigDecimal hourlyRate,
                                 String status, String description, String rules) {
        public int imageNumber() {
            return (id - 1) % 3 + 1;
        }

        /** Image used by the public facilities cards (mirrors the legacy static layout). */
        public String imageFile() {
            return "images/facilities/" + name.replace(' ', '_') + ".jpg";
        }

        /** Hourly rate without trailing zeros so the card shows "RM 10" rather than "RM 10.00". */
        public String rateText() {
            return hourlyRate == null ? "0" : hourlyRate.stripTrailingZeros().toPlainString();
        }
    }

    public List<PublicFacility> findPublic(Connection connection) throws SQLException {
        String sql = """
            SELECT f.facility_id, f.facility_name, c.category_name, f.location, f.capacity,
                   f.opening_time, f.closing_time, f.hourly_rate, f.status, f.description, f.rules
            FROM facilities f JOIN categories c ON f.category_id = c.category_id
            WHERE f.status <> 'INACTIVE'
            ORDER BY f.facility_id
            """;
        List<PublicFacility> facilities = new ArrayList<>();
        try (PreparedStatement statement = connection.prepareStatement(sql);
             ResultSet rows = statement.executeQuery()) {
            while (rows.next()) {
                facilities.add(new PublicFacility(rows.getInt("facility_id"), rows.getString("facility_name"),
                    rows.getString("category_name"), rows.getString("location"), rows.getInt("capacity"),
                    rows.getObject("opening_time", LocalTime.class), rows.getObject("closing_time", LocalTime.class),
                    rows.getBigDecimal("hourly_rate"), rows.getString("status"), rows.getString("description"),
                    rows.getString("rules")));
            }
        }
        return facilities;
    }

    public List<Facility> findAll(Connection connection) throws SQLException {
        String sql = """
            SELECT f.facility_id, f.facility_name, c.category_name, f.hourly_rate, f.status
            FROM facilities f
            JOIN categories c ON f.category_id = c.category_id
            ORDER BY f.facility_id
            """;
        List<Facility> facilities = new ArrayList<>();

        try (PreparedStatement statement = connection.prepareStatement(sql);
             ResultSet rows = statement.executeQuery()) {
            while (rows.next()) {
                facilities.add(new Facility(
                    rows.getInt("facility_id"),
                    rows.getString("facility_name"),
                    rows.getString("category_name"),
                    rows.getBigDecimal("hourly_rate"),
                    rows.getString("status")
                ));
            }
        }
        return facilities;
    }

    public Map<Integer, String> findCategories(Connection connection) throws SQLException {
        String sql = "SELECT category_id, category_name FROM categories ORDER BY category_name";
        Map<Integer, String> categories = new LinkedHashMap<>();

        try (PreparedStatement statement = connection.prepareStatement(sql);
             ResultSet rows = statement.executeQuery()) {
            while (rows.next()) {
                categories.put(rows.getInt("category_id"), rows.getString("category_name"));
            }
        }
        return categories;
    }

    public Map<String, String> findForEdit(Connection connection, int facilityId) throws SQLException {
        String sql = """
            SELECT category_id, facility_name, location, capacity, description, rules, hourly_rate
            FROM facilities
            WHERE facility_id = ?
            """;

        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, facilityId);
            try (ResultSet row = statement.executeQuery()) {
                if (!row.next()) {
                    return Map.of();
                }
                return Map.of(
                    "categoryId", row.getString("category_id"),
                    "name", row.getString("facility_name"),
                    "location", row.getString("location"),
                    "capacity", row.getString("capacity"),
                    "description", row.getString("description"),
                    "rules", row.getString("rules"),
                    "hourlyRate", row.getString("hourly_rate")
                );
            }
        }
    }

    public boolean insert(Connection connection, int categoryId, String name, String location,
                          int capacity, String description, String rules, LocalTime openingTime,
                          LocalTime closingTime, BigDecimal hourlyRate) throws SQLException {
        String sql = """
            INSERT INTO facilities
                (category_id, facility_name, location, capacity, description, rules,
                 opening_time, closing_time, hourly_rate)
            SELECT category_id, ?, ?, ?, ?, ?, ?, ?, ?
            FROM categories
            WHERE category_id = ?
            """;

        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setString(1, name);
            statement.setString(2, location);
            statement.setInt(3, capacity);
            statement.setString(4, description);
            statement.setString(5, rules);
            statement.setTime(6, Time.valueOf(openingTime));
            statement.setTime(7, Time.valueOf(closingTime));
            statement.setBigDecimal(8, hourlyRate);
            statement.setInt(9, categoryId);
            return statement.executeUpdate() == 1;
        }
    }

    public boolean update(Connection connection, int facilityId, int categoryId, String name,
                          String location, int capacity, String description, String rules,
                          BigDecimal hourlyRate) throws SQLException {
        String sql = """
            UPDATE facilities f
            JOIN categories c ON c.category_id = ?
            SET f.category_id = c.category_id, f.facility_name = ?, f.location = ?,
                f.capacity = ?, f.description = ?, f.rules = ?, f.hourly_rate = ?
            WHERE f.facility_id = ?
            """;

        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, categoryId);
            statement.setString(2, name);
            statement.setString(3, location);
            statement.setInt(4, capacity);
            statement.setString(5, description);
            statement.setString(6, rules);
            statement.setBigDecimal(7, hourlyRate);
            statement.setInt(8, facilityId);
            return statement.executeUpdate() == 1;
        }
    }

    public void deactivate(Connection connection, int facilityId) throws SQLException {
        String sql = "UPDATE facilities SET status = 'INACTIVE' WHERE facility_id = ? AND status <> 'INACTIVE'";
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, facilityId);
            statement.executeUpdate();
        }
    }

    public boolean delete(Connection connection, int facilityId) throws SQLException {
        String sql = "DELETE FROM facilities WHERE facility_id = ?";
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, facilityId);
            return statement.executeUpdate() == 1;
        }
    }
}
