# System Architecture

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

Persistent Volumes:
- db_data
- rabbitmq_data
```

## Network Design
- NGINX and Tomcat communicate through the frontend network.
- Tomcat communicates with backend services through the internal backend network.
- Backend services are isolated from direct host access.
