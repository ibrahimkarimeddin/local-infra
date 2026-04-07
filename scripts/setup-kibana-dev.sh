#!/usr/bin/env bash

set -euo pipefail

ES_URL="${ES_URL:-http://localhost:9200}"
KIBANA_URL="${KIBANA_URL:-http://localhost:5601}"
INDEX_TEMPLATE_NAME="${INDEX_TEMPLATE_NAME:-dev-logs-template}"
INDEX_PATTERN="${INDEX_PATTERN:-dev-logs-*}"
INDEX_NAME="${INDEX_NAME:-dev-logs-$(date +%Y.%m.%d)}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SAMPLE_FILE="${SAMPLE_FILE:-$SCRIPT_DIR/../sample-data/elasticsearch/dev-logs.ndjson}"

wait_for_http() {
  local url="$1"
  local name="$2"
  local max_attempts="${3:-60}"
  local sleep_seconds="${4:-2}"

  for ((attempt = 1; attempt <= max_attempts; attempt++)); do
    if curl -fsS "$url" >/dev/null 2>&1; then
      return 0
    fi
    sleep "$sleep_seconds"
  done

  echo "$name is not ready: $url" >&2
  return 1
}

echo "Waiting for Elasticsearch..."
wait_for_http "$ES_URL" "Elasticsearch"

echo "Waiting for Kibana..."
wait_for_http "$KIBANA_URL/api/status" "Kibana"

echo "Creating index template: $INDEX_TEMPLATE_NAME"
curl -fsS -X PUT "$ES_URL/_index_template/$INDEX_TEMPLATE_NAME" \
  -H 'Content-Type: application/json' \
  -d @- >/dev/null <<JSON
{
  "index_patterns": ["$INDEX_PATTERN"],
  "priority": 500,
  "template": {
    "settings": {
      "number_of_shards": 1,
      "number_of_replicas": 0
    },
    "mappings": {
      "dynamic": true,
      "properties": {
        "@timestamp": { "type": "date" },
        "service": { "type": "keyword" },
        "environment": { "type": "keyword" },
        "level": { "type": "keyword" },
        "message": { "type": "text" },
        "duration_ms": { "type": "integer" },
        "trace_id": { "type": "keyword" },
        "host": { "type": "keyword" },
        "tags": { "type": "keyword" }
      }
    }
  }
}
JSON

echo "Loading sample documents into $INDEX_NAME"
python3 - "$SAMPLE_FILE" "$INDEX_NAME" <<'PY' | curl -fsS -X POST "$ES_URL/_bulk?refresh=true" \
  -H 'Content-Type: application/x-ndjson' \
  --data-binary @- >/dev/null
import json
import sys

sample_file = sys.argv[1]
index_name = sys.argv[2]

with open(sample_file, "r", encoding="utf-8") as fh:
    for line in fh:
        line = line.strip()
        if not line:
            continue
        doc = json.loads(line)
        doc_id = doc.pop("_id")
        print(json.dumps({"index": {"_index": index_name, "_id": doc_id}}))
        print(json.dumps(doc))
PY

echo "Creating Kibana data view"
curl -fsS -X POST "$KIBANA_URL/api/data_views/data_view" \
  -H 'Content-Type: application/json' \
  -H 'kbn-xsrf: local-infra' \
  -d @- >/dev/null <<JSON
{
  "data_view": {
    "id": "dev-logs",
    "name": "Dev Logs",
    "title": "$INDEX_PATTERN",
    "timeFieldName": "@timestamp",
    "allowNoIndex": true
  },
  "override": true
}
JSON

echo "Kibana dev setup complete."
echo "Data view: Dev Logs"
echo "Index pattern: $INDEX_PATTERN"
echo "Sample index: $INDEX_NAME"
