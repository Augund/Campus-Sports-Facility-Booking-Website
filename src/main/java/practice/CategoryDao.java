package practice;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class CategoryDao {
    public record Category(int id, String name, String description) {
    }

    public List<Category> findAll(Connection connection) throws SQLException {
        String sql = "SELECT category_id, category_name, description FROM categories ORDER BY category_name";
        List<Category> categories = new ArrayList<>();
        try (PreparedStatement statement = connection.prepareStatement(sql);
             ResultSet rows = statement.executeQuery()) {
            while (rows.next()) {
                categories.add(readCategory(rows));
            }
        }
        return categories;
    }

    public Category findById(Connection connection, int id) throws SQLException {
        String sql = "SELECT category_id, category_name, description FROM categories WHERE category_id = ?";
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, id);
            try (ResultSet row = statement.executeQuery()) {
                return row.next() ? readCategory(row) : null;
            }
        }
    }

    public void insert(Connection connection, String name, String description) throws SQLException {
        String sql = "INSERT INTO categories (category_name, description) VALUES (?, ?)";
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setString(1, name);
            statement.setString(2, description);
            statement.executeUpdate();
        }
    }

    public boolean update(Connection connection, int id, String name, String description) throws SQLException {
        String sql = "UPDATE categories SET category_name = ?, description = ? WHERE category_id = ?";
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setString(1, name);
            statement.setString(2, description);
            statement.setInt(3, id);
            return statement.executeUpdate() == 1;
        }
    }

    public boolean delete(Connection connection, int id) throws SQLException {
        String sql = "DELETE FROM categories WHERE category_id = ?";
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, id);
            return statement.executeUpdate() == 1;
        }
    }

    private Category readCategory(ResultSet row) throws SQLException {
        return new Category(row.getInt("category_id"), row.getString("category_name"),
            row.getString("description"));
    }
}
