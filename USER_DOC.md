# User Guide

This guide explains how to start, stop, and access the services in this stack.

## What is in this stack?
- **NGINX**: The web server. It acts as the only entry point via port 443 (HTTPS).
- **WordPress**: The CMS running with PHP-FPM.
- **MariaDB**: The database.

## Managing the containers

Use the following commands from the root directory:
```bash
make          # Build the images and start all containers
make down     # Stop the containers without losing data
make fclean   # Stop everything and delete all databases/volumes
make re       # Clean up and restart everything
```

## How to access the website

1. **Host setup**: Make sure you have mapped the domain in `/etc/hosts` (only once):
   ```bash
   echo "127.0.0.1 hassaleh.42.fr" >> /etc/hosts
   ```
2. **Open the site**: Go to **https://hassaleh.42.fr** in your browser.
3. **Admin Panel**: Go to **https://hassaleh.42.fr/wp-admin** to log in to the admin dashboard.

*Note: Since the SSL certificate is self-signed, you will see a security warning. You need to bypass it to view the page.*

## Credentials and Logins

All database and WordPress passwords are saved inside the `secrets/` directory:
- `secrets/credentials.txt` (Line 1 is the Admin password, Line 2 is the Author user password)
- `secrets/db_password.txt` (Database user password)
- `secrets/db_root_password.txt` (Database root password)

**WordPress accounts:**
- **Admin**: Username: `hassaleh_boss` (password in line 1 of credentials.txt)
- **Author**: Username: `hassaleh_user` (password in line 2 of credentials.txt)

## Troubleshooting / Checking status

If you need to make sure everything is running properly, you can run:
```bash
# Check container status
cd srcs && docker compose ps

# View live container logs
cd srcs && docker compose logs -f

# Test HTTPS connection from terminal
curl -sk https://hassaleh.42.fr

# Check if database is healthy
docker exec wordpress wp db check --allow-root --path=/var/www/html
```
