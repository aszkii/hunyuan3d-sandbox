#!/usr/bin/env bash
# Hunyuan3D-2.1 Blackwell対応イメージのビルド (初回は1時間前後・~70GB)
set -euo pipefail
cd "$(dirname "$0")/.."

IMAGE="${IMAGE:-hunyuan3d21:blackwell}"

DOCKER_BUILDKIT=1 docker build -f docker/Dockerfile -t "$IMAGE" .
echo
echo "Built image: $IMAGE"
echo "Next: ./scripts/run.sh"
