-- UNIVERSIDADE LUSÓFONA - BASE DE DADOS 2024/25
-- TRABALHO FINAL - GRUPO [I]

-- ALUNOS:
-- - [a22408702] [Afonso Rodrigues]
-- - [a22404033] [Miguel Lopes]
-- - [a22408702] [Fabio Fahrat]


USE ULHT_DB25;
GO

SELECT * FROM dbo.sgv_audit 
ORDER BY auditId DESC;
GO

SELECT * FROM dbo.sgv_directors 
ORDER BY directorId DESC;
GO

SELECT * FROM dbo.sgv_actors 
ORDER BY actorId DESC;
GO

SELECT 
    d.directorName AS [Diretor],
    m.movieName AS [Filme],
    a.actorName AS [Ator]
FROM dbo.sgv_directors d
JOIN dbo.sgv_directors_movies dm ON d.directorId = dm.directorId
JOIN dbo.sgv_movies m ON dm.movieId = m.movieId
JOIN dbo.sgv_actor_movie am ON m.movieId = am.movieId
JOIN dbo.sgv_actors a ON am.actorId = a.actorId
ORDER BY d.directorName;