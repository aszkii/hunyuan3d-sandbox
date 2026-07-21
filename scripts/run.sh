#!/usr/bin/env bash
# Hunyuan3D-2.1 コンテナをホストネットワークで起動する
#
#   ./scripts/run.sh            # Gradio Web UI  → http://localhost:7860
#   ./scripts/run.sh api        # APIサーバー    → http://localhost:8081
#   ./scripts/run.sh shell      # コンテナ内シェル (デバッグ用)
#
#   PORT=8000 ./scripts/run.sh  # ポート変更
set -euo pipefail
cd "$(dirname "$0")/.."

IMAGE="${IMAGE:-hunyuan3d21:blackwell}"
NAME="${NAME:-hy3d21}"
MODE="${1:-gradio}"

mkdir -p data/hf data/outputs

# 既存の同名コンテナは作り直す (イメージ更新やモード切替を反映するため)
docker rm -f "$NAME" >/dev/null 2>&1 || true

COMMON_ARGS=(
  --name "$NAME"
  --network host
  --gpus all
  -v "$PWD/data/hf:/data/hf"
  -v "$PWD/data/outputs:/workspace/Hunyuan3D-2.1/save_dir"
)

case "$MODE" in
  gradio)
    PORT="${PORT:-7860}"
    docker run -d "${COMMON_ARGS[@]}" "$IMAGE" \
      python3 gradio_app.py --host 0.0.0.0 --port "$PORT"
    echo "Gradio UI: http://localhost:${PORT}  (初回はモデルDLで起動に時間がかかります)"
    echo "ログ表示中 (Ctrl+Cで表示だけ終了、コンテナは動き続けます)"
    docker logs -f "$NAME"
    ;;
  api)
    PORT="${PORT:-8081}"
    # api_server.py は torchvision_fix を自前で当てないため、無修正のままラッパー経由で適用する
    docker run -d "${COMMON_ARGS[@]}" "$IMAGE" \
      python3 -c "from torchvision_fix import apply_fix; apply_fix(); import sys, runpy; sys.argv = ['api_server.py', '--host', '0.0.0.0', '--port', '${PORT}']; runpy.run_path('api_server.py', run_name='__main__')"
    echo "API server: http://localhost:${PORT}  (docs: Hunyuan3D-2.1/API_DOCUMENTATION.md)"
    docker logs -f "$NAME"
    ;;
  shell)
    docker run -it --rm "${COMMON_ARGS[@]}" "$IMAGE" bash
    ;;
  *)
    echo "usage: $0 [gradio|api|shell]" >&2
    exit 1
    ;;
esac
