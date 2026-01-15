UNIVERSIDADE LUSÓFONA - BASE DE DADOS 2024/25
TRABALHO FINAL - GRUPO [I]

ALUNOS:
- [a22408702] [Afonso Rodrigues]
- [a22404033] [Miguel Lopes]
- [a22408702] [Fabio Fahrat]

ESTRUTURA DO PROJETO:
/sql -> Contém o script de criação da BD e ficheiros utilitarios (DDL/DML/Triggers).
/src -> Contém o código fonte Java (App e Dao).
/lib -> Contém o driver JDBC necessário.

COMO EXECUTAR (VS CODE):
1. SQL:
   - Abra o ficheiro "sql/BD24_GrupoX_Final.sql".
   - Execute todo o script para criar a base de dados e inserir os dados de teste.

2. JAVA:
   - Certifique-se que o Docker está a correr.
   - Abra a pasta do projeto no VS Code (File -> Open Folder).
   - Abra o ficheiro "src/App.java".
   - Clique em "Run" ou "Run Java".
   
NOTAS:
- A password da BD está configurada em "src/Dao.java".
- Não é necessária importação de CSVs externos (os dados são inseridos via SQL).