UNIVERSIDADE LUSÓFONA - BASE DE DADOS 2024/25
TRABALHO FINAL - GRUPO [I]

ALUNOS:
- [a22408702] [Afonso Rodrigues]
- [a22404033] [Miguel Lopes]
- [a22408702] [Fabio Fahrat]

==============================================================================
1. VISÃO GERAL
==============================================================================
Este projeto implementa um Sistema de Gestão de Vídeos (SGV) com base em 
SQL Server e uma aplicação cliente em Java.

O projeto inclui:
- Script SQL Mestre (DDL, DML, Views, Functions, Procedures, Triggers).
- Script de Validação e Testes Unitários.
- Aplicação Java de consola para interação com a BD.

==============================================================================
2. REQUISITOS DE SISTEMA
==============================================================================
- Microsoft SQL Server 2019 ou superior.
- SQL Server Management Studio (SSMS).
- JDK 17 ou superior (para a App Java).
- Driver JDBC (mssql-jdbc) incluído na pasta /lib.

==============================================================================
3. INSTRUÇÕES DE INSTALAÇÃO E EXECUÇÃO SQL (SEQUENCIAL)
==============================================================================

PASSO 1: PREPARAÇÃO DA BASE DE DADOS
------------------------------------------------------------------------------
O ficheiro "trabalho3.sql" é o script principal.

1. Abra o ficheiro: /sql/trabalho3.sql
2. Execute o script completo (F5).

O QUE ESTE SCRIPT FAZ:
- DROP de todas as tabelas, vistas e procedimentos antigos.
- CREATE das tabelas (Fase 1 - DDL).
- INSERT dos dados de teste (Fase 2 - DML).
- CREATE das Views, Functions, Stored Procedures e Triggers (Fase 3).

PASSO 2: VALIDAÇÃO DOS REQUISITOS (TESTES)
------------------------------------------------------------------------------
Para verificar se todas as funcionalidades pedidas no enunciado estão a funcionar
corretamente, utilize o script de validação.

1. Abra o conteúdo do ficheiro: /sql/funcoes_fase3.sql
2. Execute o script.

RESULTADOS ESPERADOS:
- Vistas: Devem apresentar tabelas com dados (Top 5 Diretores, etc.).
- Funções: Devem devolver valores inteiros (ex: contagens de filmes).
- Procedures: Devem devolver listagens filtradas (ex: Filmes do Nolan).
- Triggers: 
    > O teste de INSERT deve mostrar um novo registo na tabela sgv_audit.
    > O teste de DELETE deve mostrar que o diretor não foi apagado (isHidden=1)
      e que a ação foi registada na tabela sgv_audit.

==============================================================================
4. INSTRUÇÕES PARA A APLICAÇÃO JAVA
==============================================================================

CONFIGURAÇÃO DA LIGAÇÃO (DAO):
------------------------------------------------------------------------------
Verifique o ficheiro src/Dao.java. As credenciais predefinidas são:
- Servidor: localhost:1433
- Database: ULHT_DB25
- User: sa
- Pass: ClientS@fe!Passw0rd

COMO EXECUTAR:
------------------------------------------------------------------------------
1. Abra o projeto no VS code.
2. Certifique-se de que o ficheiro .jar do driver JDBC está no Classpath.
3. Compile e execute a classe 'App.java'.

MENU DE FUNCIONALIDADES (TESTE SEQUENCIAL):
------------------------------------------------------------------------------

[Opção 1] Inserir Ator
- Insira um ID (ex: 5001) e um Nome.
- Validação: Verifique no SQL (tabela sgv_audit) se o Trigger disparou.

[Opção 2] Apagar Ator
- Insira o ID criado anteriormente.
- O ator será removido fisicamente (conforme requisitos da Fase 1/2).

[Opção 3] Inserir Diretor
- Insira um ID (ex: 6001) e um Nome.
- O diretor será criado com isHidden = 0.

[Opção 4] Apagar Diretor (SOFT DELETE)
- Insira o ID do diretor criado (6001).
- A aplicação dirá "Sucesso", mas no SQL o diretor continua lá (isHidden=1).
- Verifique a tabela sgv_audit para confirmar o registo do evento.

[Opção 5] Listar Atores de Diretor
- Insira o nome "Christopher Nolan".
- A aplicação chama a Stored Procedure "GET_ACTORS_BY_DIRECTOR" e lista 
  os atores (ex: Leonardo DiCaprio, Cillian Murphy).

[Opção 6] Ver Auditoria
- Mostra as últimas operações registadas pelos Triggers diretamente na consola.

==============================================================================