#!/bin/bash

sudo sysctl -w vm.max_map_count=262144

echo "Creando contenedores"

docker-compose up -d --force-recreate -V

echo "Esperando a que levante el Kafka..."

sleep 45s

echo "Creando tópico transactions"

docker exec kafka /bin/kafka-topics --bootstrap-server localhost:9092 --create --topic test-avro-transactions

echo "Esperando a que levante el OpenSearch..."

sleep 20s

echo "Creando index template"

curl --location --request PUT 'localhost:9200/_index_template/test-avro-transactions' \
--header 'Content-Type: application/json' \
--data '{
    "index_patterns": [
        "test-avro-transactions-*"
    ],
    "template": {
        "aliases": {
            "test-avro-transactions": {}
        },
        "settings": {
            "number_of_shards": 1,
            "number_of_replicas": 1
        },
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
    }
}' | jq .