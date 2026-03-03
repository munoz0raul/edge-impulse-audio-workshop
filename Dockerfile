# Base image provided by you (Ubuntu 24.04, RB3G2 server variant)
#FROM munoz0raul/ubuntu-rb3:libs
FROM debian:bullseye-slim AS base

ENV DEBIAN_FRONTEND=noninteractive

# Workdir at filesystem root (as in your original file)
WORKDIR /

# -----------------------------------------------------------------------------
# Python virtualenv path exported to PATH for subsequent layers and runtime
# -----------------------------------------------------------------------------
ENV VENV=/opt/venv
ENV PATH="$VENV/bin:$PATH"

# Toolchain, audio libs, Python venv/pip and utilities (as requested)
RUN     apt-get update; apt-get install -y --no-install-recommends \
        python3-venv \
        python3-pip \
        build-essential \
        portaudio19-dev \
        python3-pyaudio \
        sox \
        python3-dev \
        alsa-utils \
        ca-certificates \
        libgl1-mesa-glx \
        curl

# -----------------------------------------------------------------------------
# Phase 3: Create Python venv and install Python packages via pip
#          (same list you provided; fixed minor shell typos/line breaks)
# -----------------------------------------------------------------------------

RUN set -eux; \
    # Instale python3-venv se necessário (dependendo da imagem base)
    apt-get update && apt-get install -y python3-venv vim || true; \
    python3 -m venv "$VENV"; \
    pip install --no-cache-dir \
        edge_impulse_linux \
        numpy \
        pyaudio \
        "opencv-python>=4.5.1.48,<5" \
        paho-mqtt \
        pyaudio \
        sounddevice \
        flask \
        six; \
    # Limpe os arquivos de listas do apt
    rm -rf /var/lib/apt/lists/*

# -----------------------------------------------------------------------------
# Phase 4: Copy your app script and model file; keep model executable
# -----------------------------------------------------------------------------
COPY deployment.eim /
RUN chmod +x /deployment.eim
COPY classify.py /
COPY index.html /
COPY arduino.png /
COPY edgeimpulse.png /
COPY foundries.png /
COPY qualcomm.png /
COPY run-audio.sh /
RUN chmod +x /run-audio.sh

# -----------------------------------------------------------------------------
# Notes:
# - To run with audio devices, remember to pass the sound device into the
#   container, e.g.:
#      docker run --rm -it --net=host --privileged --device /dev/snd --group-add audio -v /tmp:/tmp -v /run/secrets:/run/secrets:ro --name ubuntu --entrypoint /bin/bash audio
#      echo "light=1" > /run/secrets/light-config
#      fioctl devices config set rb3-light1 light-config==./light-config -f demo-ai
#
# -----------------------------------------------------------------------------
