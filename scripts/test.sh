#!/bin/bash

set -e

BASE_URL="http://localhost/api"

read -r -p "Enter key: " KEY
read -r -p "Enter value: " VALUE

echo "Storing value..."

curl -fsS -X POST -G "$BASE_URL/cache" \
    --data-urlencode "key=$KEY" \
    --data-urlencode "value=$VALUE"

echo
echo "Retrieving value..."

curl -fsS -G "$BASE_URL/cache" \
    --data-urlencode "key=$KEY"

echo
