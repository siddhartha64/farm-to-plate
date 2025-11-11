#!/bin/bash

echo "Starting FTP Authentication Service..."

if ! docker info > /dev/null 2>&1; then
    echo "Error: Docker is not running. Please start Docker and try again."
    exit 1
fi

if docker ps | grep -q "ftp-postgres\|ftp-auth-app"; then
    echo "Containers are already running. Stopping existing containers..."
    docker-compose down
fi

echo "Building Docker images..."
docker-compose build

echo "Starting Docker containers..."
docker-compose up -d --remove-orphans

echo "Waiting for database to be ready..."
sleep 5

echo "Running database migrations..."
docker-compose exec app npm run migrate

echo ""
echo "FTP Authentication Service is starting!"
echo "API will be available at http://localhost:3000"
echo "Health check: http://localhost:3000/health"
echo "Web interface: http://localhost:3000"
echo ""
echo "To view logs: docker-compose logs -f"
echo "To stop: ./stop.sh"

