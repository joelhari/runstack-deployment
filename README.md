# Runstack deployment

This repository contains the Jenkins pipeline and production Docker Compose
configuration used to build, test, and deploy
[Runstack](https://github.com/joelhari/runstack) on a Raspberry Pi.

The Runstack source is included as a Git submodule at `./runstack`. The
submodule pointer records the exact application commit associated with each
deployment configuration revision.

The reusable Jenkins controller and Docker cloud agents are maintained
separately in the
[jenkins-infrastructure repository](https://github.com/joelhari/jenkins-infrastructure).

## Repository structure

```text
.
├── Jenkinsfile
├── compose.yml
├── backend/
│   └── Dockerfile
├── frontend/
│   ├── Dockerfile
│   └── nginx.conf
└── runstack/              # Git submodule
    ├── backend/
    └── frontend/
```

The pipeline builds the application from the pinned submodule revision. Its
generated deployment artifacts are placed in these ignored paths:

```text
backend/backend.jar
frontend/dist/
```

## Clone the repository

Clone this repository together with its submodule:

```sh
git clone --recurse-submodules \
  https://github.com/joelhari/runstack-deployment.git
```

For an existing clone, initialize or synchronize the submodule with:

```sh
git submodule sync --recursive
git submodule update --init --recursive
```

To select a different Runstack revision:

```sh
git -C runstack fetch origin
git -C runstack checkout <commit>
git add runstack
git commit -m "Update Runstack deployment revision"
```

## Runstack pipeline

The Jenkins controller and the `jenkins-docker-agent-node`,
`jenkins-docker-agent-gradle`, and `jenkins-docker-agent-docker` cloud agents
must first be configured as described in the
[jenkins-infrastructure repository](https://github.com/joelhari/jenkins-infrastructure).

Create a new pipeline item for the Runstack deployment:

1. On the Jenkins home page, click **New Item**.
2. Enter an item name, select **Pipeline**, and click **OK**.
3. Configure the pipeline as follows:

   | Setting | Value |
   |---|---|
   | Definition | Pipeline script from SCM |
   | SCM | Git |
   | Repository URL | `https://github.com/joelhari/runstack-deployment.git` |
   | Branch Specifier | `refs/heads/main` |
   | Script Path | `Jenkinsfile` |

The stages run sequentially to limit Raspberry Pi resource usage:

1. Build and test the Spring Boot backend on the Gradle agent.
2. Build and test the Angular frontend on the Node agent.
3. Request deployment approval.
4. Build and launch the production services on the Docker agent.

## Jenkins credentials

Define the application secrets in Jenkins rather than committing them to this
repository:

1. Navigate to **Manage Jenkins → Credentials → System → Global credentials**.
2. Add a **Secret text** credential:

   | Setting | Value |
   |---|---|
   | Secret | Database password |
   | ID | `runstack-postgres-password` |
   | Description | Runstack PostgreSQL Password |

3. Add another **Secret text** credential:

   | Setting | Value |
   |---|---|
   | Secret | Garmin Personal API key |
   | ID | `runstack-garmin-api-key` |
   | Description | Runstack Garmin Personal API Key |

The pipeline exposes these credentials only while Docker Compose creates or
updates the application services.

## Manual deployment

Jenkins normally provides `POSTGRES_PASSWORD` and `GARMIN_PERSONAL_API_KEY`.
For a manual deployment, copy the example environment file and set its values:

```sh
cp .env.example .env
```

Build Runstack, place the executable backend JAR in `backend/backend.jar`, and
copy the Angular browser build into `frontend/dist/`. Then run:

```sh
docker compose up -d --build --remove-orphans
```

Useful commands:

```sh
docker compose ps
docker compose logs -f
docker compose down
```

The `postgres-data` named volume persists database data. `docker compose down`
keeps it; adding `--volumes` permanently deletes the database volume.
