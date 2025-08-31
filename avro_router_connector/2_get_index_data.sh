#!/bin/bash

curl -X GET -H "Content-Type: application/json" --data '{
    "query": {
      "match_all": {}
    }
  }' http://localhost:9200/test-avro-transactions/_search  | jq .