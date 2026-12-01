# rtspbrute 1.0.4 pins av<9, which is source-only and needs FFmpeg 4.x to compile.
# Ubuntu 22.04 ships FFmpeg 4.4 - newer bases (FFmpeg 6+, Python 3.12) break the build.

# --- Stage 1: compile rtspbrute and its dependencies into a virtualenv ---
FROM ubuntu:22.04 AS build
ARG DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential \
        python3-dev \
        python3-venv \
        pkg-config \
        libjpeg-dev \
        zlib1g-dev \
        libavcodec-dev \
        libavdevice-dev \
        libavfilter-dev \
        libavformat-dev \
        libavutil-dev \
        libswresample-dev \
        libswscale-dev \
    && rm -rf /var/lib/apt/lists/*
RUN python3 -m venv /opt/venv \
    && /opt/venv/bin/pip install --no-cache-dir rtspbrute==1.0.4

# --- Stage 2: runtime image with only Python and the FFmpeg 4.4 shared libraries ---
FROM ubuntu:22.04
ARG DEBIAN_FRONTEND=noninteractive
LABEL author="Woolf"
LABEL author_email="woolf24@protonmail.com"
LABEL author_gitlab="https://gitlab.com/woolf/RTSPbrute"
LABEL description="Tool for RTSP that brute-forces routes and credentials, makes screenshots!"
RUN apt-get update && apt-get install -y --no-install-recommends \
        python3 \
        libavcodec58 \
        libavdevice58 \
        libavfilter7 \
        libavformat58 \
        libavutil56 \
        libswresample3 \
        libswscale5 \
    && rm -rf /var/lib/apt/lists/*
COPY --from=build /opt/venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"
WORKDIR /RTSPbrute
ENTRYPOINT ["rtspbrute"]
CMD ["--help"]
