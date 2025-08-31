#!/bin/bash

curl -X GET -H "Content-Type: application/json" --data '{
    "query": {
      "match_all": {}
    }
  }' http://localhost:9200/transactions-2025-08/_search  | jq .