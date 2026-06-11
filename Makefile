all: build up

up:
	mkdir -p /home/${USER}/data/mariadb
	mkdir -p /home/${USER}/data/wordpress
	cd srcs && docker compose up -d

down:
	cd srcs && docker compose down

build:
	cd srcs && docker compose build

clean: down
	-docker rmi -f $$(docker images -q)

re: clean all

fclean:
	-docker rm nginx wordpress mariadb -f
	-docker volume rm srcs_mariadb srcs_wordpress
	docker run --rm -v /home/${USER}/data:/data alpine sh -c "rm -rf /data/*"
	rm -rf /home/${USER}/data
	-yes | docker system prune -a --volumes

.PHONY: all up down build clean re fclean
