#!/bin/bash
set -euo pipefail

# Script to build, tag, and push the kaniko-base image to Docker Hub
# Usage: ./deploy_digitalocean_image.sh [TAG]

# Color output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration
IMAGE_NAME="digitaloceanapps/kaniko-base"
DOCKERFILE_PATH="deploy/Dockerfile"
DOCKER_TARGET="kaniko-base"

# Get tag from argument or use default
TAG="${1:-latest}"

# Ensure Docker is installed and running
if ! command -v docker &> /dev/null; then
    echo -e "${RED}Error: Docker is not installed or not in PATH${NC}"
    exit 1
fi

if ! docker ps &> /dev/null; then
    echo -e "${RED}Error: Docker daemon is not running${NC}"
    exit 1
fi

# Check Docker authentication
if ! docker info | grep -q "Username"; then
    echo -e "${YELLOW}Warning: Not logged into Docker Hub. You may need to run 'docker login' to push.${NC}"
fi

echo -e "${GREEN}Building Docker image: ${IMAGE_NAME}:${TAG}${NC}"
echo "Target: ${DOCKER_TARGET}"
echo "Dockerfile: ${DOCKERFILE_PATH}"
echo "Tag: ${TAG}"
echo ""

# Build the image
if docker build \
    -t "${IMAGE_NAME}:${TAG}" \
    -f "${DOCKERFILE_PATH}" \
    --target "${DOCKER_TARGET}" \
    .; then
    echo -e "${GREEN}✓ Image built successfully: ${IMAGE_NAME}:${TAG}${NC}"
else
    echo -e "${RED}✗ Failed to build image${NC}"
    exit 1
fi

echo ""
echo -e "${GREEN}Tagging image as latest${NC}"
if docker tag "${IMAGE_NAME}:${TAG}" "${IMAGE_NAME}:latest"; then
    echo -e "${GREEN}✓ Image tagged as: ${IMAGE_NAME}:latest${NC}"
else
    echo -e "${RED}✗ Failed to tag image${NC}"
    exit 1
fi

echo ""
echo -e "${GREEN}Pushing image to Docker Hub...${NC}"
if docker push "${IMAGE_NAME}:${TAG}"; then
    echo -e "${GREEN}✓ Successfully pushed: ${IMAGE_NAME}:${TAG}${NC}"
else
    echo -e "${RED}✗ Failed to push image: ${IMAGE_NAME}:${TAG}${NC}"
    exit 1
fi

if docker push "${IMAGE_NAME}:latest"; then
    echo -e "${GREEN}✓ Successfully pushed: ${IMAGE_NAME}:latest${NC}"
else
    echo -e "${RED}✗ Failed to push image: ${IMAGE_NAME}:latest${NC}"
    exit 1
fi

echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}Deployment completed successfully!${NC}"
echo -e "${GREEN}image: ${IMAGE_NAME}:${TAG}${NC}"
echo -e "${GREEN}also tagged as: ${IMAGE_NAME}:latest${NC}"
echo -e "${GREEN}========================================${NC}"