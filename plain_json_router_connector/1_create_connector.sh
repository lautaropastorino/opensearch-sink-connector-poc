#!/bin/bash

echo "Creando conector"

curl -X POST -H "Content-Type: application/json" --data "{
    \"name\": \"opensearch-sink-connector\",
    \"config\": {
      \"connector.class\": \"io.aiven.kafka.connect.opensearch.OpensearchSinkConnector\",
      \"tasks.max\": \"1\",
      \"topics\": \"transactions\",
      \"key.converter\": \"org.apache.kafka.connect.json.JsonConverter\",
      \"key.converter.schemas.enable\": \"false\",
      \"value.converter\": \"org.apache.kafka.connect.json.JsonConverter\",
      \"value.converter.schemas.enable\": \"false\",
      \"connection.url\": \"http://opensearch:9200\",
      \"aiven.opensearch.mappings.skip\": \"true\",
      \"type.name\": \"_doc\",
      \"key.ignore\": \"true\",
      \"batch.size\": \"2000\",
      \"linger.ms\": \"5000\",
      \"max.retries\": \"10\",
      \"retry.backoff.ms\": \"5000\",

      \"transforms\":\"fieldRouter\",
      \"transforms.fieldRouter.type\":\"org.lautaropastorino.poc.FieldRouter\",
      \"transforms.fieldRouter.field.name\":\"authorizationDate\",
      \"transforms.fieldRouter.source.date.format\": \"yyyy-MM-dd'T'HH:mm:ss.S\",
      \"transforms.fieldRouter.dest.date.format\": \"yyyy-MM\",
      \"transforms.fieldRouter.dest.topic.format\": \"\${topic}-\${field}\"
    }
  }" http://localhost:8083/connectors  | jq .