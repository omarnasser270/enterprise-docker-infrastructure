# System Architecture

This diagram represents the actual Docker Compose deployment and network boundaries.

```mermaid
flowchart TB
    Users([External Users])

    subgraph Frontend["Frontend Network"]
        direction TB
        NGINX["NGINX<br/>Reverse Proxy<br/>Host Port: 80"]
        Tomcat["Apache Tomcat 10.1<br/>vProfile Application<br/>Container Port: 8080"]

        NGINX -->|"HTTP proxy"| Tomcat
    end

    Users -->|"HTTP :80"| NGINX

    subgraph Backend["Backend Network — Internal / Isolated"]
        direction LR
        MariaDB[("MariaDB 11<br/>Port: 3306")]
        Memcached["Memcached 1.6<br/>Port: 11211"]
        RabbitMQ["RabbitMQ 3.13<br/>Port: 5672"]
    end

    Tomcat -->|"Database connection"| MariaDB
    Tomcat -->|"Cache connection"| Memcached
    Tomcat -->|"Message broker connection"| RabbitMQ

    subgraph Storage["Persistent Storage"]
        DBVolume[("db_data")]
        RMQVolume[("rabbitmq_data")]
    end

    MariaDB --- DBVolume
    RabbitMQ --- RMQVolume

    subgraph Security["Security Controls"]
        S1["Non-root containers"]
        S2["Read-only filesystems"]
        S3["Dropped Linux capabilities"]
        S4["No-new-privileges"]
        S5["Read-only secrets mounts"]
        S6["Resource limits"]
    end

    classDef entry fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
    classDef app fill:#fef3c7,stroke:#d97706,color:#78350f
    classDef backend fill:#dcfce7,stroke:#16a34a,color:#14532d
    classDef storage fill:#f3e8ff,stroke:#9333ea,color:#581c87
    classDef security fill:#f1f5f9,stroke:#64748b,color:#0f172a

    class Users,NGINX entry
    class Tomcat app
    class MariaDB,Memcached,RabbitMQ backend
    class DBVolume,RMQVolume storage
    class S1,S2,S3,S4,S5,S6 security
```

## Network Design

- **Frontend network:** Connects NGINX and Tomcat.
- **Backend network:** Configured with `internal: true` to isolate backend services from external network access.
- **Tomcat:** Connected to both networks to serve application traffic and communicate with backend services.
- **Host exposure:** Only NGINX publishes a host port (`80:80`). Tomcat and backend services are not directly published.

## Persistent Storage

| Volume | Service | Purpose |
|---|---|---|
| `db_data` | MariaDB | Database persistence |
| `rabbitmq_data` | RabbitMQ | Message broker persistence |

## Security Controls

- Non-root execution for NGINX, Tomcat, MariaDB and RabbitMQ.
- Read-only container filesystems where configured.
- Linux capabilities dropped using `cap_drop: ALL`.
- `no-new-privileges` security option.
- Read-only secret and application configuration mounts.
- CPU and memory limits.
- Health checks and automatic restart policies.
