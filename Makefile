include .env
export

start:
	@docker compose --file docker-compose.yml up --detach

stop:
	@docker compose --file docker-compose.yml down

install:
	@docker compose --file docker-compose.yml down --remove-orphans -v
	@docker compose --file docker-compose.yml build --no-cache --pull
	@docker compose --file docker-compose.yml up --detach --wait
