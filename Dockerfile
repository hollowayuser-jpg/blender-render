# Imagem enxuta de render 3D (somente software publico).
# NENHUM codigo da _base, script, .blend, asset, token ou caminho local entra aqui.
# Base ubuntu (sem CUDA): o Blender traz os kernels Cycles/OptiX e o driver vem do host.
FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive \
    BLENDER_VER=5.2.2 \
    BLENDER_DIR=/opt/blender-5.2.2-linux-x64 \
    NVIDIA_VISIBLE_DEVICES=all \
    NVIDIA_DRIVER_CAPABILITIES=all

RUN apt-get update -qq && apt-get install -y -qq --no-install-recommends \
        ca-certificates curl wget xz-utils ffmpeg \
        python3 python3-pip \
        libxi6 libxxf86vm1 libxfixes3 libxrender1 libgl1 \
        libsm6 libxkbcommon0 libegl1 libglvnd0 libgomp1 \
    && pip3 install --no-cache-dir --quiet jupyter_server \
    && wget -q "https://download.blender.org/release/Blender5.2/blender-${BLENDER_VER}-linux-x64.tar.xz" -O /tmp/blender.tar.xz \
    && tar -xf /tmp/blender.tar.xz -C /opt \
    && rm -f /tmp/blender.tar.xz \
    && ln -sf "${BLENDER_DIR}/blender" /usr/local/bin/blender \
    && apt-get clean && rm -rf /var/lib/apt/lists/* /root/.cache

# /start.sh compativel com render.py: raiz do Jupyter em "/" (o render.py usa api/contents/workspace/...),
# porta 8888 em 0.0.0.0, token = $JUPYTER_PASSWORD, acesso remoto liberado para o proxy do RunPod.
RUN printf '#!/bin/bash\nmkdir -p /workspace\nexec jupyter server --ip=0.0.0.0 --port=8888 --no-browser --allow-root --ServerApp.root_dir=/ --IdentityProvider.token="${JUPYTER_PASSWORD:-}" --ServerApp.allow_remote_access=True --ServerApp.allow_origin="*" --ServerApp.disable_check_xsrf=True\n' > /start.sh \
    && chmod +x /start.sh

WORKDIR /workspace
EXPOSE 8888
CMD ["/start.sh"]
