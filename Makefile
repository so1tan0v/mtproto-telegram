SHELL := /bin/sh

COMPOSE ?= docker compose
ENV_FILE ?= .env
MTPROTO_PORT ?= 443
HOST ?=

.DEFAULT_GOAL := help

.PHONY: help install up down restart logs ps link secret clean

help:
	@printf '%s\n' \
		'help - MTProto proxy commands:' \
		'  install        Create .env, start proxy, print connection link' \
		'  up             Start proxy' \
		'  down           Stop proxy' \
		'  restart        Restart proxy' \
		'  logs           Show container logs' \
		'  ps             Show container status' \
		'  link HOST=ip   Print Telegram proxy link' \
		'  secret         Generate a new 32-char hex secret' \
		'' \
		'Examples:' \
		'  make install' \
		'  make install HOST=1.2.3.4' \
		'  make install HOST=proxy.example.com MTPROTO_PORT=443'

install: $(ENV_FILE)
	@$(COMPOSE) up -d
	@$(MAKE) link HOST="$(HOST)"

$(ENV_FILE):
	@printf 'MTPROTO_SECRET=%s\nMTPROTO_PORT=%s\n' "$$(openssl rand -hex 16)" "$(MTPROTO_PORT)" > "$(ENV_FILE)"
	@printf 'Created %s\n' "$(ENV_FILE)"

up: $(ENV_FILE)
	@$(COMPOSE) up -d

down:
	@$(COMPOSE) down

restart:
	@$(COMPOSE) restart

logs:
	@$(COMPOSE) logs -f --tail=100

ps:
	@$(COMPOSE) ps

link: $(ENV_FILE)
	@secret="$$(sed -n 's/^MTPROTO_SECRET=//p' "$(ENV_FILE)")"; \
	port="$$(sed -n 's/^MTPROTO_PORT=//p' "$(ENV_FILE)")"; \
	host="$(HOST)"; \
	if [ -z "$$host" ]; then \
		host="$$(curl -fsS https://api.ipify.org 2>/dev/null || true)"; \
	fi; \
	if [ -z "$$host" ]; then \
		printf '%s\n' 'Proxy is running. To print the link, run: make link HOST=<server-ip-or-domain>'; \
	else \
		printf 'tg://proxy?server=%s&port=%s&secret=%s\n' "$$host" "$$port" "$$secret"; \
		printf 'https://t.me/proxy?server=%s&port=%s&secret=%s\n' "$$host" "$$port" "$$secret"; \
	fi

secret:
	@openssl rand -hex 16

clean:
	@$(COMPOSE) down -v
