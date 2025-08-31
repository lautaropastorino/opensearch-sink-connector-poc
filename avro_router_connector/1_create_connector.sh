#!/bin/bash

echo "Esperando a que levante el Connect..."

sleep 15s

echo "Creando conector"

curl -X POST -H "Content-Type: application/json" --data "{
    \"name\": \"opensearch-sink-connector\",
    \"config\": {
      \"connector.class\": \"io.aiven.kafka.connect.opensearch.OpensearchSinkConnector\",
      \"tasks.max\": \"1\",
      \"topics\": \"test-avro-transactions\",
      \"key.converter\": \"org.apache.kafka.connect.storage.StringConverter\",

      \"value.converter\": \"com.amazonaws.services.schemaregistry.kafkaconnect.AWSKafkaAvroConverter\",
      \"value.converter.schemas.enable\": \"true\",
      \"value.converter.endpoint\": \"https://glue.us-east-1.amazonaws.com\",
      \"value.converter.region\": \"us-east-1\",
      \"value.converter.schemaAutoRegistrationEnabled\": \"true\",
      \"value.converter.avroRecordType\": \"GENERIC_RECORD\",
      \"value.converter.registryName\": \"concentrador-tx\",

      \"connection.url\": \"http://opensearch:9200\",
      \"aiven.opensearch.mappings.skip\": \"true\",
      \"type.name\": \"_doc\",
      \"key.ignore\": \"false\",
      \"batch.size\": \"2000\",
      \"linger.ms\": \"5000\",
      \"max.retries\": \"10\",
      \"retry.backoff.ms\": \"5000\",
      \"index.write.method\": \"upsert\",

      \"transforms\":\"fieldRouter,replaceField\",

      \"transforms.fieldRouter.type\":\"org.lautaropastorino.poc.FieldRouter\",
      \"transforms.fieldRouter.field.name\":\"authorizationDate\",
      \"transforms.fieldRouter.source.date.format\": \"yyyyMMdd\",
      \"transforms.fieldRouter.dest.date.format\": \"yyyy-MM\",
      \"transforms.fieldRouter.dest.topic.format\": \"\${topic}-\${field}\",

      \"transforms.replaceField.type\": \"org.apache.kafka.connect.transforms.ReplaceField\$Value\",
      \"transforms.replaceField.exclude\": \"otherField,anotherField,evenAnotherField\"
    }
  }" http://localhost:8083/connectors  | jq .