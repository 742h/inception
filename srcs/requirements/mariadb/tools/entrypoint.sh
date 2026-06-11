#!/bin/sh

# Read secrets
DB_PASSWORD=$(cat /run/secrets/db_password)
DB_ROOT_PASSWORD=$(cat /run/secrets/db_root_password)

# Create socket directory
mkdir -p /run/mysqld
chown mysql:mysql /run/mysqld

# Check if database needs initialization
if [ ! -d "/var/lib/mysql/${MYSQL_DATABASE}" ]; then
    # Initialize system tables if needed
    if [ ! -d "/var/lib/mysql/mysql" ]; then
        echo "Initializing MariaDB data directory..."
        mysql_install_db --user=mysql --datadir=/var/lib/mysql > /dev/null
    fi

    # Start MariaDB temporarily to set up users and database
    mariadbd --user=mysql --skip-networking &
    pid="$!"

    # Wait for MariaDB to be ready
    echo "Waiting for MariaDB to start..."
    while ! mysqladmin ping --silent 2>/dev/null; do
        sleep 1
    done

    echo "Creating database and users..."
    mysql -u root -e "CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\`;"
    mysql -u root -e "CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${DB_PASSWORD}';"
    mysql -u root -e "GRANT ALL PRIVILEGES ON \`${MYSQL_DATABASE}\`.* TO '${MYSQL_USER}'@'%';"
    mysql -u root -e "ALTER USER 'root'@'localhost' IDENTIFIED BY '${DB_ROOT_PASSWORD}';"
    mysql -u root -p"${DB_ROOT_PASSWORD}" -e "FLUSH PRIVILEGES;"

    # Stop temporary server
    mysqladmin -u root -p"${DB_ROOT_PASSWORD}" shutdown
    wait "$pid"

    echo "MariaDB initialization complete."
fi

echo "Starting MariaDB..."
exec mariadbd --user=mysql
