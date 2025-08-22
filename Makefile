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

install-bot:
	docker run --rm --name node \
		--interactive \
		--volume $(shell pwd)/src/discord-bot:/app \
		--user ${HOST_UID}:${HOST_GID} \
		--workdir /app \
		node:${NODE_VERSION} npm install

dev-tunnel:
	bin/ngrok