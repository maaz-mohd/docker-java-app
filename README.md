# Docker Java App

A production-style Java (Spring Boot) REST API demonstrating a complete Docker setup: multi-stage **images**, multi-service **containers**, custom **networks**, persistent **volumes**, **environment variable** configuration, **resource limits**, and **restart policies**.

## Project Structure

```
docker-java-app/
├── src/main/java/com/example/app/
│   ├── Application.java        # Spring Boot entrypoint + health endpoints
│   ├── Item.java                # JPA entity
│   └── ItemController.java      # REST controller + repository
├── src/main/resources/
│   └── application.properties   # Env-driven configuration
├── init-scripts/
│   └── init.sql                 # Postgres init script (mounted volume)
├── .github/workflows/
│   └── docker-build.yml         # CI: build & push image on push to master
├── Dockerfile                   # Multi-stage build (Maven -> JRE runtime)
├── .dockerignore
├── docker-compose.yml           # app + db + pgadmin, networks, volumes, limits
├── .env.example                 # Copy to .env and fill in real values
├── .gitignore
├── pom.xml
└── README.md
```

## Features Demonstrated

| Concept | Where |
|---|---|
| **Images** | Multi-stage `Dockerfile` (Maven build stage → slim Alpine JRE runtime stage) |
| **Containers** | `app`, `db`, `pgadmin` services in `docker-compose.yml` |
| **Networks** | One custom bridge network: `app-network`, so containers can reach each other by service name |
| **Volumes** | A named volume `db-data` + a bind-mounted init script folder |
| **Env vars** | `.env` file consumed via `env_file:` and `${VAR}` substitution |

This project intentionally keeps the `Dockerfile` and `docker-compose.yml` simple and heavily
commented, so it's easy to follow if you're new to Docker. Once you're comfortable with the
basics, common next steps to explore are healthchecks, resource limits, restart policies, and
running containers as a non-root user.

## Prerequisites

- Docker Engine 24+
- Docker Compose v2
- (Optional, for local dev without Docker) JDK 17 + Maven 3.9

## Getting Started

1. Clone the repo and enter the directory:
   ```bash
   git clone https://github.com/<your-username>/docker-java-app.git
   cd docker-java-app
   ```

2. Create your local environment file:
   ```bash
   cp .env.example .env
   # then edit .env and set real DB_PASSWORD / PGADMIN_PASSWORD values
   ```

3. Build and start everything:
   ```bash
   docker compose up --build -d
   ```

4. Check it's running:
   ```bash
   curl http://localhost:8080/api/status
   curl http://localhost:8080/api/items
   ```

5. pgAdmin (optional DB UI): http://localhost:5050

6. Stop everything:
   ```bash
   docker compose down
   ```

   Stop and remove volumes (wipes the database):
   ```bash
   docker compose down -v
   ```

## API Endpoints

| Method | Path | Description |
|---|---|---|
| GET | `/` | Simple liveness message |
| GET | `/api/status` | JSON status used by Docker healthcheck |
| GET | `/api/items` | List all items |
| POST | `/api/items` | Create an item (JSON body: `name`, `description`) |
| GET | `/api/items/{id}` | Get item by id |
| DELETE | `/api/items/{id}` | Delete item by id |
| GET | `/actuator/health` | Spring Boot Actuator health |

## Useful Docker Commands

```bash
# Build the image manually
docker build -t docker-java-app:latest .

# List images / containers / networks / volumes
docker images
docker ps -a
docker network ls
docker volume ls

# Inspect resource usage live
docker stats

# View logs
docker compose logs -f app

# Run only the app container with env vars and a custom network
docker network create my-net
docker run -d --name java-app --network my-net \
  --env-file .env -p 8080:8080 \
  docker-java-app:latest
```

## CI/CD

`.github/workflows/docker-build.yml` builds the Maven project and, on pushes to `master`, builds and pushes the Docker image to Docker Hub. Add these repository secrets in GitHub before pushing:

- `DOCKERHUB_USERNAME`
- `DOCKERHUB_TOKEN`

## Pushing This Project to GitHub

```bash
git init -b master
git add .
git commit -m "Initial commit: Java Docker project with images, containers, networks, volumes, env, resources, policies"
git remote add origin https://github.com/<your-username>/docker-java-app.git
git push -u origin master
```

## Notes

- `.env` is git-ignored — never commit real secrets; only `.env.example` is tracked.
- The `Dockerfile` and `docker-compose.yml` are kept intentionally simple and commented
  line-by-line for learning purposes — see the comments inside each file for an explanation
  of every instruction.
