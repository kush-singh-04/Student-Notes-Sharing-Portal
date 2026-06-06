package db;



import java.sql.Connection;
import java.sql.DriverManager;

public class DBConnection {

    public static Connection getConnection() {

        Connection con = null;

        try {

            Class.forName("com.mysql.cj.jdbc.Driver");

            con = DriverManager.getConnection(
                "jdbc:mysql://localhost:3306/notes_portal",
                "root",
                "Kush@12345");

            System.out.println("Database Connected");

        } catch(Exception e) {
            e.printStackTrace();
        }

        return con;
    }

    public static void main(String[] args) {

        Connection con = getConnection();

        if(con != null) {
            System.out.println("Connection Success");
        } else {
            System.out.println("Connection Failed");
        }
    }
}
