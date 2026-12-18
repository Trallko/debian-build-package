FROM debian:bookworm-slim

ARG DEBIAN_FRONTEND=noninteractive

RUN dpkg --add-architecture arm64 \
    && apt-get update \
    && apt-get install -y --no-install-recommends \
      autoconf \
      automake \
      build-essential \
      ca-certificates \
      cmake \
      crossbuild-essential-arm64:amd64 \
      equivs \
      debhelper \
      devscripts \
      dh-python \
      fakeroot \
      git \
      libgcc-s1:arm64 \
      libtool \
      libc6:arm64 \
      libstdc++6:arm64 \
      lintian \
      meson \
      ninja-build \
      pkg-config \
      pybuild-plugin-pyproject \
      python3-all-dev \
      python3-setuptools \
      python3-wheel \
    && rm -rf /var/lib/apt/lists/*

ENV LC_ALL=C
WORKDIR /work/source
