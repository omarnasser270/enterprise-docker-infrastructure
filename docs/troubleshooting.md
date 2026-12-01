# Troubleshooting Guide

| Problem | Possible cause | Action |
|---|---|---|
| Port 80 unavailable | Another process is using port 80 | Stop the conflicting service or change the published port |
| Container keeps restarting | Configuration or dependency issue | Run `docker compose logs <service> --tail 50` |
| Read-only filesystem error | Application needs a writable path | Configure an appropriate tmpfs or volume |
| MariaDB password change ignored | Existing database volume | Reinitialize only when data deletion is acceptable |
| Tomcat unhealthy | Application startup or healthcheck issue | Inspect Tomcat logs and `/health` |
| NGINX returns 502 | Tomcat unavailable | Check Tomcat status and frontend network |
| Backup fails | Database unavailable or credentials incorrect | Check MariaDB logs and Docker secrets |
