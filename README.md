# Local Infra Toolbox

Reusable local infrastructure for database and data-platform work using Docker Compose profiles.

## Included stacks

- `core`: PostgreSQL, MySQL, MariaDB
- `nosql`: Redis, MongoDB, Cassandra, Mongo Express
- `streaming`: Kafka, Kafka UI
- `cdc`: PostgreSQL, Kafka, Kafka UI, Debezium
- `search`: Elasticsearch, Kibana
- `graph`: Neo4j
- `admin`: Kafka UI, Mongo Express
- `ui`: Mongo Express
- `monitor`: Prometheus, Grafana, cAdvisor

## Quick start

1. Make sure Docker Desktop is running.
2. Review or edit `.env` if you want different ports or credentials.
3. Start the stack you need:

```bash
make up-core
make up-nosql
make up-streaming
make up-cdc
make up-search
make up-graph
make up-ui
make up-monitor
```

Or start only one service:

```bash
make up SERVICE=postgres
make up SERVICE=mysql
make up SERVICE=mongo
make up SERVICE=kafka
make up SERVICE=prometheus
make up SERVICE=grafana
```

Or use one-command database + UI pairs:

```bash
make up-mongo-ui
make up-kafka-ui
make up-cassandra
make up-elastic-ui
make up-neo4j
make setup-kibana-dev
```

4. Check status:

```bash
make ps
```

5. Follow logs for one service:

```bash
make logs SERVICE=kafka
```

6. Stop everything:

```bash
make down
```

## Default ports

- PostgreSQL: `5432`
- MySQL: `3306`
- MariaDB: `3307`
- Redis: `6379`
- MongoDB: `27017`
- Cassandra: `9042`
- Kafka broker: `9092`
- Debezium Connect: `8083`
- Elasticsearch: `9200`
- Kibana: `5601`
- Neo4j Browser: `7474`
- Neo4j Bolt: `7687`
- Mongo Express: `8082`
- Kafka UI: `8088`
- Prometheus: `9090`
- Grafana: `3000`
- cAdvisor: `9080`

## Common URLs

- Mongo Express: <http://localhost:8082>
- Kafka UI: <http://localhost:8088>
- Debezium Connect: <http://localhost:8083>
- Elasticsearch: <http://localhost:9200>
- Kibana: <http://localhost:5601>
- Neo4j Browser: <http://localhost:7474>
- Prometheus: <http://localhost:9090>
- Grafana: <http://localhost:3000>

## Elasticsearch Dev Defaults

- `make setup-kibana-dev` creates a `dev-logs-*` index template for local development.
- It loads sample log documents into a daily sample index.
- It creates a Kibana data view named `Dev Logs`.

## Neo4j Defaults

- `make up-neo4j` starts Neo4j by itself.
- Browser URL: <http://localhost:7474>
- Bolt URL: `bolt://localhost:7687`
- Neo4j uses the fixed default username `neo4j`, so this service cannot use `root` as the username.
- Default local password in this repo is `root`.

## Grafana Defaults

- Grafana is provisioned with a default Prometheus datasource.
- Grafana opens to the `Local Infra Overview` dashboard by default.
- The starter dashboard focuses on container health, container count, CPU, memory, and network usage for the local infra containers.



## Recommended pairs

- MongoDB: `make up-mongo-ui`, then open <http://localhost:8082>
- Kafka: `make up-kafka-ui`, then open <http://localhost:8088>
- Elasticsearch: `make up-elastic-ui`, then open <http://localhost:5601>
- Neo4j: `make up-neo4j`, then open <http://localhost:7474>
- Cassandra: `make up-cassandra`, then connect with `cqlsh` or an external client

## Suggested daily workflow

- Use `make up-core` for normal SQL work.
- Use `make up-nosql` only when you need MongoDB or Cassandra.
- Use `make up-streaming` for Kafka development.
- Use `make up-cdc` when testing change data capture with Debezium.
- Use `make up-search` when you need Elasticsearch and Kibana.
- Use `make up-graph` when you need Neo4j.
- Use `make up SERVICE=<name>` when you want just one database at a time.
- Use `make up-monitor` when you want visibility into running containers without starting every database.
