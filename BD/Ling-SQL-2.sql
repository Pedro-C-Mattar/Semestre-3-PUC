//1.

(SELECT actors.first_name, actors.last_name
FROM actors) 
INTERSECT
(SELECT directors.first_name, directors.last_name
FROM directors)

//2.

(SELECT actors.first_name, actors.last_name
FROM actors) 
EXCEPT
(SELECT directors.first_name, directors.last_name
FROM directors)

//3.

(SELECT actors.first_name, actors.last_name
FROM actors) 
UNION 
(SELECT directors.first_name, directors.last_name
FROM directors)

//4.

(SELECT movies.name
FROM movies)
EXCEPT
(SELECT movies.name
FROM movies INNER JOIN movies_directors ON (movies.id = movies_directors.movie_id) INNER JOIN directors ON (movies_directors.director_id = directors.id))

//5.

SELECT actors.first_name, actors.last_name, COUNT(roles.actor_id) AS Total
FROM actors INNER JOIN roles ON (actors.id = roles.actor_id)
GROUP BY actors.first_name,  actors.last_name
HAVING Total < 2

//6.

SELECT movies_genres.genre, movies.year, COUNT(roles.actor_id) as total, AVG(movies.id) as media
FROM movies INNER JOIN movies_genres ON (movies.id = movies_genres.movie_id) INNER JOIN roles ON (roles.movie_id = movies.id) INNER JOIN actors ON (actors.id = roles.actor_id)
GROUP BY movies_genres.genre, movies.year
HAVING total < 2