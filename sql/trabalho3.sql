/* ==========================================================================
   UNIVERSIDADE LUSÓFONA - BASE DE DADOS 2024/25
   TRABALHO FINAL - GRUPO [I]

   ALUNOS:
   - [a22408702] [Afonso Rodrigues]
   - [a22404033] [Miguel Lopes]
   - [a22408702] [Fabio Fahrat]
   ========================================================================== */

USE ULHT_DB25;
GO
    
/* ==========================================================================
   FASE 1: MODELAÇÃO E CRIAÇÃO DE ESTRUTURAS (DDL)
   OBJETIVO: Definição do esquema relacional, chaves primárias e estrangeiras.
   ========================================================================== */

-- LIMPEZA DE AMBIENTE
-- Remove objetos existentes para garantir que o script é re-executável (Re-runnable)
-- A ordem é inversa à criação devido às dependências (Foreign Keys).
IF OBJECT_ID('dbo.sgv_audit', 'U') IS NOT NULL DROP TABLE dbo.sgv_audit;
IF OBJECT_ID('dbo.sgv_actor_movie', 'U') IS NOT NULL DROP TABLE dbo.sgv_actor_movie;
IF OBJECT_ID('dbo.sgv_directors_movies', 'U') IS NOT NULL DROP TABLE dbo.sgv_directors_movies;
IF OBJECT_ID('dbo.sgv_genres_movies', 'U') IS NOT NULL DROP TABLE dbo.sgv_genres_movies;
IF OBJECT_ID('dbo.sgv_movie_votes', 'U') IS NOT NULL DROP TABLE dbo.sgv_movie_votes;
IF OBJECT_ID('dbo.sgv_movie_platforms', 'U') IS NOT NULL DROP TABLE dbo.sgv_movie_platforms;
IF OBJECT_ID('dbo.sgv_interactions', 'U') IS NOT NULL DROP TABLE dbo.sgv_interactions;
IF OBJECT_ID('dbo.sgv_movies', 'U') IS NOT NULL DROP TABLE dbo.sgv_movies;
IF OBJECT_ID('dbo.sgv_actors', 'U') IS NOT NULL DROP TABLE dbo.sgv_actors;
IF OBJECT_ID('dbo.sgv_directors', 'U') IS NOT NULL DROP TABLE dbo.sgv_directors;
IF OBJECT_ID('dbo.sgv_genres', 'U') IS NOT NULL DROP TABLE dbo.sgv_genres;
IF OBJECT_ID('dbo.sgv_platforms', 'U') IS NOT NULL DROP TABLE dbo.sgv_platforms;
IF OBJECT_ID('dbo.sgv_age_ratings', 'U') IS NOT NULL DROP TABLE dbo.sgv_age_ratings;
IF OBJECT_ID('dbo.sgv_countries', 'U') IS NOT NULL DROP TABLE dbo.sgv_countries;
IF OBJECT_ID('dbo.sgv_continents', 'U') IS NOT NULL DROP TABLE dbo.sgv_continents;

-- Limpeza de Objetos da Fase 3 (Vistas, Funções, Procedures, Triggers)
IF OBJECT_ID('dbo.VIEW_TOP_5_DIRECTORS', 'V') IS NOT NULL DROP VIEW dbo.VIEW_TOP_5_DIRECTORS;
IF OBJECT_ID('dbo.VIEW_TOP_10_ACTORS', 'V') IS NOT NULL DROP VIEW dbo.VIEW_TOP_10_ACTORS;
IF OBJECT_ID('dbo.VIEW_COUNTRIES_LESS_5_MOVIES', 'V') IS NOT NULL DROP VIEW dbo.VIEW_COUNTRIES_LESS_5_MOVIES;
IF OBJECT_ID('dbo.VIEW_CONTINENTS_MORE_10_MOVIES', 'V') IS NOT NULL DROP VIEW dbo.VIEW_CONTINENTS_MORE_10_MOVIES;
GO

-- CRIAÇÃO DE TABELAS (DDL)

