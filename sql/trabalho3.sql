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
    

--FASE 1: MODELAÇÃO E CRIAÇÃO DE ESTRUTURAS (DDL)

-- LIMPEZA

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

-- Limpeza de Objetos da Fase 3 
IF OBJECT_ID('dbo.VIEW_TOP_5_DIRECTORS', 'V') IS NOT NULL DROP VIEW dbo.VIEW_TOP_5_DIRECTORS;
IF OBJECT_ID('dbo.VIEW_TOP_10_ACTORS', 'V') IS NOT NULL DROP VIEW dbo.VIEW_TOP_10_ACTORS;
IF OBJECT_ID('dbo.VIEW_COUNTRIES_LESS_5_MOVIES', 'V') IS NOT NULL DROP VIEW dbo.VIEW_COUNTRIES_LESS_5_MOVIES;
IF OBJECT_ID('dbo.VIEW_CONTINENTS_MORE_10_MOVIES', 'V') IS NOT NULL DROP VIEW dbo.VIEW_CONTINENTS_MORE_10_MOVIES;
GO

-- CRIAÇÃO DE TABELAS (DDL)

-- Tabelas de Domínio 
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
    actorGender CHAR(1) CHECK (actorGender IN ('M','F')) 
);

CREATE TABLE dbo.sgv_directors (
    directorId INT PRIMARY KEY,
    directorName VARCHAR(255) NOT NULL,
    isHidden BIT NOT NULL DEFAULT 0 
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

-- Tabelas Dependentes e de Associação 
CREATE TABLE dbo.sgv_movie_votes (
    movieId INT PRIMARY KEY REFERENCES dbo.sgv_movies(movieId),
    movieRating DECIMAL(3,1) CHECK (movieRating BETWEEN 0 AND 10),
    movieRatingCount INT
);

CREATE TABLE dbo.sgv_actor_movie (
    actorId INT REFERENCES dbo.sgv_actors(actorId),
    movieId INT REFERENCES dbo.sgv_movies(movieId),
    PRIMARY KEY (actorId, movieId)
);

CREATE TABLE dbo.sgv_directors_movies (
    directorId INT REFERENCES dbo.sgv_directors(directorId),
    movieId INT REFERENCES dbo.sgv_movies(movieId),
    PRIMARY KEY (directorId, movieId)
);

CREATE TABLE dbo.sgv_genres_movies (
    genreId INT REFERENCES dbo.sgv_genres(genreId),
    movieId INT REFERENCES dbo.sgv_movies(movieId),
    PRIMARY KEY (genreId, movieId) 
);

CREATE TABLE dbo.sgv_movie_platforms (
    platformId INT REFERENCES dbo.sgv_platforms(platformId),
    movieId INT REFERENCES dbo.sgv_movies(movieId),
    PRIMARY KEY (platformId, movieId) 
);

CREATE TABLE dbo.sgv_interactions (
    interactionId INT IDENTITY(1,1) PRIMARY KEY,
    movieId INT REFERENCES dbo.sgv_movies(movieId),
    interactionType VARCHAR(50),
    interactionTimestamp DATETIME DEFAULT GETDATE()
);
GO



--FASE 2: INSERÇÃO DE DADOS (DML) 


-- 1. TABELAS DE DOMÍNIO ( 3.3 a 3.6)


-- Continentes
INSERT INTO dbo.sgv_continents (continentName) VALUES 
('Europe'), ('North America'), ('South America'), ('Asia'), ('Oceania'), ('Africa');

-- Classificações Etárias 
INSERT INTO dbo.sgv_age_ratings (label) VALUES 
('-10'), ('10-12'), ('13-15'), ('16-18'), ('18+');

-- Plataformas
INSERT INTO dbo.sgv_platforms (platformName) VALUES 
('Netflix'), ('HBO'), ('Disney+'), ('Amazon Prime'), ('Hulu'), ('Apple TV+');

-- Países 
INSERT INTO dbo.sgv_countries (countryName, continentId) VALUES 
('Portugal', 1), ('Spain', 1), ('France', 1), ('Germany', 1), ('UK', 1), 
('USA', 2), ('Canada', 2),        
('Brazil', 3),                    
('Japan', 4), ('India', 4), ('South Korea', 4), 
('Australia', 5);                 

-- Géneros
INSERT INTO dbo.sgv_genres (genreId, genreName) VALUES 
(1, 'Science Fiction'), (2, 'Drama'), (3, 'Action'), (4, 'Comedy'), (5, 'Animation'), (6, 'Thriller');


-- 2. ATORES E DIRETORES 

-- Atores
INSERT INTO dbo.sgv_actors (actorId, actorName, actorGender) VALUES 
(2001, 'Leonardo DiCaprio', 'M'), 
(2002, 'Matthew McConaughey', 'M'), 
(2003, 'Anne Hathaway', 'F'),
(2004, 'Song Kang-ho', 'M'),      -- Para Query 4.3 (Ator M em filme Asiático)
(2005, 'Scarlett Johansson', 'F'),
(2006, 'Malcolm McDowell', 'M'),  -- Ator de Clockwork Orange
(2007, 'Daniel Craig', 'M'),
(9000, 'Cillian Murphy', 'M'); 

-- Diretores
INSERT INTO dbo.sgv_directors (directorId, directorName, isHidden) VALUES 
(3001, 'Christopher Nolan', 0),
(3002, 'Steven Spielberg', 0),
(3003, 'Bong Joon-ho', 0),        -- Diretor Asiático
(3004, 'Ridley Scott', 0),        -- Diretor Europeu
(4001, 'Stanley Kubrick', 0),     -- UK (Query 4.8)
(4002, 'Fernando Meirelles', 0),  -- Brasil (Query 4.6)
(4003, 'Gaspar Noé', 0),          -- França (Query 4.8)
(4004, 'John Lasseter', 0),       -- USA
(4005, 'Hayao Miyazaki', 0);      -- Japão


-- 3. FILMES 


INSERT INTO dbo.sgv_movies (movieId, movieName, movieDuration, movieBudget, movieReleaseDate, countryId, ageRatingId) VALUES 
(1001, 'Inception', 148, 160000000, '2010-07-16', 6, 3), 
(1002, 'Interstellar', 169, 165000000, '2014-11-07', 6, 3),
(7000, 'Oppenheimer', 180, 100000000, '2023-07-21', 6, 4),

-- Para 4.3 
(1003, 'Parasite', 132, 11400000, '2019-05-30', 11, 4), 

-- Para 4.5 
(1004, 'Napoleon', 158, 200000000, '2023-12-22', 5, 4),

-- Para 4.7 
(1005, 'The Lion King', 88, 45000000, '1994-06-15', 6, 1),
(8005, 'Toy Story', 81, 30000000, '1995-11-22', 6, 1),     
(8006, 'My Neighbor Totoro', 86, 3700000, '1988-04-16', 9, 1),

-- Para 4.6 e 4.8
(8001, 'A Clockwork Orange', 136, 2200000, '1971-12-19', 5, 5), 
(8002, 'Irreversible', 97, 0, '2002-05-22', 3, 5),              
(8003, 'City of God', 130, 3300000, '2002-08-30', 8, 5),        
(8004, 'Tropa de Elite', 115, 4000000, '2007-10-05', 8, 5),     

-- Filme genérico extra
(1006, 'Amelie', 122, 10000000, '2001-04-25', 3, 2);


-- 4. TABELAS DE ASSOCIAÇÃO

-- Atores em Filmes
INSERT INTO dbo.sgv_actor_movie (actorId, movieId) VALUES 
(2001, 1001), (9000, 1001), 
(2002, 1002), (2003, 1002), 
(9000, 7000), (2002, 7000),
(2004, 1003), 
(2007, 1004), 
(2006, 8001), 
(2005, 8002), 
(2001, 8003), 
(2004, 8006); 

-- Diretores em Filmes
INSERT INTO dbo.sgv_directors_movies (directorId, movieId) VALUES 
(3001, 1001), (3001, 1002), (3001, 7000),
(3003, 1003), 
(3004, 1004), 
(3002, 1005), 
(4001, 8001), 
(4003, 8002), 
(4002, 8003), (4002, 8004),
(4004, 8005), 
(4005, 8006); 

-- Géneros dos Filmes 
INSERT INTO dbo.sgv_genres_movies (genreId, movieId) VALUES 
(1, 1001), (3, 1001), 
(1, 1002), (2, 1002), 
(2, 7000), (6, 7000), 
(2, 1003), (6, 1003), 
(3, 1004), (2, 1004), 
(5, 1005), (4, 1005), 
(2, 8001), (6, 8001), 
(2, 8002), (6, 8002), 
(3, 8003), (2, 8003), 
(3, 8004),            
(5, 8005),            
(5, 8006),            
(4, 1006);           

-- Plataformas 
INSERT INTO dbo.sgv_movie_platforms (platformId, movieId) VALUES 
(1, 1001), (2, 1001), 
(2, 1002), (5, 7000),
(4, 1003), (6, 1004), 
(3, 1005), (3, 8005), 
(2, 8001), (2, 8002), 
(1, 8003), (1, 8004), 
(4, 8006);            

-- Votos 
INSERT INTO dbo.sgv_movie_votes (movieId, movieRating, movieRatingCount) VALUES 
(1001, 8.8, 2000000), 
(1002, 8.6, 1500000),
(7000, 8.4, 600000),
(1003, 8.5, 900000),
(1004, 6.4, 100000),
(1005, 8.5, 1000000),
(1006, 8.3, 800000),
(8001, 8.3, 800000),
(8002, 7.4, 150000),
(8003, 8.6, 750000),
(8004, 8.0, 100000),
(8005, 8.3, 1000000),
(8006, 8.1, 350000);
GO

-- 4.1 
SELECT m.movieName, g.genreName
FROM dbo.sgv_movies m
JOIN dbo.sgv_genres_movies gm ON m.movieId = gm.movieId
JOIN dbo.sgv_genres g ON gm.genreId = g.genreId
WHERE g.genreName = 'Science Fiction';

-- 4.2 
SELECT DISTINCT d.directorName, c.countryName
FROM dbo.sgv_directors d
JOIN dbo.sgv_directors_movies dm ON d.directorId = dm.directorId
JOIN dbo.sgv_movies m ON dm.movieId = m.movieId
JOIN dbo.sgv_countries c ON m.countryId = c.countryId
WHERE c.countryName = 'USA';

-- 4.3 
SELECT DISTINCT a.actorName, c.countryName
FROM dbo.sgv_actors a
JOIN dbo.sgv_actor_movie am ON a.actorId = am.actorId
JOIN dbo.sgv_movies m ON am.movieId = m.movieId
JOIN dbo.sgv_countries c ON m.countryId = c.countryId
JOIN dbo.sgv_continents co ON c.continentId = co.continentId
WHERE a.actorGender = 'M' AND co.continentName = 'Asia';

-- 4.4 
SELECT movieName, movieReleaseDate
FROM dbo.sgv_movies
WHERE MONTH(movieReleaseDate) IN (5, 6, 7);

-- 4.5 
SELECT m.movieName, c.countryName, m.movieReleaseDate
FROM dbo.sgv_movies m
JOIN dbo.sgv_genres_movies gm ON m.movieId = gm.movieId
JOIN dbo.sgv_genres g ON gm.genreId = g.genreId
JOIN dbo.sgv_countries c ON m.countryId = c.countryId
JOIN dbo.sgv_continents co ON c.continentId = co.continentId
WHERE g.genreName = 'Action' 
  AND co.continentName = 'Europe' 
  AND MONTH(m.movieReleaseDate) = 12;

-- 4.6 
SELECT m.movieName, ar.label
FROM dbo.sgv_movies m
JOIN dbo.sgv_age_ratings ar ON m.ageRatingId = ar.ageRatingId
WHERE ar.label = '18+';

-- 4.7 
SELECT co.continentName, COUNT(m.movieId) AS TotalVideos
FROM dbo.sgv_movies m
JOIN dbo.sgv_age_ratings ar ON m.ageRatingId = ar.ageRatingId
JOIN dbo.sgv_countries c ON m.countryId = c.countryId
JOIN dbo.sgv_continents co ON c.continentId = co.continentId
WHERE ar.label = '-10'
GROUP BY co.continentName;

-- 4.8 
SELECT c.countryName, COUNT(m.movieId) AS TotalVideos
FROM dbo.sgv_movies m
JOIN dbo.sgv_age_ratings ar ON m.ageRatingId = ar.ageRatingId
JOIN dbo.sgv_countries c ON m.countryId = c.countryId
JOIN dbo.sgv_continents co ON c.continentId = co.continentId
WHERE ar.label = '18+' AND co.continentName = 'Europe'
GROUP BY c.countryName;

-- 4.9 
SELECT TOP 10 d.directorName, AVG(v.movieRating) AS AverageRating
FROM dbo.sgv_directors d
JOIN dbo.sgv_directors_movies dm ON d.directorId = dm.directorId
JOIN dbo.sgv_movies m ON dm.movieId = m.movieId
JOIN dbo.sgv_movie_votes v ON m.movieId = v.movieId
GROUP BY d.directorName
ORDER BY AverageRating DESC;

  
  
-- FASE 3: PROGRAMAÇÃO EM BASE DE DADOS (COMPLETA)

-- 0. TABELA DE AUDITORIA 
IF OBJECT_ID('dbo.sgv_audit', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.sgv_audit (
        auditId INT IDENTITY(1,1) PRIMARY KEY,
        tableName VARCHAR(100) NOT NULL,
        operationType VARCHAR(10) NOT NULL,
        operationTimestamp DATETIME DEFAULT GETDATE(),
        userName NVARCHAR(128) DEFAULT SUSER_SNAME(),
        details NVARCHAR(MAX)
    );
END
GO

   -- 1. VISTAS  - 1.1 a 1.4


-- 1.1 Top 5 Diretores
IF OBJECT_ID('dbo.VIEW_TOP_5_DIRECTORS', 'V') IS NOT NULL DROP VIEW dbo.VIEW_TOP_5_DIRECTORS;
GO
CREATE VIEW dbo.VIEW_TOP_5_DIRECTORS AS
SELECT TOP 5 d.directorName, COUNT(dm.movieId) AS totalMovies
FROM dbo.sgv_directors d
JOIN dbo.sgv_directors_movies dm ON d.directorId = dm.directorId
WHERE d.isHidden = 0
GROUP BY d.directorName
ORDER BY totalMovies DESC;
GO

-- 1.2 Top 10 Atores
IF OBJECT_ID('dbo.VIEW_TOP_10_ACTORS', 'V') IS NOT NULL DROP VIEW dbo.VIEW_TOP_10_ACTORS;
GO
CREATE VIEW dbo.VIEW_TOP_10_ACTORS AS
SELECT TOP 10 a.actorName, COUNT(am.movieId) AS totalMovies
FROM dbo.sgv_actors a JOIN dbo.sgv_actor_movie am ON a.actorId = am.actorId
GROUP BY a.actorName ORDER BY totalMovies DESC;
GO

-- 1.3 Países com menos de 5 filmes 
IF OBJECT_ID('dbo.VIEW_COUNTRIES_LESS_5_MOVIES', 'V') IS NOT NULL DROP VIEW dbo.VIEW_COUNTRIES_LESS_5_MOVIES;
GO
CREATE VIEW dbo.VIEW_COUNTRIES_LESS_5_MOVIES AS
SELECT c.countryName, COUNT(m.movieId) AS totalMovies
FROM dbo.sgv_countries c LEFT JOIN dbo.sgv_movies m ON c.countryId = m.countryId
GROUP BY c.countryName HAVING COUNT(m.movieId) < 5;
GO

-- 1.4 Continentes com mais de 10 filmes 
IF OBJECT_ID('dbo.VIEW_CONTINENTS_MORE_10_MOVIES', 'V') IS NOT NULL DROP VIEW dbo.VIEW_CONTINENTS_MORE_10_MOVIES;
GO
CREATE VIEW dbo.VIEW_CONTINENTS_MORE_10_MOVIES AS
SELECT co.continentName, COUNT(m.movieId) AS totalMovies
FROM dbo.sgv_continents co 
JOIN dbo.sgv_countries c ON co.continentId = c.continentId
JOIN dbo.sgv_movies m ON c.countryId = m.countryId
GROUP BY co.continentName HAVING COUNT(m.movieId) > 10;
GO


   --2. FUNÇÕES E PROCEDURES - REQUISITOS 2.1 a 2.14

-- 2.1 COUNT_MOVIES_MONTH_YEAR 
IF OBJECT_ID('dbo.COUNT_MOVIES_MONTH_YEAR', 'FN') IS NOT NULL DROP FUNCTION dbo.COUNT_MOVIES_MONTH_YEAR;
GO
CREATE FUNCTION dbo.COUNT_MOVIES_MONTH_YEAR (@month INT, @year INT) RETURNS INT AS
BEGIN
    RETURN (SELECT COUNT(*) FROM dbo.sgv_movies WHERE MONTH(movieReleaseDate) = @month AND YEAR(movieReleaseDate) = @year);
END
GO

-- 2.2 COUNT_MOVIES_DIRECTOR
IF OBJECT_ID('dbo.COUNT_MOVIES_DIRECTOR', 'FN') IS NOT NULL DROP FUNCTION dbo.COUNT_MOVIES_DIRECTOR;
GO
CREATE FUNCTION dbo.COUNT_MOVIES_DIRECTOR (@directorName VARCHAR(255)) RETURNS INT AS
BEGIN
    RETURN (SELECT COUNT(dm.movieId) FROM dbo.sgv_directors d JOIN dbo.sgv_directors_movies dm ON d.directorId = dm.directorId WHERE d.directorName = @directorName AND d.isHidden = 0);
END
GO

-- 2.3 COUNT_ACTORS_IN_2_YEARS
IF OBJECT_ID('dbo.COUNT_ACTORS_IN_2_YEARS', 'FN') IS NOT NULL DROP FUNCTION dbo.COUNT_ACTORS_IN_2_YEARS;
GO
CREATE FUNCTION dbo.COUNT_ACTORS_IN_2_YEARS (@year1 INT, @year2 INT) RETURNS INT AS
BEGIN
    DECLARE @Count INT;
    SELECT @Count = COUNT(DISTINCT a.actorId)
    FROM dbo.sgv_actors a
    WHERE a.actorId IN (
        SELECT am.actorId FROM dbo.sgv_actor_movie am JOIN dbo.sgv_movies m ON am.movieId = m.movieId WHERE YEAR(m.movieReleaseDate) = @year1
    )
    AND a.actorId IN (
        SELECT am.actorId FROM dbo.sgv_actor_movie am JOIN dbo.sgv_movies m ON am.movieId = m.movieId WHERE YEAR(m.movieReleaseDate) = @year2
    );
    RETURN @Count;
END
GO

-- 2.4 COUNT_MOVIES_BETWEEN_YEARS_WITH_N_ACTORS 
IF OBJECT_ID('dbo.COUNT_MOVIES_BETWEEN_YEARS_WITH_N_ACTORS', 'FN') IS NOT NULL DROP FUNCTION dbo.COUNT_MOVIES_BETWEEN_YEARS_WITH_N_ACTORS;
GO
CREATE FUNCTION dbo.COUNT_MOVIES_BETWEEN_YEARS_WITH_N_ACTORS (@yearStart INT, @yearEnd INT, @min INT, @max INT) RETURNS INT AS
BEGIN
    DECLARE @Result INT;
    SELECT @Result = COUNT(*)
    FROM (
        SELECT m.movieId
        FROM dbo.sgv_movies m
        JOIN dbo.sgv_actor_movie am ON m.movieId = am.movieId
        WHERE YEAR(m.movieReleaseDate) BETWEEN @yearStart AND @yearEnd
        GROUP BY m.movieId
        HAVING COUNT(am.actorId) BETWEEN @min AND @max
    ) AS FilteredMovies;
    RETURN @Result;
END
GO

-- 2.5 GET_MOVIES_ACTOR_YEAR 
IF OBJECT_ID('dbo.GET_MOVIES_ACTOR_YEAR', 'P') IS NOT NULL DROP PROCEDURE dbo.GET_MOVIES_ACTOR_YEAR;
GO
CREATE PROCEDURE dbo.GET_MOVIES_ACTOR_YEAR @year INT, @actorName VARCHAR(255) AS
BEGIN
    SELECT m.movieName, m.movieReleaseDate
    FROM dbo.sgv_movies m
    JOIN dbo.sgv_actor_movie am ON m.movieId = am.movieId
    JOIN dbo.sgv_actors a ON am.actorId = a.actorId
    WHERE YEAR(m.movieReleaseDate) = @year AND a.actorName = @actorName;
END
GO

-- 2.6 GET_MOVIES_WITH_ACTOR_CONTAINING 
IF OBJECT_ID('dbo.GET_MOVIES_WITH_ACTOR_CONTAINING', 'P') IS NOT NULL DROP PROCEDURE dbo.GET_MOVIES_WITH_ACTOR_CONTAINING;
GO
CREATE PROCEDURE dbo.GET_MOVIES_WITH_ACTOR_CONTAINING @nameFragment VARCHAR(255) AS
BEGIN
    SELECT DISTINCT m.movieName, a.actorName
    FROM dbo.sgv_movies m
    JOIN dbo.sgv_actor_movie am ON m.movieId = am.movieId
    JOIN dbo.sgv_actors a ON am.actorId = a.actorId
    WHERE a.actorName LIKE '%' + @nameFragment + '%';
END
GO

-- 2.7 GET_TOP_4_YEARS_WITH_MOVIES_CONTAINING 
IF OBJECT_ID('dbo.GET_TOP_4_YEARS_WITH_MOVIES_CONTAINING', 'P') IS NOT NULL DROP PROCEDURE dbo.GET_TOP_4_YEARS_WITH_MOVIES_CONTAINING;
GO
CREATE PROCEDURE dbo.GET_TOP_4_YEARS_WITH_MOVIES_CONTAINING @searchString VARCHAR(255) AS
BEGIN
    SELECT TOP 4 YEAR(movieReleaseDate) AS ReleaseYear, COUNT(*) AS MovieCount
    FROM dbo.sgv_movies
    WHERE movieName LIKE '%' + @searchString + '%'
    GROUP BY YEAR(movieReleaseDate)
    ORDER BY MovieCount DESC;
END
GO

-- 2.8 GET_ACTORS_BY_DIRECTOR
IF OBJECT_ID('dbo.GET_ACTORS_BY_DIRECTOR', 'P') IS NOT NULL DROP PROCEDURE dbo.GET_ACTORS_BY_DIRECTOR;
GO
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

-- 2.9 TOP_MONTH_MOVIE_COUNT 
IF OBJECT_ID('dbo.TOP_MONTH_MOVIE_COUNT', 'P') IS NOT NULL DROP PROCEDURE dbo.TOP_MONTH_MOVIE_COUNT;
GO
CREATE PROCEDURE dbo.TOP_MONTH_MOVIE_COUNT @year INT AS
BEGIN
    SELECT TOP 1 MONTH(movieReleaseDate) AS MonthNum, COUNT(*) AS TotalMovies
    FROM dbo.sgv_movies
    WHERE YEAR(movieReleaseDate) = @year
    GROUP BY MONTH(movieReleaseDate)
    ORDER BY TotalMovies DESC;
END
GO

-- 2.10 TOP_VOTED_ACTORS 
IF OBJECT_ID('dbo.TOP_VOTED_ACTORS', 'P') IS NOT NULL DROP PROCEDURE dbo.TOP_VOTED_ACTORS;
GO
CREATE PROCEDURE dbo.TOP_VOTED_ACTORS @num INT, @year INT AS
BEGIN
    SELECT TOP (@num) a.actorName, AVG(v.movieRating) AS AvgRating
    FROM dbo.sgv_actors a
    JOIN dbo.sgv_actor_movie am ON a.actorId = am.actorId
    JOIN dbo.sgv_movies m ON am.movieId = m.movieId
    JOIN dbo.sgv_movie_votes v ON m.movieId = v.movieId
    WHERE YEAR(m.movieReleaseDate) = @year
    GROUP BY a.actorName
    ORDER BY AvgRating DESC;
END
GO

-- 2.11 TOP_MOVIES_WITH_MORE_GENDER 
IF OBJECT_ID('dbo.TOP_MOVIES_WITH_MORE_GENDER', 'P') IS NOT NULL DROP PROCEDURE dbo.TOP_MOVIES_WITH_MORE_GENDER;
GO
CREATE PROCEDURE dbo.TOP_MOVIES_WITH_MORE_GENDER @num INT, @year INT, @gender CHAR(1) AS
BEGIN
    SELECT TOP (@num) m.movieName, COUNT(a.actorId) AS GenderCount
    FROM dbo.sgv_movies m
    JOIN dbo.sgv_actor_movie am ON m.movieId = am.movieId
    JOIN dbo.sgv_actors a ON am.actorId = a.actorId
    WHERE YEAR(m.movieReleaseDate) = @year AND a.actorGender = @gender
    GROUP BY m.movieName
    ORDER BY GenderCount DESC;
END
GO

-- 2.12 TOP_MOVIES_WITH_GENDER_BIAS 
IF OBJECT_ID('dbo.TOP_MOVIES_WITH_GENDER_BIAS', 'P') IS NOT NULL DROP PROCEDURE dbo.TOP_MOVIES_WITH_GENDER_BIAS;
GO
CREATE PROCEDURE dbo.TOP_MOVIES_WITH_GENDER_BIAS @num INT, @year INT AS
BEGIN
    SELECT TOP (@num) 
        m.movieName,
        ABS(SUM(CASE WHEN a.actorGender = 'M' THEN 1 ELSE 0 END) - 
            SUM(CASE WHEN a.actorGender = 'F' THEN 1 ELSE 0 END)) AS GenderGap
    FROM dbo.sgv_movies m
    JOIN dbo.sgv_actor_movie am ON m.movieId = am.movieId
    JOIN dbo.sgv_actors a ON am.actorId = a.actorId
    WHERE YEAR(m.movieReleaseDate) = @year
    GROUP BY m.movieName
    ORDER BY GenderGap DESC;
END
GO

-- 2.13 TOP_6_DIRECTORS_WITHIN_FAMILY 

IF OBJECT_ID('dbo.TOP_6_DIRECTORS_WITHIN_FAMILY', 'P') IS NOT NULL DROP PROCEDURE dbo.TOP_6_DIRECTORS_WITHIN_FAMILY;
GO
CREATE PROCEDURE dbo.TOP_6_DIRECTORS_WITHIN_FAMILY @yearStart INT, @yearEnd INT AS
BEGIN
    SELECT TOP 6 d.directorName, COUNT(m.movieId) AS FamilyMoviesCount
    FROM dbo.sgv_directors d
    JOIN dbo.sgv_directors_movies dm ON d.directorId = dm.directorId
    JOIN dbo.sgv_movies m ON dm.movieId = m.movieId
    JOIN dbo.sgv_genres_movies gm ON m.movieId = gm.movieId
    JOIN dbo.sgv_genres g ON gm.genreId = g.genreId
    WHERE g.genreName = 'Family' 
      AND YEAR(m.movieReleaseDate) BETWEEN @yearStart AND @yearEnd
    GROUP BY d.directorName
    ORDER BY FamilyMoviesCount DESC;
END
GO

-- 2.14 DISTANCE_BETWEEN_ACTORS
IF OBJECT_ID('dbo.DISTANCE_BETWEEN_ACTORS', 'FN') IS NOT NULL DROP FUNCTION dbo.DISTANCE_BETWEEN_ACTORS;
GO
CREATE FUNCTION dbo.DISTANCE_BETWEEN_ACTORS (@actor1Id INT, @actor2Id INT) RETURNS INT AS
BEGIN
    IF @actor1Id = @actor2Id RETURN 0;
    
    DECLARE @Distance INT = -1;
    
    ;WITH Network AS (
        SELECT am.actorId AS CurrentActor, 0 AS Depth 
        FROM dbo.sgv_actor_movie am 
        WHERE am.actorId = @actor1Id
        
        UNION ALL
        
        SELECT am_next.actorId, n.Depth + 1
        FROM Network n
        JOIN dbo.sgv_actor_movie am_curr ON n.CurrentActor = am_curr.actorId
        JOIN dbo.sgv_actor_movie am_next ON am_curr.movieId = am_next.movieId
        WHERE n.Depth < 3 
          AND am_next.actorId <> n.CurrentActor
    )
    SELECT TOP 1 @Distance = Depth 
    FROM Network 
    WHERE CurrentActor = @actor2Id 
    ORDER BY Depth ASC;
    
    RETURN @Distance;
END
GO


-- triggers

-- 3.1 Soft Delete Diretor
IF OBJECT_ID('dbo.TRG_SOFT_DELETE_DIRECTOR', 'TR') IS NOT NULL DROP TRIGGER dbo.TRG_SOFT_DELETE_DIRECTOR;
GO
CREATE TRIGGER dbo.TRG_SOFT_DELETE_DIRECTOR ON dbo.sgv_directors INSTEAD OF DELETE AS
BEGIN
    SET NOCOUNT ON;
    UPDATE d 
    SET d.isHidden = 1 
    FROM dbo.sgv_directors d 
    JOIN deleted del ON d.directorId = del.directorId;
    
    INSERT INTO dbo.sgv_audit (tableName, operationType, details)
    SELECT 'sgv_directors', 'DELETE', 'Soft delete: ' + CAST(directorId AS VARCHAR) + ' - ' + directorName 
    FROM deleted;
END
GO

-- 3.2 Auditoria Inserção Ator
IF OBJECT_ID('dbo.TRG_AUDIT_INSERT_ACTOR', 'TR') IS NOT NULL DROP TRIGGER dbo.TRG_AUDIT_INSERT_ACTOR;
GO
CREATE TRIGGER dbo.TRG_AUDIT_INSERT_ACTOR ON dbo.sgv_actors AFTER INSERT AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.sgv_audit (tableName, operationType, details)
    SELECT 'sgv_actors', 'INSERT', 'New Actor: ' + actorName + ' (ID: ' + CAST(actorId AS VARCHAR) + ')' 
    FROM inserted;
END
GO