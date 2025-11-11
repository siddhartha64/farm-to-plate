#!/bin/bash

echo "Stopping FTP Authentication Service..."

docker-compose down

echo ""
echo "FTP Authentication Service has been stopped!"
echo ""
echo "To start again: ./start.sh"

