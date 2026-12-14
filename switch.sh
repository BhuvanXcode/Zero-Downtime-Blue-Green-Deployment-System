
#!/bin/bash

ENVIRONMENT=$1

if [[ "$ENVIRONMENT" != "blue" && "$ENVIRONMENT" != "green" ]]; then
    echo "Usage: ./switch.sh blue OR ./switch.sh green"
    exit 1
fi

sed -i "s/server .*:5000;/server ${ENVIRONMENT}:5000;/" nginx/active.conf

docker compose exec nginx nginx -s reload

echo "Traffic switched to ${ENVIRONMENT}"
curl -s http://localhost
echo
