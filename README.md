# hunyuan3d-sandbox

[Hunyuan3D-2.1](https://github.com/Tencent-Hunyuan/Hunyuan3D-2.1)(画像→3Dアセット生成)を
**Blackwell世代GPU (sm_120)** で動かすためのDockerサンドボックス。

公式のDocker手順はCUDA 12.4 + torch 2.5.1(アーキテクチャ指定もHopper世代まで)に
固定されておりBlackwellでは動かない。そこで公式リポジトリは**無修正のsubmodule**として
取り込み、こちら側のDockerfileだけで CUDA 12.8 / torch 2.7.1+cu128 /
`TORCH_CUDA_ARCH_LIST=12.0` に読み替えている。

```
├── Hunyuan3D-2.1/      # 公式リポジトリ (submodule, 無修正)
├── docker/Dockerfile   # Blackwell対応のビルド定義 (公式docker/Dockerfileは使わない)
├── scripts/            # 下記の3スクリプト
└── data/               # モデル重み・生成物の置き場 (git管理外, 詳細は data/README.md)
```

## 事前準備

1. **NVIDIAドライバ** — CUDA 12.8対応版 (570以降)。確認: `nvidia-smi`
2. **Docker Engine** — https://docs.docker.com/engine/install/ubuntu/
3. **NVIDIA Container Toolkit** — コンテナからGPUを使うために必要
   https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/latest/install-guide.html
   確認: `docker run --rm --gpus all nvidia/cuda:12.8.1-base-ubuntu22.04 nvidia-smi`
4. **ディスク空き容量** — 60GB以上 (イメージ ~38GB + モデル重み ~11GB + 作業分)
5. **GPU世代の確認** — 既定はBlackwell (sm_120) 向け。それ以外のGPUで使う場合は
   `docker/Dockerfile` の `TORCH_CUDA_ARCH_LIST` を
   [Compute Capability](https://developer.nvidia.com/cuda-gpus) に合わせて変更する

## セットアップ

```bash
# submodule込みでクローン (--recursive を忘れずに)
git clone --recursive git@github.com:aszkii/hunyuan3d-sandbox.git
cd hunyuan3d-sandbox

# イメージをビルド (初回 ~40分。回線速度に依存)
./scripts/build.sh
```

## 使い方

```bash
./scripts/run.sh            # Gradio Web UI → http://localhost:7860
./scripts/run.sh api        # REST APIサーバー → http://localhost:8081
./scripts/run.sh shell      # コンテナ内シェル (デバッグ用, 終了時に破棄)
./scripts/stop.sh           # コンテナ停止・削除
```

- 初回起動時のみモデル重み (~11GB) を自動ダウンロードする。`data/hf/` に永続化されるので2回目以降は数分で起動。
- 生成結果は `data/outputs/` に出力される。
- コンテナは `--network host` で動く。ポート変更は `PORT=8000 ./scripts/run.sh`。
- APIの仕様は `Hunyuan3D-2.1/API_DOCUMENTATION.md` を参照。

## スクリプトの中身 (仕組み)

| スクリプト | やっていること |
|---|---|
| `build.sh` | サンドボックスルートをコンテキストに `docker build -f docker/Dockerfile -t hunyuan3d21:blackwell .` を実行。submoduleの中身はイメージにCOPYされる |
| `run.sh` | 既存コンテナを作り直して `docker run -d --network host --gpus all` で起動し、`data/hf` (HFキャッシュ) と `data/outputs` (生成物) をマウント。起動後はログを追尾表示 (Ctrl+Cで表示だけ終了) |
| `stop.sh` | コンテナ (`hy3d21`) を停止・削除。イメージと重みキャッシュは残る |

環境変数で上書き可能: `IMAGE`(イメージ名) / `NAME`(コンテナ名) / `PORT`(ポート)。

## ハマりどころメモ

- **`bpy==4.0` がPyPIに存在しない** — 削除済みのため、DockerfileでBlender公式wheelサーバー
  (`https://download.blender.org/pypi/`) をextra-indexに追加している。
- **`api_server.py` はtorchvision互換パッチを自前で当てない** — `run.sh api` がラッパー経由で
  適用する (リポジトリ無修正を保つため)。
- **CUDA拡張のビルドはGPU世代に依存する** — Blackwell以外のGPUで拡張のロードに失敗する・
  生成結果がおかしい場合は `TORCH_CUDA_ARCH_LIST` が合っているか確認 (変更後は要リビルド)。

## ライセンス

モデルと公式コードは Tencent Hunyuan Community License(EU/英国/韓国では利用不可、
月間アクティブユーザー1億超の製品は要別途許諾)。詳細は `Hunyuan3D-2.1/LICENSE`。
