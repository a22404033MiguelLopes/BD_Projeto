// UNIVERSIDADE LUSÓFONA - BASE DE DADOS 2024/25
// TRABALHO FINAL - GRUPO [I]

// ALUNOS:
// - [a22408702] [Afonso Rodrigues]
// - [a22404033] [Miguel Lopes]
// - [a22408702] [Fabio Fahrat]

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class Dao {

    private static final String SERVIDOR = "localhost";
    private static final String PORTA = "1433";
    private static final String BASE_DADOS = "ULHT_DB25";
    private static final String UTILIZADOR = "sa";
    private static final String SENHA = "ClientS@fe!Passw0rd";

    private static final String STRING_CONEXAO = String.format(
        "jdbc:sqlserver://%s:%s;databaseName=%s;encrypt=false;trustServerCertificate=true;",
        SERVIDOR, PORTA, BASE_DADOS
    );

    public static Connection getConnection() throws SQLException {
        try {
            Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
        } catch (ClassNotFoundException e) {
            System.out.println("Erro: Driver não encontrado.");
        }
        
        return DriverManager.getConnection(STRING_CONEXAO, UTILIZADOR, SENHA);
    }
}