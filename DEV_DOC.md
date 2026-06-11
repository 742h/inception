# Developer Notes

This document covers how to configure, build, and debug this project if you are modifying it.

## Prerequisites
- Linux OS
- Docker and Docker Compose (v2+)
- GNU Make

## Config Files
- `srcs/.env`: Holds general environment variables like the domain name, database name, and usernames.
- `srcs/docker-compose.yml`: Defines the services, volumes, networks, and secrets setup.
- `secrets/credentials.txt`: Contains raw passwords for WordPress Admin (line 1) and Author (line 2).
- `secrets/db_password.txt`: Holds the password for the MariaDB user.
- `secrets/db_root_password.txt`: Holds the MariaDB root password.

## Building and Running
Run these from the root directory:
```bash
make          # Build the Docker images and start the services
make down     # Stop the containers
make build    # Build the images without running them
make clean    # Stop the containers and delete their images
make fclean   # Stop everything and delete all databases, volumes, and images
make re       # Do a full clean up and restart everything
```

## Debugging and CLI Access
To access the shell inside the containers:
```bash
docker exec -it nginx bash
docker exec -it wordpress bash
docker exec -it mariadb bash
```

To check status or logs:
```bash
cd srcs && docker compose ps
cd srcs && docker compose logs -f
```

## Data and Persistence
Volumes are mounted on the host machine to keep data safe when containers restart:
- **WordPress content** is saved at `/home/hassaleh/data/wordpress` on the host, mapped to `/var/www/html` in the container.
- **MariaDB database files** are saved at `/home/hassaleh/data/mariadb` on the host, mapped to `/var/lib/mysql` in the container.

Data stays safe during standard stop/starts (`make down`), and is only wiped if you run `make fclean`.

## Directory Layout
```
Inception/
├── Makefile
├── README.md / USER_DOC.md / DEV_DOC.md
├── secrets/
│   ├── credentials.txt
│   ├── db_password.txt
│   └── db_root_password.txt
└── srcs/
    ├── .env
    ├── docker-compose.yml
    └── requirements/
        ├── nginx/       (Dockerfile, conf/, tools/)
        ├── wordpress/   (Dockerfile, conf/, tools/)
        └── mariadb/     (Dockerfile, conf/, tools/)
```

## Service Communication Flow
```
Browser → NGINX (Port 443/HTTPS) → WordPress (Port 9000/FastCGI) → MariaDB (Port 3306)
```
- Only NGINX exposes ports to the host system.
- All containers talk to each other over the internal `inception` bridge network.