-- Tabelas de Domínio (Lookups/Catálogos)
CREATE TABLE dbo.sgv_continents (
    continentId INT IDENTITY(1,1) PRIMARY KEY,
    continentName VARCHAR(50) NOT NULL
);

CREATE TABLE dbo.sgv_countries (
    countryId INT IDENTITY(1,1) PRIMARY KEY,
    countryName VARCHAR(100) NOT NULL,
    continentId INT REFERENCES dbo.sgv_continents(continentId) -- FK para Continente
);

CREATE TABLE dbo.sgv_age_ratings (
    ageRatingId INT IDENTITY(1,1) PRIMARY KEY,
    label VARCHAR(20) NOT NULL
);

CREATE TABLE dbo.sgv_platforms (
    platformId INT IDENTITY(1,1) PRIMARY KEY,
    platformName VARCHAR(100) NOT NULL
);

CREATE TABLE dbo.sgv_genres (
    genreId INT PRIMARY KEY,
    genreName VARCHAR(100) UNIQUE NOT NULL
);

-- Tabelas de Entidades Principais
CREATE TABLE dbo.sgv_actors (
    actorId INT PRIMARY KEY,
    actorName VARCHAR(255) NOT NULL,
    actorGender CHAR(1) CHECK (actorGender IN ('M','F')) -- Constraint de integridade de domínio
);

CREATE TABLE dbo.sgv_directors (
    directorId INT PRIMARY KEY,
    directorName VARCHAR(255) NOT NULL,
    isHidden BIT NOT NULL DEFAULT 0 -- Campo de suporte ao Soft Delete (Requisito 3.1)
);

-- Tabela Central (Filmes)
CREATE TABLE dbo.sgv_movies (
    movieId INT PRIMARY KEY,
    movieName VARCHAR(255) NOT NULL,
    movieDuration FLOAT,
    movieBudget INT CHECK (movieBudget >= 0),
    movieReleaseDate DATE,
    insertionDate DATETIME DEFAULT '2026-01-01',
    countryId INT REFERENCES dbo.sgv_countries(countryId),
    continentId INT REFERENCES dbo.sgv_continents(continentId),
    ageRatingId INT REFERENCES dbo.sgv_age_ratings(ageRatingId)
);

-- Tabelas Dependentes e de Associação (N:M)
CREATE TABLE dbo.sgv_movie_votes (
    movieId INT PRIMARY KEY REFERENCES dbo.sgv_movies(movieId), -- Relação 1:1 ou 1:0..1 com Movies
    movieRating DECIMAL(3,1) CHECK (movieRating BETWEEN 0 AND 10),
    movieRatingCount INT
);

CREATE TABLE dbo.sgv_actor_movie (
    actorId INT REFERENCES dbo.sgv_actors(actorId),
    movieId INT REFERENCES dbo.sgv_movies(movieId),
    PRIMARY KEY (actorId, movieId) -- Chave Composta
);

CREATE TABLE dbo.sgv_directors_movies (
    directorId INT REFERENCES dbo.sgv_directors(directorId),
    movieId INT REFERENCES dbo.sgv_movies(movieId),
    PRIMARY KEY (directorId, movieId) -- Chave Composta
);

CREATE TABLE dbo.sgv_genres_movies (
    genreId INT REFERENCES dbo.sgv_genres(genreId),
    movieId INT REFERENCES dbo.sgv_movies(movieId),
    PRIMARY KEY (genreId, movieId) -- Chave Composta
);

CREATE TABLE dbo.sgv_movie_platforms (
    platformId INT REFERENCES dbo.sgv_platforms(platformId),
    movieId INT REFERENCES dbo.sgv_movies(movieId),
    PRIMARY KEY (platformId, movieId) -- Chave Composta
);

CREATE TABLE dbo.sgv_interactions (
    interactionId INT IDENTITY(1,1) PRIMARY KEY,
    movieId INT REFERENCES dbo.sgv_movies(movieId),
    interactionType VARCHAR(50),
    interactionTimestamp DATETIME DEFAULT GETDATE()
);
GO

