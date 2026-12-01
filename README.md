# Enterprise Docker Infrastructure
### Security, Isolation & Container Hardening

<p align="center">
  <img src="https://img.shields.io/badge/Docker-2496ED?logo=docker&logoColor=white" alt="Docker"/>
  <img src="https://img.shields.io/badge/Docker_Compose-2496ED?logo=docker&logoColor=white" alt="Docker Compose"/>
  <img src="https://img.shields.io/badge/NGINX-009639?logo=nginx&logoColor=white" alt="NGINX"/>
  <img src="https://img.shields.io/badge/Apache_Tomcat-F8DC75?logo=apachetomcat&logoColor=black" alt="Apache Tomcat"/>
  <img src="https://img.shields.io/badge/MariaDB-003545?logo=mariadb&logoColor=white" alt="MariaDB"/>
  <img src="https://img.shields.io/badge/RabbitMQ-FF6600?logo=rabbitmq&logoColor=white" alt="RabbitMQ"/>
  <img src="https://img.shields.io/badge/Memcached-0066CC?logo=memcached&logoColor=white" alt="Memcached"/>
  <img src="https://img.shields.io/badge/Bash-4EAA25?logo=gnubash&logoColor=white" alt="Bash"/>
  <img src="https://img.shields.io/badge/Linux-FCC624?logo=linux&logoColor=black" alt="Linux"/>
</p>

A security-focused multi-container deployment of the vProfile Java application using Docker Compose.

The project demonstrates container hardening, network segmentation, secrets management, persistent storage, health monitoring, and automated recovery.

## Architecture

```text
                    Users
                      |
                   HTTP :80
                      |
                    NGINX
                      |
               Frontend Network
                      |
                    Tomcat
                      |
               Backend Network
                 /     |      \
                /      |       \
           MariaDB  Memcached  RabbitMQ
            :3306    :11211     :5672
```

### Services

| Service | Technology | Role |
|---|---|---|
| Reverse Proxy | NGINX | External HTTP entry point |
| Application | Apache Tomcat 10.1 | Java application server |
| Database | MariaDB 11 | Persistent relational storage |
| Cache | Memcached | Application caching |
| Message Broker | RabbitMQ 3.13 | Messaging |

## Security Implementation

### Container Hardening
- Non-root execution for all five services.
- All Linux capabilities dropped where configured.
- `no-new-privileges:true`.
- Read-only container filesystems.
- Explicit writable paths using tmpfs and named volumes.
- CPU and memory resource limits.
- Automatic restart policies.

### Network Isolation
- Only NGINX publishes a host port (80).
- Frontend network connects NGINX and Tomcat.
- Internal backend network isolates application dependencies.
- Database, cache, and message broker ports are not published to the host.

### Secrets Management
- Randomly generated database and RabbitMQ passwords.
- Sensitive files excluded from Git.
- MariaDB credentials supplied through Docker secrets.
- RabbitMQ credentials supplied through a mounted configuration file.
- Tomcat application properties mounted read-only.

### Health & Recovery
- Tomcat `/health` endpoint.
- Docker Compose healthchecks.
- Automatic container restart after process failure.

### Persistent Storage
- MariaDB named volume.
- RabbitMQ named volume.
- Tested persistence across container recreation.

## Prerequisites

- Docker Engine
- Docker Compose plugin
- Git
- Linux or WSL2 environment
- OpenSSL
- Maven (or Docker-based Maven build)

## Application Preparation

The application WAR and database initialization SQL are intentionally not committed.

Build the application from the upstream source:

```bash
git clone https://github.com/hkhcoder/vprofile-project.git ~/vprofile-src

cd ~/vprofile-src

docker run --rm \
  -v "$PWD":/app \
  -w /app \
  maven:3.9-eclipse-temurin-17 \
  mvn -q package -DskipTests
```

Copy the generated artifacts into this repository:

```bash
REPO_DIR="$HOME/enterprise-docker-infrastructure"

cp target/vprofile-v2.war "$REPO_DIR/tomcat/application.war"
cp src/main/resources/application.properties "$REPO_DIR/secrets/application.properties"
```

The database initialization file is provided in `mariadb/init.sql`.

## Configuration & Secrets

Create the local environment and secret files:

```bash
mkdir -p secrets

cp .env.example .env

openssl rand -hex 16 > secrets/db_root_password.txt

DBPASS=$(openssl rand -hex 16)
RMQPASS=$(openssl rand -hex 16)

printf '%s' "$DBPASS" > secrets/db_password.txt

printf 'default_user = test\ndefault_pass = %s\n' \
  "$RMQPASS" > secrets/rabbitmq_credentials.conf

sed -i \
  "s/^jdbc.password=.*/jdbc.password=$DBPASS/; s/^rabbitmq.password=.*/rabbitmq.password=$RMQPASS/" \
  secrets/application.properties
```

Never commit `.env` or files inside `secrets/`.

## Deployment

```bash
./scripts/deploy.sh
```

Open:

http://localhost

Ensure port 80 is available before deployment.

## Validation

```bash
./scripts/validate.sh
```

The validation script checks:
- Container status.
- Non-root execution.
- HTTP health endpoints.
- Published ports.

## Backup

```bash
./scripts/backup.sh
```

Database backups are generated under `backups/`.

## Tested Requirements

| Requirement | Result |
|---|---|
| Tomcat health endpoint | Passed |
| Strong randomized credentials | Passed |
| MariaDB persistence | Passed |
| RabbitMQ persistence | Passed |
| Backend network isolation | Passed |
| Tomcat host port isolation | Passed |
| Automatic restart | Passed |
| Non-root containers | Passed |
| HTTP application availability | Passed |
| Database backup generation | Passed |

## Documentation

- `docs/security.md` - Security implementation.
- `docs/troubleshooting.md` - Troubleshooting guide.
- `docs/architecture.md` - System architecture.

## Known Limitations

- HTTP only; TLS is not configured.
- Elasticsearch integration is outside the project scope.
- The original WAR may contain demo credentials in its image layers.
- This deployment is intended for a trusted lab environment, not direct production use.

## License

Educational and portfolio project.
