package practice;

import java.sql.Connection;
import java.sql.SQLException;
import java.util.HashMap;
import java.util.Map;
import java.util.TreeMap;
import jakarta.servlet.ServletContext;

final class FacilityImages {
    static final String DEFAULT = "images/facility-default.svg";
    private final Map<String, String> choices = new TreeMap<>();

    FacilityImages(ServletContext context) {
        choices.put(DEFAULT, "Default illustration");
        var paths = context.getResourcePaths("/images/facilities/");
        if (paths == null) return;
        for (String path : paths) {
            if (path.length() <= 256 && path.matches("(?i)/images/facilities/[a-z0-9_-]+[.](jpg|jpeg|png|webp)")) {
                String label = path.substring(path.lastIndexOf('/') + 1, path.lastIndexOf('.'));
                choices.put(path.substring(1), label.replace('_', ' '));
            }
        }
    }

    Map<String, String> choices() {
        return choices;
    }

    String resolve(String stored, String legacy) {
        String path = stored == null || stored.isBlank() ? legacy : stored;
        return choices.containsKey(path) ? path : DEFAULT;
    }

    String forEdit(Connection connection, int id, String name) throws SQLException {
        try (var query = connection.prepareStatement("SELECT image_url FROM facilities WHERE facility_id = ?")) {
            query.setInt(1, id);
            try (var row = query.executeQuery()) {
                return resolve(row.next() ? row.getString(1) : null,
                    "images/facilities/" + name.replace(' ', '_') + ".jpg");
            }
        }
    }

    // The insert and this update must use the same MySQL connection and transaction.
    void save(Connection connection, int id, String image) throws SQLException {
        String key = id == 0 ? "LAST_INSERT_ID()" : "?";
        try (var update = connection.prepareStatement(
                "UPDATE facilities SET image_url = ? WHERE facility_id = " + key)) {
            update.setString(1, image);
            if (id != 0) update.setInt(2, id);
            if (update.executeUpdate() != 1) throw new SQLException("Facility image could not be saved.");
        }
    }

    Map<Integer, String> load(Connection connection) throws SQLException {
        var images = new HashMap<Integer, String>();
        try (var query = connection.prepareStatement(
                "SELECT facility_id, image_url FROM facilities WHERE image_url IS NOT NULL AND status <> 'INACTIVE'");
             var rows = query.executeQuery()) {
            while (rows.next()) images.put(rows.getInt(1), rows.getString(2));
        }
        return images;
    }
}
