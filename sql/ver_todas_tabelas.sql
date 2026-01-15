-- UNIVERSIDADE LUSÓFONA - BASE DE DADOS 2024/25
-- TRABALHO FINAL - GRUPO [I]

-- ALUNOS:
-- - [a22408702] [Afonso Rodrigues]
-- - [a22404033] [Miguel Lopes]
-- - [a22408702] [Fabio Fahrat]


USE ULHT_DB25;
GO

SELECT * FROM dbo.sgv_continents;
SELECT * FROM dbo.sgv_countries;
SELECT * FROM dbo.sgv_age_ratings;
SELECT * FROM dbo.sgv_platforms;
SELECT * FROM dbo.sgv_genres;

SELECT * FROM dbo.sgv_actors;
SELECT * FROM dbo.sgv_directors;

SELECT movieId, movieName, movieDuration, movieReleaseDate, movieBudget FROM dbo.sgv_movies;

SELECT m.movieName, v.movieRating, v.movieRatingCount 
FROM dbo.sgv_movie_votes v
JOIN dbo.sgv_movies m ON v.movieId = m.movieId;

SELECT 'Atuou' AS Tipo, a.actorName, m.movieName 
FROM dbo.sgv_actor_movie am
JOIN dbo.sgv_actors a ON am.actorId = a.actorId
JOIN dbo.sgv_movies m ON am.movieId = m.movieId;

SELECT 'Realizou' AS Tipo, d.directorName, m.movieName 
FROM dbo.sgv_directors_movies dm
JOIN dbo.sgv_directors d ON dm.directorId = d.directorId
JOIN dbo.sgv_movies m ON dm.movieId = m.movieId;

SELECT m.movieName, g.genreName
FROM dbo.sgv_genres_movies gm
JOIN dbo.sgv_genres g ON gm.genreId = g.genreId
JOIN dbo.sgv_movies m ON gm.movieId = m.movieId;


SELECT * FROM dbo.sgv_interactions;
SELECT * FROM dbo.sgv_movie_platforms;
GO