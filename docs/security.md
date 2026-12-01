# Security Implementation

## Container Hardening
- Non-root execution for all five services.
- Linux capabilities dropped using `cap_drop: ALL`.
- `no-new-privileges:true`.
- Read-only container filesystems.
- Explicit writable paths through tmpfs and named volumes.
- CPU and memory resource limits.
- Restart policies configured for service recovery.

## Network Isolation
- NGINX is the only service publishing a host port.
- Frontend network connects NGINX and Tomcat.
- Backend network is internal.
- MariaDB, RabbitMQ, and Memcached are not directly exposed to the host.

## Secrets Management
- Credentials are stored outside the Git repository.
- `.env` and `secrets/` are excluded through `.gitignore`.
- MariaDB credentials are provided through Docker secrets.
- RabbitMQ credentials are loaded from a mounted configuration file.
- Tomcat receives its runtime application.properties as a read-only mount.

## Health Monitoring
- Tomcat exposes `/health`.
- Docker Compose healthchecks monitor service health.
- Restart policies support automatic recovery.

## Known Limitations
- HTTP is used without TLS; intended for a trusted lab environment.
- Elasticsearch integration is outside the scope of this deployment.
- The application WAR may contain original demo credentials in its image layer.
- Local secrets are stored on the WSL-mounted Windows filesystem.
