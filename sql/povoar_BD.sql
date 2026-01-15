-- UNIVERSIDADE LUSÓFONA - BASE DE DADOS 2024/25
-- TRABALHO FINAL - GRUPO [I]

-- ALUNOS:
-- - [a22408702] [Afonso Rodrigues]
-- - [a22404033] [Miguel Lopes]
-- - [a22408702] [Fabio Fahrat]


USE ULHT_DB25;
GO

SET IDENTITY_INSERT dbo.sgv_continents ON; 
IF NOT EXISTS (SELECT 1 FROM dbo.sgv_continents WHERE continentId = 1)
    INSERT INTO dbo.sgv_continents (continentId, continentName) VALUES (1, 'America do Norte'), (2, 'Europa');
SET IDENTITY_INSERT dbo.sgv_continents OFF;

SET IDENTITY_INSERT dbo.sgv_age_ratings ON;
IF NOT EXISTS (SELECT 1 FROM dbo.sgv_age_ratings WHERE ageRatingId = 1)
    INSERT INTO dbo.sgv_age_ratings (ageRatingId, label) VALUES (1, 'M/12'), (2, 'M/16');
SET IDENTITY_INSERT dbo.sgv_age_ratings OFF;

SET IDENTITY_INSERT dbo.sgv_platforms ON;
IF NOT EXISTS (SELECT 1 FROM dbo.sgv_platforms WHERE platformId = 1)
    INSERT INTO dbo.sgv_platforms (platformId, platformName) VALUES (1, 'Netflix'), (2, 'Cinema');
SET IDENTITY_INSERT dbo.sgv_platforms OFF;

IF NOT EXISTS (SELECT 1 FROM dbo.sgv_genres WHERE genreId = 1)
    INSERT INTO dbo.sgv_genres (genreId, genreName) VALUES (1, 'Ficção Científica'), (2, 'Drama');

IF NOT EXISTS (SELECT 1 FROM dbo.sgv_actors WHERE actorId = 2001)
BEGIN
    INSERT INTO dbo.sgv_actors (actorId, actorName, actorGender) 
    VALUES (2001, 'Leonardo DiCaprio', 'M'), (2002, 'Jessica Chastain', 'F');
END

IF NOT EXISTS (SELECT 1 FROM dbo.sgv_directors WHERE directorId = 3001)
BEGIN
    INSERT INTO dbo.sgv_directors (directorId, directorName, isHidden) 
    VALUES (3001, 'Christopher Nolan', 0);
END


SET IDENTITY_INSERT dbo.sgv_countries ON;
IF NOT EXISTS (SELECT 1 FROM dbo.sgv_countries WHERE countryId = 1)
    INSERT INTO dbo.sgv_countries (countryId, countryName, continentId) VALUES (1, 'EUA', 1), (2, 'Reino Unido', 2);
SET IDENTITY_INSERT dbo.sgv_countries OFF;


IF NOT EXISTS (SELECT 1 FROM dbo.sgv_movies WHERE movieId = 1001)
BEGIN
    INSERT INTO dbo.sgv_movies (movieId, movieName, movieDuration, movieBudget, movieReleaseDate, countryId, continentId, ageRatingId) 
    VALUES 
    (1001, 'Inception', 148, 160000000, '2010-07-16', 1, 1, 1),
    (1002, 'Interstellar', 169, 165000000, '2014-11-07', 1, 1, 1);
END

IF NOT EXISTS (SELECT 1 FROM dbo.sgv_movie_votes WHERE movieId = 1001)
    INSERT INTO dbo.sgv_movie_votes (movieId, movieRating, movieRatingCount) VALUES (1001, 8.8, 2000000), (1002, 8.6, 1500000);

IF NOT EXISTS (SELECT 1 FROM dbo.sgv_actor_movie WHERE actorId = 2001 AND movieId = 1001)
    INSERT INTO dbo.sgv_actor_movie (actorId, movieId) VALUES (2001, 1001); 

IF NOT EXISTS (SELECT 1 FROM dbo.sgv_actor_movie WHERE actorId = 2002 AND movieId = 1002)
    INSERT INTO dbo.sgv_actor_movie (actorId, movieId) VALUES (2002, 1002); 

IF NOT EXISTS (SELECT 1 FROM dbo.sgv_directors_movies WHERE directorId = 3001 AND movieId = 1001)
    INSERT INTO dbo.sgv_directors_movies (directorId, movieId) VALUES (3001, 1001), (3001, 1002);

IF NOT EXISTS (SELECT 1 FROM dbo.sgv_genres_movies WHERE genreId = 1 AND movieId = 1001)
    INSERT INTO dbo.sgv_genres_movies (genreId, movieId) VALUES (1, 1001); 

IF NOT EXISTS (SELECT 1 FROM dbo.sgv_movie_platforms WHERE platformId = 1 AND movieId = 1001)
    INSERT INTO dbo.sgv_movie_platforms (platformId, movieId) VALUES (1, 1001);

INSERT INTO dbo.sgv_interactions (movieId, interactionType) VALUES (1001, 'VIEW'), (1002, 'LIKE');

GO