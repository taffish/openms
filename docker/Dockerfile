FROM debian:12-slim AS novnc

ENV DEBIAN_FRONTEND=noninteractive

ARG NOVNC_VERSION=1.7.0
ARG NOVNC_SOURCE_SHA256=b1003a11b6e6e8d8f7f5e5586daae7f8ca651d8aee0aa155ff9ac841c48f52c6

RUN set -eux; \
    apt-get -o Acquire::Retries=5 update; \
    apt-get -o Acquire::Retries=5 install -y --no-install-recommends ca-certificates curl; \
    curl --http1.1 -fSL --retry 5 --retry-delay 5 --retry-all-errors \
      -o /tmp/novnc.tar.gz \
      "https://github.com/novnc/noVNC/archive/refs/tags/v${NOVNC_VERSION}.tar.gz"; \
    echo "${NOVNC_SOURCE_SHA256}  /tmp/novnc.tar.gz" | sha256sum -c -; \
    mkdir -p /opt; \
    tar -xzf /tmp/novnc.tar.gz -C /opt; \
    mv "/opt/noVNC-${NOVNC_VERSION}" /opt/noVNC; \
    rm -rf /tmp/novnc.tar.gz /var/lib/apt/lists/*

FROM debian:12-slim AS mono-facade

ENV DEBIAN_FRONTEND=noninteractive

ARG MONO_DEVEL_VERSION=6.8.0.105%2Bdfsg-3.3%2Bdeb12u1
ARG MONO_DEVEL_SHA256=937807f5b1618ce3ea7319cc7ba0f01dc0edf88a2dbff54125d52539032729ac

RUN set -eux; \
    apt-get -o Acquire::Retries=5 update; \
    apt-get -o Acquire::Retries=5 install -y --no-install-recommends ca-certificates curl; \
    curl --http1.1 -fSL --retry 5 --retry-delay 5 --retry-all-errors \
      -o /tmp/mono-devel.deb \
      "https://deb.debian.org/debian/pool/main/m/mono/mono-devel_${MONO_DEVEL_VERSION}_all.deb"; \
    echo "${MONO_DEVEL_SHA256}  /tmp/mono-devel.deb" | sha256sum -c -; \
    dpkg-deb -x /tmp/mono-devel.deb /opt/mono-devel; \
    test -s /opt/mono-devel/usr/lib/mono/4.5/Facades/netstandard.dll

FROM debian:12-slim AS openms-runtime

ARG OPENMS_VERSION=3.5.0
ARG OPENMS_COMMIT=c49149d47d6fcc76d1271d87d3a7fad15d2219de
ARG OPENMS_AMD64_SHA256=4ab20c8d05fe747468648b2378d2e8be2d40cb6230b38d90283b30cfe3d90f68
ARG OPENMS_ARM64_SHA256=e9d0d696dad5de6089deb64a694b3655e2a34aeefe42e49966cc50e1f8fd36fd
ARG OPENMS_LICENSE_SHA256=9cee9ca86c8cd6e32a5a6b27378f5b23ec364eda092013e7ea5c33fc7a633677
ARG OPENMS_AUTHORS_SHA256=206712edbe747a54a8f9137d3b3b0b4eac1de11c98711bdd2dd0d78a28790824
ARG OPENMS_README_SHA256=e060ac8e1d7a9803aa450fcaf64cf299f3d740533c8e5a0e4f3384b4b0046113
ARG NOVNC_VERSION=1.7.0
ARG NOVNC_SOURCE_SHA256=b1003a11b6e6e8d8f7f5e5586daae7f8ca651d8aee0aa155ff9ac841c48f52c6
ARG MONO_DEVEL_VERSION=6.8.0.105%2Bdfsg-3.3%2Bdeb12u1
ARG MONO_DEVEL_SHA256=937807f5b1618ce3ea7319cc7ba0f01dc0edf88a2dbff54125d52539032729ac

ENV DEBIAN_FRONTEND=noninteractive
ENV TERM=dumb

RUN set -eux; \
    apt-get -o Acquire::Retries=5 update; \
    apt-get -o Acquire::Retries=5 install -y --no-install-recommends ca-certificates curl; \
    arch="$(dpkg --print-architecture)"; \
    case "$arch" in \
      amd64) asset_arch=x86_64; openms_sha="$OPENMS_AMD64_SHA256"; thermo_runtime=linux-x64 ;; \
      arm64) asset_arch=arm64; openms_sha="$OPENMS_ARM64_SHA256"; thermo_runtime=linux-arm64 ;; \
      *) echo "unsupported architecture: $arch" >&2; exit 1 ;; \
    esac; \
    openms_url="https://github.com/OpenMS/OpenMS/releases/download/release/${OPENMS_VERSION}/OpenMS-${OPENMS_VERSION}-Debian-Linux-${asset_arch}.deb"; \
    curl --http1.1 -fSL --retry 5 --retry-delay 5 --retry-all-errors \
      -o /tmp/openms.deb "$openms_url"; \
    echo "${openms_sha}  /tmp/openms.deb" | sha256sum -c -; \
    apt-get -o Acquire::Retries=5 install -y --no-install-recommends \
      /tmp/openms.deb \
      dbus-x11 \
      default-jre-headless \
      fonts-dejavu-core \
      libqt6network6 \
      libqt6opengl6 \
      libqt6openglwidgets6 \
      libqt6printsupport6 \
      libqt6sql6 \
      mono-runtime \
      openbox \
      procps \
      python3 \
      python3-websockify \
      qt6-qpa-plugins \
      r-base-core \
      r-cran-gplots \
      websockify \
      x11vnc \
      xauth \
      xvfb; \
    mkdir -p /usr/share/doc/openms-upstream /usr/share/openms-taffish; \
    for file in LICENSE AUTHORS README.md; do \
      curl --http1.1 -fSL --retry 5 --retry-delay 5 --retry-all-errors \
        -o "/usr/share/doc/openms-upstream/${file}" \
        "https://raw.githubusercontent.com/OpenMS/OpenMS/${OPENMS_COMMIT}/${file}"; \
    done; \
    echo "${OPENMS_LICENSE_SHA256}  /usr/share/doc/openms-upstream/LICENSE" | sha256sum -c -; \
    echo "${OPENMS_AUTHORS_SHA256}  /usr/share/doc/openms-upstream/AUTHORS" | sha256sum -c -; \
    echo "${OPENMS_README_SHA256}  /usr/share/doc/openms-upstream/README.md" | sha256sum -c -; \
    printf '%s\n' \
      "upstream_repo=https://github.com/OpenMS/OpenMS" \
      "upstream_tag=release/${OPENMS_VERSION}" \
      "upstream_commit=${OPENMS_COMMIT}" \
      "release_asset=${openms_url}" \
      "release_asset_sha256=${openms_sha}" \
      "architecture=${arch}" \
      "novnc_version=${NOVNC_VERSION}" \
      "novnc_source_sha256=${NOVNC_SOURCE_SHA256}" \
      "mono_devel_version=${MONO_DEVEL_VERSION}" \
      "mono_devel_sha256=${MONO_DEVEL_SHA256}" \
      > /usr/share/openms-taffish/source.txt; \
    dpkg-query -W -f='${Package}\t${Version}\t${Installed-Size}\n' \
      > /usr/share/openms-taffish/debian-packages.tsv; \
    rm -rf /usr/include /usr/lib/cmake /usr/share/doc/html; \
    find /usr/lib -maxdepth 1 -type f -name '*.a' -delete; \
    find /usr/share/OpenMS/THIRDPARTY/ThermoRawFileParser -type f -name '*.pdb' -delete; \
    find /usr/share/OpenMS/THIRDPARTY/ThermoRawFileParser/runtimes \
      -mindepth 1 -maxdepth 1 -type d ! -name "$thermo_runtime" -exec rm -rf {} +; \
    rm -f /tmp/openms.deb; \
    rm -rf /var/lib/apt/lists/* /var/cache/apt/archives/*

FROM openms-runtime

COPY --from=novnc /opt/noVNC/ /opt/noVNC/
COPY --from=mono-facade /opt/mono-devel/usr/lib/mono/4.5/Facades/netstandard.dll /usr/lib/mono/4.5/Facades/netstandard.dll
COPY docker/openms-gui /usr/local/bin/openms-gui
COPY docker/openms-smoke.sh /usr/local/bin/openms-smoke

ENV OPENMS_DATA_PATH=/usr/share/OpenMS
ENV OPENMS_DISABLE_UPDATE_CHECK=ON
ENV LIBGL_ALWAYS_SOFTWARE=1
ENV QT_X11_NO_MITSHM=1
ENV QT_QPA_PLATFORM=xcb

RUN set -eux; \
    chmod 0755 /usr/local/bin/openms-gui /usr/local/bin/openms-smoke; \
    case "$(dpkg --print-architecture)" in \
      amd64) binary_revision=c1370fb7f7c478574c9f48797e526ebca7736bee ;; \
      arm64) binary_revision=bf3bc3faeb6286b7d3d39e1113e169528895d968 ;; \
      *) exit 1 ;; \
    esac; \
    printf '%s\n' \
      "binary_revision=${binary_revision}" \
      >> /usr/share/openms-taffish/source.txt; \
    openms-smoke buildtime

EXPOSE 5801

WORKDIR /root

ENV TAFFISH_ENV=TAFFISH
ENV TAFFISH_NAME=openms
