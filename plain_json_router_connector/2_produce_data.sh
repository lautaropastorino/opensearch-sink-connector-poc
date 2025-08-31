#!/bin/bash

echo "Escribiendo en el topico"

docker exec -i kafka bash -c "cat /transactions/transactions_data.json | /bin/kafka-console-producer --bootstrap-server localhost:9092 --topic transactions"