/* ==========================================================================
   FASE 2: INSERÇÃO E MANIPULAÇÃO DE DADOS (DML)
   OBJETIVO: Povoamento da BD com dados de teste.
   NOTA: Utiliza-se INSERT direto para garantir a consistência das FKs.
   ========================================================================== */

-- Inserção em Tabelas de Catálogo
INSERT INTO dbo.sgv_continents (continentName) VALUES 
('Europe'), ('North America'), ('South America'), ('Asia'), ('Oceania'), ('Africa');

INSERT INTO dbo.sgv_age_ratings (label) VALUES 
('-10'), ('10-12'), ('13-15'), ('16-18'), ('18+');

INSERT INTO dbo.sgv_platforms (platformName) VALUES 
('Netflix'), ('HBO'), ('Disney+'), ('Amazon Prime'), ('Hulu');

INSERT INTO dbo.sgv_countries (countryName, continentId) VALUES 
('Portugal', 1), ('Spain', 1), ('France', 1), ('Germany', 1), ('UK', 1),
('USA', 2), ('Canada', 2), 
('Brazil', 3), 
('Japan', 4), ('India', 4);

INSERT INTO dbo.sgv_genres (genreId, genreName) VALUES 
(1, 'Science Fiction'), (2, 'Drama'), (3, 'Action'), (4, 'Comedy');

-- Inserção de Atores (Inclui Cillian Murphy para teste da App Java)
INSERT INTO dbo.sgv_actors (actorId, actorName, actorGender) VALUES 
(2001, 'Leonardo DiCaprio', 'M'), 
(2002, 'Matthew McConaughey', 'M'), 
(2003, 'Anne Hathaway', 'F'),
(9000, 'Cillian Murphy', 'M'); 

-- Inserção de Diretores (Inclui Nolan para teste da App Java)
INSERT INTO dbo.sgv_directors (directorId, directorName, isHidden) VALUES 
(3001, 'Christopher Nolan', 0),
(3002, 'Steven Spielberg', 0);

-- Inserção de Filmes (Inclui Oppenheimer para teste da App Java)
INSERT INTO dbo.sgv_movies (movieId, movieName, movieDuration, movieBudget, movieReleaseDate, countryId, continentId, ageRatingId) VALUES 
(1001, 'Inception', 148, 160000000, '2010-07-16', 6, 2, 3), -- USA
(1002, 'Interstellar', 169, 165000000, '2014-11-07', 6, 2, 3),
(7000, 'Oppenheimer', 180, 100000000, '2023-07-21', 6, 2, 4);

-- Inserção nas Tabelas de Associação (Ligações)
INSERT INTO dbo.sgv_actor_movie (actorId, movieId) VALUES 
(2001, 1001), 
(2002, 1002), 
(2003, 1002), 
(9000, 7000); 

INSERT INTO dbo.sgv_directors_movies (directorId, movieId) VALUES 
(3001, 1001), 
(3001, 1002), 
(3001, 7000); 

INSERT INTO dbo.sgv_movie_votes (movieId, movieRating, movieRatingCount) VALUES 
(1001, 8.8, 2000000), 
(1002, 8.6, 1500000);


/* ==========================================================================
   FASE 3: PROGRAMAÇÃO EM BASE DE DADOS
   OBJETIVO: Implementação de lógica de negócio via T-SQL.
   ========================================================================== */

-- Tabela de Auditoria (Suporte aos Triggers da Fase 3)
CREATE TABLE dbo.sgv_audit (
    auditId INT IDENTITY(1,1) PRIMARY KEY,
    tableName VARCHAR(100) NOT NULL,
    operationType VARCHAR(10) NOT NULL,
    operationTimestamp DATETIME DEFAULT GETDATE(),
    userName NVARCHAR(128) DEFAULT SUSER_SNAME(),
    details NVARCHAR(MAX)
);
GO

-- VISTAS (VIEWS)

