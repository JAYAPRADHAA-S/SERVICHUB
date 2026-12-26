#!/bin/bash

# Exit immediately if a command exits with a non-zero status
set -e

echo "🚀 Starting Deployment Process..."

# 1. Pull the latest code from GitHub
echo "📥 Fetching latest changes from Git..."
git pull origin main

# 2. Build and restart the production containers
echo "📦 Building and starting production Docker containers..."
docker compose -f docker-compose.prod.yml up -d --build

# 3. Wait for the database container to be fully operational
echo "⏳ Waiting for app service initialization..."
sleep 5

# 4. Run Laravel Optimizations
echo "⚡ Optimizing Laravel config, routes, and views..."
docker compose -f docker-compose.prod.yml exec -T app php artisan config:cache
docker compose -f docker-compose.prod.yml exec -T app php artisan route:cache
docker compose -f docker-compose.prod.yml exec -T app php artisan view:cache

# 5. Clean up old Docker images to save disk space
echo "🧹 Pruning unused Docker images and build caches..."
docker image prune -f

echo "✅ Deployment completed successfully! Your backend is live."
