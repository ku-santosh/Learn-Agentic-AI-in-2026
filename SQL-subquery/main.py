docker run -d --name youtube_pg -e POSTGRES_PASSWORD=postgres -p 5433:5432 postgres:18

docker ps

CONTAINER ID   IMAGE        COMMAND                  CREATED          STATUS          PORTS                          NAMES
3285c7c4df0c  postgres:18  "docker-entrypoint.s…"   3 seconds ago    Up 3 seconds    0.0.0.0:5433->5432/tcp,       youtube_pg
                                                                               [::]:5433->5432/tcp

docker exec -it youtube_pg psql -U postgres

psql (18.4 (Debian 18.4-1.pgdg13+1))
Type "help" for help.

postgres=# CREATE DATABASE youtube_db;
CREATE DATABASE

postgres=#

# Start PostgreSQL container
docker run -d --name youtube_pg \
  -e POSTGRES_PASSWORD=postgres \
  -p 5433:5432 \
  postgres:18

# Verify container
docker ps

# Connect to PostgreSQL
docker exec -it youtube_pg psql -U postgres

# Create database
CREATE DATABASE youtube_db;