-- Limpeza preventiva de objetos
IF OBJECT_ID('dbo.VIEW_TOP_5_DIRECTORS', 'V') IS NOT NULL DROP VIEW dbo.VIEW_TOP_5_DIRECTORS;
GO
-- Vista 1: Identifica os 5 diretores mais ativos (que não estejam ocultos)
CREATE VIEW dbo.VIEW_TOP_5_DIRECTORS AS
SELECT TOP 5 d.directorName, COUNT(dm.movieId) AS totalMovies
FROM dbo.sgv_directors d
JOIN dbo.sgv_directors_movies dm ON d.directorId = dm.directorId
WHERE d.isHidden = 0
GROUP BY d.directorName
ORDER BY totalMovies DESC;
GO

IF OBJECT_ID('dbo.VIEW_TOP_10_ACTORS', 'V') IS NOT NULL DROP VIEW dbo.VIEW_TOP_10_ACTORS;
GO
-- Vista 2: Identifica os 10 atores com mais participações em filmes
CREATE VIEW dbo.VIEW_TOP_10_ACTORS AS
SELECT TOP 10 a.actorName, COUNT(am.movieId) AS totalMovies
FROM dbo.sgv_actors a JOIN dbo.sgv_actor_movie am ON a.actorId = am.actorId
GROUP BY a.actorName ORDER BY totalMovies DESC;
GO

IF OBJECT_ID('dbo.VIEW_COUNTRIES_LESS_5_MOVIES', 'V') IS NOT NULL DROP VIEW dbo.VIEW_COUNTRIES_LESS_5_MOVIES;
GO
-- Vista 3: Países com baixa produção cinematográfica (menos de 5 filmes registados)
CREATE VIEW dbo.VIEW_COUNTRIES_LESS_5_MOVIES AS
SELECT c.countryName, COUNT(m.movieId) AS totalMovies
FROM dbo.sgv_countries c LEFT JOIN dbo.sgv_movies m ON c.countryId = m.countryId
GROUP BY c.countryName HAVING COUNT(m.movieId) < 5;
GO

IF OBJECT_ID('dbo.VIEW_CONTINENTS_MORE_10_MOVIES', 'V') IS NOT NULL DROP VIEW dbo.VIEW_CONTINENTS_MORE_10_MOVIES;
GO
-- Vista 4: Continentes com alta produção (mais de 10 filmes)
CREATE VIEW dbo.VIEW_CONTINENTS_MORE_10_MOVIES AS
SELECT co.continentName, COUNT(m.movieId) AS totalMovies
FROM dbo.sgv_continents co JOIN dbo.sgv_movies m ON co.continentId = m.continentId
GROUP BY co.continentName HAVING COUNT(m.movieId) > 10;
GO


-- FUNÇÕES (UDFS)

IF OBJECT_ID('dbo.COUNT_MOVIES_MONTH_YEAR', 'FN') IS NOT NULL DROP FUNCTION dbo.COUNT_MOVIES_MONTH_YEAR;
GO
-- Função Escalar: Conta filmes lançados num determinado mês e ano
CREATE FUNCTION dbo.COUNT_MOVIES_MONTH_YEAR (@month INT, @year INT) RETURNS INT AS
BEGIN
    RETURN (SELECT COUNT(*) FROM dbo.sgv_movies WHERE MONTH(movieReleaseDate) = @month AND YEAR(movieReleaseDate) = @year);
END
GO

IF OBJECT_ID('dbo.COUNT_MOVIES_DIRECTOR', 'FN') IS NOT NULL DROP FUNCTION dbo.COUNT_MOVIES_DIRECTOR;
GO
-- Função Escalar: Conta filmes de um diretor específico (excluindo diretores ocultos)
CREATE FUNCTION dbo.COUNT_MOVIES_DIRECTOR (@directorName VARCHAR(255)) RETURNS INT AS
BEGIN
    RETURN (SELECT COUNT(dm.movieId) FROM dbo.sgv_directors d JOIN dbo.sgv_directors_movies dm ON d.directorId = dm.directorId WHERE d.directorName = @directorName AND d.isHidden = 0);
END
GO

-- STORED PROCEDURES

