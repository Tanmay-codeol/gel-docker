#!/bin/bash

# Gel Database Container Setup for VPS
# This script sets up a Gel database container that accepts remote connections

# Configuration variables
CONTAINER_NAME="gel-db"
GEL_PASSWORD="admin"  
VOLUME_NAME="gel-data"  # Docker volume for data persistence
PORT="5656"  # Default Gel port

echo "Setting up Gel database container for remote access..."

# Create data directory if it doesn't exist (using Docker volume instead)
# No sudo needed - we'll use a Docker volume

# Stop and remove existing container if it exists
docker stop $CONTAINER_NAME 2>/dev/null || true
docker rm $CONTAINER_NAME 2>/dev/null || true

# Create Docker volume for data persistence
docker volume create $VOLUME_NAME 2>/dev/null || true

# Run Gel container with remote access configuration
docker run -d \
  --name $CONTAINER_NAME \
  --restart unless-stopped \
  -p $PORT:5656 \
  -e GEL_SERVER_PASSWORD="$GEL_PASSWORD" \
  -e GEL_SERVER_TLS_CERT_MODE=generate_self_signed \
  -e GEL_SERVER_BIND_ADDRESS=0.0.0.0 \
  -e GEL_SERVER_PORT=5656 \
  -v $VOLUME_NAME:/var/lib/gel/data \
  geldata/gel

echo "Waiting for container to start..."
sleep 10

# Check if container is running
if docker ps | grep -q $CONTAINER_NAME; then
    echo "✅ Gel container is running successfully!"
    echo ""
    echo "Connection Information:"
    echo "======================"
    echo "Host: $(curl -s ifconfig.me || hostname -I | awk '{print $1}')"
    echo "Port: $PORT"
    echo "Password: $GEL_PASSWORD"
    echo ""
    echo "Connect using:"
    echo "gel --dsn gel://gel:$GEL_PASSWORD@YOUR_VPS_IP:$PORT --tls-security insecure"
    echo ""
    echo "Or for clients to link the instance:"
    echo "gel instance link remote_gel --dsn gel://gel:$GEL_PASSWORD@YOUR_VPS_IP:$PORT --tls-security insecure"
    echo ""
    echo "🔥 IMPORTANT SECURITY NOTES:"
    echo "- Change the default password above!"
    echo "- Using self-signed certificate (insecure for production)"
    echo "- Consider setting up proper TLS certificates"
    echo "- Configure firewall rules to restrict access"
else
    echo "❌ Failed to start Gel container"
    echo "Container logs:"
    docker logs $CONTAINER_NAME
fi

# Show container status
echo ""
echo "Container Status:"
docker ps -f name=$CONTAINER_NAME

echo ""
echo "To view logs: docker logs $CONTAINER_NAME"
echo "To stop: docker stop $CONTAINER_NAME"
echo "To restart: docker restart $CONTAINER_NAME"
