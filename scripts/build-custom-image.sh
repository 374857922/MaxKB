#!/usr/bin/env bash
set -euo pipefail

# Build custom MaxKB image with customized Admin UI (no upgrade button + Hermes SSO page)
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
IMAGE_TAG="${1:-v9527-maxkb-custom:v3}"
BASE_IMAGE="${BASE_IMAGE:-registry.fit2cloud.com/maxkb/maxkb:latest}"

echo "Building custom MaxKB image: $IMAGE_TAG (base: $BASE_IMAGE)"
docker build \
  -f "$ROOT/installer/Dockerfile.custom-ui" \
  --build-arg "BASE_IMAGE=$BASE_IMAGE" \
  -t "$IMAGE_TAG" \
  "$ROOT"

echo "Done! You can now set 'image: $IMAGE_TAG' in v9527/docker-compose.yml."
