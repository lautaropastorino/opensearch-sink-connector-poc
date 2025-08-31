#!/bin/bash

sudo sysctl -w vm.max_map_count=262144

echo "Creando contenedores"

docker-compose up -d --force-recreate -V

echo "Esperando a que levante el Kafka..."

sleep 45s

echo "Creando tópico transactions"

docker exec kafka /bin/kafka-topics --bootstrap-server localhost:9092 --create --topic transactions

echo "Esperando a que levante el Connect..."

sleep 30s

echo "Creando índice transactions"

curl -X PUT "http://localhost:9200/transactions-2025-08" \
  -H 'Content-Type: application/json' \
  -d '{
    "mappings": {
      "properties": {
        "establishmentId": {
          "type": "keyword"
        },
        "transactionAmount": {
          "type": "double"
        },
        "authorizationDate": {
          "type": "date"
        }
      }
    }
  }' | jq .