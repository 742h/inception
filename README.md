*This project has been created as part of the 42 curriculum by hassaleh.*

# Inception

## Description

This project is an introduction to system administration using Docker. The goal is to set up a small infrastructure of three services, each running in their own isolated container using Docker Compose:

- **NGINX**: The web server and the only entry point to the infrastructure via port 443 (using TLSv1.2 or TLSv1.3).
- **WordPress + php-fpm**: The content management system.
- **MariaDB**: The database storing the website data.

All containers are built from scratch using custom Dockerfiles based on Debian Bookworm. They communicate over a custom Docker bridge network, and data persists across restarts using Docker named volumes.

## Instructions

### Prerequisites
- Docker and Docker Compose (v2 or higher)
- GNU Make

### How to Run

1. **Add the domain to your hosts file** (only needs to be done once):
   ```bash
   echo "127.0.0.1 hassaleh.42.fr" >> /etc/hosts
   ```

2. **Build and start the containers**:
   ```bash
   make
   ```

3. **Access the site**:
   Open your browser and go to: **https://hassaleh.42.fr** (or **https://hassaleh.42.fr/wp-admin** for the admin dashboard).
   *Note: You will need to accept the self-signed SSL certificate warning in your browser.*

### Makefile Commands

| Command | Description |
| :--- | :--- |
| `make` | Build images and start all containers |
| `make down` | Stop containers without deleting volumes/data |
| `make clean` | Stop containers and remove images |
| `make fclean` | Stop containers, remove images, and delete volumes/data |
| `make re` | Perform a clean up and rebuild everything from scratch |

## Project Description

### Docker Setup
Every service runs in its own container built from a custom Dockerfile based on `debian:bookworm`. No pre-built/ready-made service images are used. The orchestration is defined in `srcs/docker-compose.yml` and managed via a root `Makefile`.

### Design Decisions
- **Debian Bookworm**: Used as the base image for all services since it is the penultimate stable release of Debian.
- **Docker Secrets**: Passwords and sensitive data are stored as text files under the `secrets/` directory and mounted as Docker secrets at `/run/secrets/` inside the containers, keeping them out of environment variables and Docker metadata.
- **WP-CLI**: Used to automate downloading, configuring, and installing WordPress during container startup.
- **Self-signed SSL**: Automatically generated during the Nginx container startup.
- **PID 1 (exec)**: Used `exec` at the end of the entrypoint scripts to replace the shell process with the service process, allowing correct handling of Docker stop signals.

### Comparisons

#### Virtual Machines vs Docker
| Aspect | Virtual Machines | Docker |
| :--- | :--- | :--- |
| **Architecture** | Runs a full guest OS on top of a hypervisor | Shares the host OS kernel and runs as isolated processes |
| **Resources** | Heavy (needs dedicated RAM, CPU, and disk space for each VM) | Lightweight (shares host resources, very low overhead) |
| **Startup Time** | Slow (takes minutes to boot the OS) | Fast (starts in seconds) |
| **Isolation** | Strong hardware-level isolation | Process-level namespace isolation |

#### Secrets vs Environment Variables
| Aspect | Docker Secrets | Environment Variables |
| :--- | :--- | :--- |
| **Storage** | Mounted as temporary files in `/run/secrets/` | Stored in plaintext in the container configuration |
| **Security** | Highly secure; not visible via container metadata inspection | Unsecure; anyone with access to `docker inspect` can read them |
| **Scope** | Only accessible to the specific services that request them | Available to any process running inside the container |

#### Docker Network (Bridge) vs Host Network
| Aspect | Bridge Network | Host Network |
| :--- | :--- | :--- |
| **Isolation** | Creates a private virtual network namespace | Shares the host network namespace directly |
| **IP Address** | Containers get internal private IP addresses | Containers use the host's IP address directly |
| **Security** | Secure; only explicitly exposed ports can be reached | Less secure; all ports opened by the container are open on the host |

#### Docker Volumes vs Bind Mounts
| Aspect | Named Volumes | Bind Mounts |
| :--- | :--- | :--- |
| **Management** | Managed entirely by Docker inside its storage directory | Points to a specific, absolute directory on the host |
| **Portability** | Highly portable and easy to manage via Docker CLI | Harder to share (depends on host-specific directory structure) |
| **Permissions** | Managed automatically by Docker | Tied directly to host user/group permissions |

## Resources
- [Docker Documentation](https://docs.docker.com/)
- [Docker Compose Documentation](https://docs.docker.com/compose/)
- [NGINX Documentation](https://nginx.org/en/docs/)
- [WordPress CLI Handbook](https://make.wordpress.org/cli/handbook/)
- [MariaDB Documentation](https://mariadb.com/kb/en/documentation/)

*Note on AI tools: I used AI to help research configuration files, format comparison tables, and troubleshoot some networking issues between containers during development.*
