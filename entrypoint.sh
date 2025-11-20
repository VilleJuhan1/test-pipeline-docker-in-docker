#!/bin/sh

# Ensure the container is run with the login credentials to Docker Hub
if [ -z "$DOCKER_USER" ] || [ -z "$DOCKER_PWD" ]; then
    echo "Error: DOCKER_USER and DOCKER_PWD environment variables are required."
    exit 1
fi

echo "DEBUG: Received $# arguments"
echo "DEBUG: Arguments are: $@"

echo "$DOCKER_PWD" | docker login -u "$DOCKER_USER" --password-stdin

exec /app/pull-and-push.sh "$@"