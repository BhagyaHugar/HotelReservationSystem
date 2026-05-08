import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.Statement;
import java.nio.file.Files;
import java.nio.file.Paths;

public class InitDB {
    public static void main(String[] args) {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            // Connect to default MySQL, not specific DB yet, because we might drop/create it
            Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/?useSSL=false&serverTimezone=UTC&allowMultiQueries=true", "root", "");
            String sql = new String(Files.readAllBytes(Paths.get("database.sql")));
            Statement stmt = conn.createStatement();
            stmt.execute(sql);
            System.out.println("Database reset successful!");
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
