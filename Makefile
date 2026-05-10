COMPOSE := docker compose
SERVICE ?=

.PHONY: help up-core up-nosql up-streaming up-cdc up-search up-graph up-admin up-ui up-monitor up-mongo-ui up-kafka-ui up-cassandra up-elastic-ui up-neo4j setup-kibana-dev up stop restart ps logs config pull reset

help:
	@echo "Local infra commands"
	@echo "  make up-core        # postgres + mysql + mariadb"
	@echo "  make up-nosql       # redis + mongo + cassandra + mongo-express"
	@echo "  make up-streaming   # kafka + kafka-ui"
	@echo "  make up-cdc         # postgres + kafka + kafka-ui + debezium"
	@echo "  make up-search      # elasticsearch + kibana"
	@echo "  make up-graph       # neo4j"
	@echo "  make up-admin       # admin tools only"
	@echo "  make up-ui          # mongo-express only"
	@echo "  make up-monitor     # prometheus + grafana + cadvisor"
	@echo "  make up-mongo-ui    # mongo + mongo-express"
	@echo "  make up-kafka-ui    # kafka + kafka-ui"
	@echo "  make up-cassandra   # cassandra only"
	@echo "  make up-elastic-ui  # elasticsearch + kibana"
	@echo "  make up-neo4j       # neo4j only"
	@echo "  make setup-kibana-dev # dev template + sample docs + data view"
	@echo "  make up SERVICE=postgres"
	@echo "  make up SERVICE=kafka-ui"
	@echo "  make ps             # running services"
	@echo "  make logs SERVICE=kafka"
	@echo "  make stop"
	@echo "  make down"
	@echo "  make reset SERVICE=postgres"

up:
	@if [ -z "$(SERVICE)" ]; then echo "Usage: make up SERVICE=<service>"; exit 1; fi
	$(COMPOSE) up -d $(SERVICE)

up-core:
	$(COMPOSE) --profile core up -d

up-nosql:
	$(COMPOSE) --profile nosql up -d

up-streaming:
	$(COMPOSE) --profile streaming up -d

up-cdc:
	$(COMPOSE) --profile cdc up -d

up-search:
	$(COMPOSE) --profile search up -d

up-graph:
	$(COMPOSE) --profile graph up -d

up-admin:
	$(COMPOSE) --profile admin up -d

up-ui:
	$(COMPOSE) --profile ui up -d

up-monitor:
	$(COMPOSE) --profile monitor up -d

up-mongo-ui:
	$(COMPOSE) up -d mongo mongo-express

up-kafka-ui:
	$(COMPOSE) up -d kafka kafka-ui

up-cassandra:
	$(COMPOSE) up -d cassandra

up-elastic-ui:
	$(COMPOSE) up -d elasticsearch kibana

up-neo4j:
	$(COMPOSE) up -d neo4j

setup-kibana-dev:
	bash ./scripts/setup-kibana-dev.sh

down:
	$(COMPOSE) down

stop:
	@if [ -n "$(SERVICE)" ]; then $(COMPOSE) stop $(SERVICE); else $(COMPOSE) stop; fi

restart:
	@if [ -z "$(SERVICE)" ]; then echo "Usage: make restart SERVICE=<service>"; exit 1; fi
	$(COMPOSE) restart $(SERVICE)

ps:
	$(COMPOSE) ps

logs:
	$(COMPOSE) logs -f --tail=200 $(SERVICE)

config:
	$(COMPOSE) config

pull:
	$(COMPOSE) pull

reset:
	@if [ -z "$(SERVICE)" ]; then echo "Usage: make reset SERVICE=<service>"; exit 1; fi
	$(COMPOSE) stop $(SERVICE)
	$(COMPOSE) rm -f $(SERVICE)
	@case "$(SERVICE)" in \
		postgres) docker volume rm local-infra_postgres_data ;; \
		mysql) docker volume rm local-infra_mysql_data ;; \
		mariadb) docker volume rm local-infra_mariadb_data ;; \
		redis) docker volume rm local-infra_redis_data ;; \
		mongo) docker volume rm local-infra_mongo_data ;; \
		cassandra) docker volume rm local-infra_cassandra_data ;; \
		kafka) docker volume rm local-infra_kafka_data ;; \
		elasticsearch) docker volume rm local-infra_elasticsearch_data ;; \
		neo4j) docker volume rm local-infra_neo4j_data ;; \
		*) echo "No mapped named volume for $(SERVICE)";; \
	esac
