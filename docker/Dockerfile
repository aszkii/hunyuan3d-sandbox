# Hunyuan3D-2.1 for Blackwell (sm_120)
# 公式 docker/Dockerfile は cuda12.4/torch2.5.1/arch<=9.0 (Hopperまで) に固定されて
# おり Blackwell で動かないため、CUDA 12.8 / cu128 ベースに読み替えた版。
# リポジトリはローカルの Hunyuan3D-2.1/ を無修正で COPY して使う。
FROM nvidia/cuda:12.8.1-devel-ubuntu22.04

ENV DEBIAN_FRONTEND=noninteractive \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_ROOT_USER_ACTION=ignore

RUN apt-get update && apt-get install -y --no-install-recommends \
    python3 python3-pip python3-dev python-is-python3 \
    build-essential cmake ninja-build git wget unzip pkg-config \
    libegl1-mesa-dev libglib2.0-0 libglvnd0 libgl1 libglx0 libegl1 libgles2 \
    libglvnd-dev libgl1-mesa-dev libgles2-mesa-dev mesa-utils-extra \
    libxrender1 libeigen3-dev libcgal-dev \
    libxi6 libxkbcommon-x11-0 libsm6 libxext6 \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

ENV PYOPENGL_PLATFORM=egl \
    CUDA_HOME=/usr/local/cuda
ENV PATH=${CUDA_HOME}/bin:${PATH} \
    LD_LIBRARY_PATH=${CUDA_HOME}/lib64:${LD_LIBRARY_PATH}

# CUDA 拡張のビルド対象。既定は Blackwell (sm_120)。他の GPU で使う場合は
# Compute Capability に合わせて変更 (https://developer.nvidia.com/cuda-gpus)
ENV TORCH_CUDA_ARCH_LIST="12.0"

RUN pip install --no-cache-dir --upgrade pip setuptools wheel

# Blackwell (sm_120) には cu128 ビルドの torch が必須 (公式指定の 2.5.1+cu124 は非対応)
RUN pip install --no-cache-dir \
    torch==2.7.1 torchvision==0.22.1 torchaudio==2.7.1 \
    --index-url https://download.pytorch.org/whl/cu128

# 依存インストール (requirements.txt は torch を pin していないので上書きされない)
# bpy==4.0 は PyPI から削除済みのため、Blender 公式 wheel サーバーを extra-index に追加
WORKDIR /workspace
COPY Hunyuan3D-2.1/requirements.txt /tmp/requirements.txt
RUN pip install --no-cache-dir -r /tmp/requirements.txt \
    --extra-index-url https://download.blender.org/pypi/

# ローカルリポジトリを無修正で取り込む (公式 Dockerfile は GitHub から clone している箇所)
COPY Hunyuan3D-2.1 /workspace/Hunyuan3D-2.1
WORKDIR /workspace/Hunyuan3D-2.1

# custom_rasterizer: setup.py が torch を import するため --no-build-isolation が必要
RUN pip install --no-build-isolation --no-cache-dir ./hy3dpaint/custom_rasterizer

# DifferentiableRenderer (pybind11 拡張)
RUN cd hy3dpaint/DifferentiableRenderer && bash compile_mesh_painter.sh

# テクスチャ超解像用 RealESRGAN 重み (イメージ内に配置、ホストのリポジトリは汚さない)
RUN mkdir -p hy3dpaint/ckpt && \
    wget -q https://github.com/xinntao/Real-ESRGAN/releases/download/v0.1.0/RealESRGAN_x4plus.pth -P hy3dpaint/ckpt

# HF 重み・rembg モデルはホストにマウントした /data/hf に永続化
ENV HF_HOME=/data/hf \
    U2NET_HOME=/data/hf/u2net

RUN mkdir -p /data/hf gradio_cache save_dir

EXPOSE 7860
CMD ["python3", "gradio_app.py", "--host", "0.0.0.0", "--port", "7860"]
