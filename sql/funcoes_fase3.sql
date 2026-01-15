-- Teste das Vistas, Funções, Procedimentos e Triggers criados na Fase 3
USE ULHT_DB25;
GO

-- === 1. TESTE DAS VISTAS

-- 1.1 Top 5 Diretores
SELECT * FROM dbo.VIEW_TOP_5_DIRECTORS;

-- 1.2 Top 10 Atores
SELECT * FROM dbo.VIEW_TOP_10_ACTORS;

-- 1.3 Países com menos de 5 filmes
SELECT * FROM dbo.VIEW_COUNTRIES_LESS_5_MOVIES;

-- 1.4 Continentes com mais de 10 filmes
SELECT * FROM dbo.VIEW_CONTINENTS_MORE_10_MOVIES;
GO


-- === 2. TESTE DAS FUNÇÕES

-- 2.1 Filmes lançados num mês/ano (Ex: Julho 2010)
SELECT dbo.COUNT_MOVIES_MONTH_YEAR(7, 2010) AS QtdFilmes;

-- 2.2 Filmes de um diretor específico
SELECT dbo.COUNT_MOVIES_DIRECTOR('Christopher Nolan') AS QtdNolan;

-- 2.3 Atores que trabalharam em ambos os anos (Ex: 2010 e 2014)
SELECT dbo.COUNT_ACTORS_IN_2_YEARS(2010, 2014) AS AtoresEmAmbos;

-- 2.4 Filmes num intervalo de anos com X a Y atores
SELECT dbo.COUNT_MOVIES_BETWEEN_YEARS_WITH_N_ACTORS(2000, 2023, 2, 10) AS QtdFiltrada;

-- 2.14 Grau de separação entre dois atores (Ex: IDs 2001 e 9000)
SELECT dbo.DISTANCE_BETWEEN_ACTORS(2001, 9000) AS Distancia;
GO


-- === 3. TESTE DOS PROCEDIMENTOS 

-- 2.5 Filmes de um ator num ano
EXEC dbo.GET_MOVIES_ACTOR_YEAR @year = 2010, @actorName = 'Leonardo DiCaprio';

-- 2.6 Pesquisa de filmes por nome parcial de ator
EXEC dbo.GET_MOVIES_WITH_ACTOR_CONTAINING @nameFragment = 'Cillian';

-- 2.7 Anos com mais filmes contendo texto no título
EXEC dbo.GET_TOP_4_YEARS_WITH_MOVIES_CONTAINING @searchString = 'The';

-- 2.8 Atores que trabalharam com um diretor
EXEC dbo.GET_ACTORS_BY_DIRECTOR @num = 5, @directorName = 'Christopher Nolan';

-- 2.9 Mês com mais filmes num ano
EXEC dbo.TOP_MONTH_MOVIE_COUNT @year = 2023;

-- 2.10 Atores mais votados num ano
EXEC dbo.TOP_VOTED_ACTORS @num = 3, @year = 2010;

-- 2.11 Filmes com mais atores de um género (M/F)
EXEC dbo.TOP_MOVIES_WITH_MORE_GENDER @num = 3, @year = 2010, @gender = 'M';

-- 2.12 Filmes com maior disparidade de género
EXEC dbo.TOP_MOVIES_WITH_GENDER_BIAS @num = 3, @year = 2023;

-- 2.13 Diretores no género 'Family' (pode vir vazio se não houver dados 'Family')
EXEC dbo.TOP_6_DIRECTORS_WITHIN_FAMILY @yearStart = 1990, @yearEnd = 2025;
GO


-- === 4. TESTE DOS TRIGGERS

-- 4.1 Teste Auditoria (INSERT)
INSERT INTO dbo.sgv_actors (actorId, actorName, actorGender) VALUES (9999, 'Ator Teste Trigger', 'M');

-- Validar: Deve aparecer 'INSERT' na tabela de audit
SELECT TOP 1 * FROM dbo.sgv_audit ORDER BY auditId DESC;

-- 4.2 Teste Soft Delete (DELETE)
-- Tenta apagar diretor ID 4003 (Gaspar Noé)
DELETE FROM dbo.sgv_directors WHERE directorId = 4003;

-- Validar 1: Diretor continua na tabela, mas isHidden = 1
SELECT directorId, directorName, isHidden FROM dbo.sgv_directors WHERE directorId = 4003;

-- Validar 2: Deve aparecer 'DELETE' (Soft delete) na tabela de audit
SELECT TOP 2 * FROM dbo.sgv_audit ORDER BY auditId DESC;
GO