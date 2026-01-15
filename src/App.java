// UNIVERSIDADE LUSÓFONA - BASE DE DADOS 2024/25
// TRABALHO FINAL - GRUPO [I]

// ALUNOS:
// - [a22408702] [Afonso Rodrigues]
// - [a22404033] [Miguel Lopes]
// - [a22408702] [Fabio Fahrat]


import java.sql.*;
import java.util.Scanner;

public class App {

    public static void main(String[] args) {
        Scanner leitor = new Scanner(System.in);

        try (Connection conexao = Dao.getConnection()) {
            System.out.println("--- LIGAÇÃO BEM SUCEDIDA \"" + conexao + "\" ---");
        } catch (SQLException e) {
            System.out.println("ERRO CRÍTICO: Não foi possível ligar à BD.");
            return;
        }

        while (true) {
            System.out.println("\nMENU SGV");
            System.out.println("1. Inserir Ator");
            System.out.println("2. Apagar Ator");
            System.out.println("3. Inserir Diretor");
            System.out.println("4. Apagar Diretor");
            System.out.println("5. Listar Atores de Diretor");
            System.out.println("6. Ver Auditoria");
            System.out.println("0. Sair");
            System.out.print("Opção: ");

            String opcao = leitor.nextLine();
            if (opcao.equals("0")) break;

            try (Connection conexao = Dao.getConnection()) {
                switch (opcao) {
                    case "1":
                        inserir(conexao, leitor, "INSERT INTO dbo.sgv_actors VALUES (?, ?, ?)", 3);
                        break;
                    case "2":
                        apagar(conexao, leitor, "DELETE FROM dbo.sgv_actors WHERE actorId = ?");
                        break;
                    case "3":
                        inserir(conexao, leitor, "INSERT INTO dbo.sgv_directors VALUES (?, ?, 0)", 2);
                        break;
                    case "4":
                        apagar(conexao, leitor, "DELETE FROM dbo.sgv_directors WHERE directorId = ?");
                        break;
                    case "5":
                        listarAtores(conexao, leitor);
                        break;
                    case "6":
                        verAuditoria(conexao);
                        break;
                    default:
                        System.out.println("Opção inválida.");
                }
            } catch (SQLException e) {
                System.out.println("Erro SQL: " + e.getMessage());
            } catch (Exception e) {
                System.out.println("Erro: Verifica se escreveste números corretamente.");
            }
        }
        leitor.close();
    }

    static void inserir(Connection conexao, Scanner leitor, String sql, int totalParametros) throws SQLException {
        System.out.print("ID: ");
        int id = Integer.parseInt(leitor.nextLine());
        System.out.print("Nome: ");
        String nome = leitor.nextLine();

        PreparedStatement instrucao = conexao.prepareStatement(sql);
        instrucao.setInt(1, id);
        instrucao.setString(2, nome);

        if (totalParametros == 3) {
            System.out.print("Género (M/F): ");
            instrucao.setString(3, leitor.nextLine());
        }

        instrucao.executeUpdate();
        System.out.println(">> Sucesso.");
    }

    static void apagar(Connection conexao, Scanner leitor, String sql) throws SQLException {
        System.out.print("ID para apagar: ");
        int id = Integer.parseInt(leitor.nextLine());

        PreparedStatement instrucao = conexao.prepareStatement(sql);
        instrucao.setInt(1, id);
        instrucao.executeUpdate();
        System.out.println(">> Comando executado.");
    }

    static void listarAtores(Connection conexao, Scanner leitor) throws SQLException {
        System.out.print("Nome do Diretor: ");
        String nome = leitor.nextLine();

        CallableStatement procedimento = conexao.prepareCall("{call dbo.GET_ACTORS_BY_DIRECTOR(?, ?)}");
        procedimento.setInt(1, 10);
        procedimento.setString(2, nome);
        ResultSet resultados = procedimento.executeQuery();

        System.out.println("--- Resultados ---");
        while (resultados.next()) {
            System.out.println("- " + resultados.getString("actorName"));
        }
    }

    static void verAuditoria(Connection conexao) throws SQLException {
        ResultSet resultados = conexao.createStatement().executeQuery("SELECT TOP 5 * FROM dbo.sgv_audit ORDER BY auditId DESC");
        System.out.println("DATA                | TIPO       | DETALHES");
        System.out.println("------------------------------------------------");
        while (resultados.next()) {
            System.out.println(resultados.getTimestamp("operationTimestamp") + " | " + resultados.getString("operationType") + " | " + resultados.getString("details"));
        }
    }
}