IF OBJECT_ID('dbo.GET_ACTORS_BY_DIRECTOR', 'P') IS NOT NULL DROP PROCEDURE dbo.GET_ACTORS_BY_DIRECTOR;
GO
-- Stored Procedure (Utilizada na App Java - Opção 5):
-- Devolve a lista de atores que trabalharam com um determinado diretor, ordenados por colaborações.
CREATE PROCEDURE dbo.GET_ACTORS_BY_DIRECTOR @num INT, @directorName VARCHAR(255) AS
BEGIN
    SELECT TOP (@num) a.actorName, COUNT(m.movieId) AS collaborations
    FROM dbo.sgv_actors a
    JOIN dbo.sgv_actor_movie am ON a.actorId = am.actorId
    JOIN dbo.sgv_movies m ON am.movieId = m.movieId
    JOIN dbo.sgv_directors_movies dm ON m.movieId = dm.movieId
    JOIN dbo.sgv_directors d ON dm.directorId = d.directorId
    WHERE d.directorName = @directorName
    GROUP BY a.actorName ORDER BY collaborations DESC;
END
GO

IF OBJECT_ID('dbo.DISTANCE_BETWEEN_ACTORS', 'FN') IS NOT NULL DROP FUNCTION dbo.DISTANCE_BETWEEN_ACTORS;
GO
-- Função de Análise (Grau de Separação):
-- Calcula a distância mínima entre dois atores na rede de filmes usando CTEs Recursivos.
CREATE FUNCTION dbo.DISTANCE_BETWEEN_ACTORS (@actor1Id INT, @actor2Id INT) RETURNS INT AS
BEGIN
    IF @actor1Id = @actor2Id RETURN 0;
    DECLARE @Distance INT = -1;
    ;WITH Network AS (
        SELECT am.actorId AS CurrentActor, 0 AS Depth FROM dbo.sgv_actor_movie am WHERE am.actorId = @actor1Id
        UNION ALL
        SELECT am_next.actorId, n.Depth + 1
        FROM Network n
        JOIN dbo.sgv_actor_movie am_curr ON n.CurrentActor = am_curr.actorId
        JOIN dbo.sgv_actor_movie am_next ON am_curr.movieId = am_next.movieId
        WHERE n.Depth < 3 AND am_next.actorId <> n.CurrentActor
    )
    SELECT TOP 1 @Distance = Depth FROM Network WHERE CurrentActor = @actor2Id ORDER BY Depth ASC;
    RETURN @Distance;
END
GO

-- TRIGGERS

IF OBJECT_ID('dbo.TRG_SOFT_DELETE_DIRECTOR', 'TR') IS NOT NULL DROP TRIGGER dbo.TRG_SOFT_DELETE_DIRECTOR;
GO
-- Trigger INSTEAD OF (Requisito 3.1 - Soft Delete):
-- Ao tentar apagar um diretor (DELETE), o trigger intercepta a ação e atualiza 'isHidden' para 1.
-- Regista também a ação na tabela de Auditoria.
CREATE TRIGGER dbo.TRG_SOFT_DELETE_DIRECTOR ON dbo.sgv_directors INSTEAD OF DELETE AS
BEGIN
    UPDATE d SET d.isHidden = 1 FROM dbo.sgv_directors d JOIN deleted del ON d.directorId = del.directorId;
    INSERT INTO dbo.sgv_audit (tableName, operationType, details)
    SELECT 'sgv_directors', 'DELETE', 'Soft delete: ' + CAST(directorId AS VARCHAR) FROM deleted;
END
GO

IF OBJECT_ID('dbo.TRG_AUDIT_INSERT_ACTOR', 'TR') IS NOT NULL DROP TRIGGER dbo.TRG_AUDIT_INSERT_ACTOR;
GO
-- Trigger AFTER INSERT (Requisito 3.2 - Auditoria):
-- Regista na tabela 'sgv_audit' sempre que um novo ator é inserido (via App Java ou SQL).
CREATE TRIGGER dbo.TRG_AUDIT_INSERT_ACTOR ON dbo.sgv_actors AFTER INSERT AS
BEGIN
    INSERT INTO dbo.sgv_audit (tableName, operationType, details)
    SELECT 'sgv_actors', 'INSERT', 'New Actor: ' + actorName FROM inserted;
END
GO