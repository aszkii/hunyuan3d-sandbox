#!/usr/bin/env bash
set -euo pipefail
docker rm -f "${NAME:-hy3d21}" >/dev/null 2>&1 && echo "stopped." || echo "not running."
