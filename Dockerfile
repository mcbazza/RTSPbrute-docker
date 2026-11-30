FROM ubuntu:22.04
ARG DEBIAN_FRONTEND=noninteractive
LABEL author="Woolf"
LABEL author_email="woolf24@protonmail.com"
LABEL author_gitlab="https://gitlab.com/woolf/RTSPbrute"
LABEL description="Tool for RTSP that brute-forces routes and credentials, makes screenshots!"

# rtspbrute 1.0.4 pins av<9, which is source-only and needs FFmpeg 4.x to compile.
# Ubuntu 22.04 ships FFmpeg 4.4 - newer bases (FFmpeg 6+, Python 3.12) break the build.
RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential \
        python3-dev \
        python3-setuptools \
        python3-pip \
        pkg-config \
        libjpeg-dev \
        zlib1g-dev \
        ffmpeg \
        libavcodec-dev \
        libavdevice-dev \
        libavfilter-dev \
        libavformat-dev \
        libavutil-dev \
        libswresample-dev \
        libswscale-dev \
    && rm -rf /var/lib/apt/lists/*
RUN pip3 install --no-cache-dir rtspbrute==1.0.4
WORKDIR /RTSPbrute
ENTRYPOINT ["/usr/local/bin/rtspbrute"]
CMD ["--help"]
