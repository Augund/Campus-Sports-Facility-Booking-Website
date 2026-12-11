package practice;

import java.security.GeneralSecurityException;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.Base64;
import javax.crypto.SecretKeyFactory;
import javax.crypto.spec.PBEKeySpec;

final class AccountDao {
    private static final int ITERATIONS = 600_000;
    private static final String HASH_FORMAT = "pbkdf2-sha256";
    private static final SecureRandom RANDOM = new SecureRandom();

    record Account(int id, String fullName, String role) {
    }

    Account authenticate(Connection connection, String email, String password)
            throws SQLException, GeneralSecurityException {
        String sql = "SELECT user_id, full_name, password_hash, role FROM users WHERE email = ?";
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setString(1, email);
            try (ResultSet row = statement.executeQuery()) {
                if (row.next() && verify(password, row.getString("password_hash"))) {
                    return new Account(row.getInt("user_id"), row.getString("full_name"), row.getString("role"));
                }
                return null;
            }
        }
    }

    void register(Connection connection, String fullName, String studentId, String email,
                  String password, String phone) throws SQLException, GeneralSecurityException {
        String sql = """
            INSERT INTO users (full_name, student_staff_id, email, password_hash, phone, role)
            VALUES (?, ?, ?, ?, ?, 'USER')
            """;
        byte[] salt = new byte[16];
        RANDOM.nextBytes(salt);
        Base64.Encoder encoder = Base64.getEncoder();
        String hash = HASH_FORMAT + "$" + ITERATIONS + "$" + encoder.encodeToString(salt)
            + "$" + encoder.encodeToString(derive(password, salt));
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setString(1, fullName);
            statement.setString(2, studentId);
            statement.setString(3, email);
            statement.setString(4, hash);
            statement.setString(5, phone);
            statement.executeUpdate();
        }
    }

    private boolean verify(String password, String hash) throws GeneralSecurityException {
        String[] parts = hash.split("\\$", -1);
        if (parts.length != 4 || !HASH_FORMAT.equals(parts[0]) || !String.valueOf(ITERATIONS).equals(parts[1])) {
            return false;
        }
        try {
            byte[] salt = Base64.getDecoder().decode(parts[2]);
            byte[] expected = Base64.getDecoder().decode(parts[3]);
            return salt.length >= 16 && expected.length == 32
                && MessageDigest.isEqual(expected, derive(password, salt));
        } catch (IllegalArgumentException e) {
            return false;
        }
    }

    private byte[] derive(String password, byte[] salt) throws GeneralSecurityException {
        PBEKeySpec spec = new PBEKeySpec(password.toCharArray(), salt, ITERATIONS, 256);
        try {
            return SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256").generateSecret(spec).getEncoded();
        } finally {
            spec.clearPassword();
        }
    }
}
