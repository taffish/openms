ARG BASE=debian:13-slim@sha256:8aa5a7bf5a1955bddbe7d74fcdd0b91ab30e74362a8b73af672b0481b35b44a0
FROM ${BASE} AS assets
ARG DEBIAN_FRONTEND=noninteractive
ARG NOVNC_VERSION=1.7.0
ARG NOVNC_SHA256=b1003a11b6e6e8d8f7f5e5586daae7f8ca651d8aee0aa155ff9ac841c48f52c6
ARG NET_VERSION=10.0.16
ARG NET_X64=b4cd850a1a2e35254220372ee825feca202df3f51d869c14e7b98ea348ee125c3bbc4f6fa41270f73041d3a167cac2010f148aa2e3070c7791eeb75ad706265d
ARG NET_ARM64=b49e0acb2ec8c0c0d47b10d7aaef4d400f3bf621823bf3522e589fa3ffe2afd2728a1b8405ef5bc2df6ff5d04ec77389878bc0c0e351d2fe07bfac6e1b8895c7
RUN set -eu; \
    apt-get -o Acquire::Retries=5 update; \
    apt-get -o Acquire::Retries=5 install -y --no-install-recommends ca-certificates curl; \
    cd /tmp; apt-get -o Acquire::Retries=5 download mono-devel; \
    dpkg-deb -x mono-devel_*.deb mono; \
    mkdir -p /bundle/usr/lib/mono/4.5/Facades /bundle/opt/dotnet /bundle/opt/noVNC; \
    cp mono/usr/lib/mono/4.5/Facades/netstandard.dll /bundle/usr/lib/mono/4.5/Facades/; \
    dpkg-deb -f mono-devel_*.deb Version > /bundle/opt/mono-devel.version; \
    curl -fsSL --retry 5 --retry-all-errors -o novnc.tgz "https://github.com/novnc/noVNC/archive/refs/tags/v${NOVNC_VERSION}.tar.gz"; \
    echo "$NOVNC_SHA256  novnc.tgz" | sha256sum -c -; \
    tar -xzf novnc.tgz --strip-components=1 -C /bundle/opt/noVNC; \
    case "$(dpkg --print-architecture)" in \
      amd64) rid=x64; sum=$NET_X64 ;; \
      arm64) rid=arm64; sum=$NET_ARM64 ;; \
      *) exit 1 ;; \
    esac; \
    curl -fsSL --retry 5 --retry-all-errors -o net.tgz \
      "https://builds.dotnet.microsoft.com/dotnet/Runtime/${NET_VERSION}/dotnet-runtime-${NET_VERSION}-linux-$rid.tar.gz"; \
    echo "$sum  net.tgz" | sha512sum -c -; tar -xzf net.tgz -C /bundle/opt/dotnet; \
    printf '%s\n' "dotnet_runtime=$NET_VERSION" "dotnet_sha512=$sum" "novnc_version=$NOVNC_VERSION" \
      "novnc_sha256=$NOVNC_SHA256" > /bundle/opt/runtime-sources.txt; \
    rm -rf mono mono-devel_*.deb novnc.tgz net.tgz /var/lib/apt/lists/*

FROM ${BASE} AS runtime
ARG DEBIAN_FRONTEND=noninteractive
ENV TERM=dumb LANG=C.UTF-8
RUN set -eu; \
    apt-get -o Acquire::Retries=5 update; \
    apt-get -o Acquire::Retries=5 install -y --no-install-recommends \
      ca-certificates curl dbus-x11 default-jre-headless fonts-dejavu-core fonts-wqy-zenhei \
      libgomp1 libicu76 libssl3t64 libqt6core6t64 libqt6gui6 libqt6network6 \
      libqt6opengl6 libqt6openglwidgets6 libqt6printsupport6 libqt6sql6 \
      libqt6sql6-sqlite libqt6svg6 libqt6widgets6 libxcb-cursor0 qt6-qpa-plugins \
      mono-runtime libmono-system-data4.0-cil libmono-system-xml-linq4.0-cil \
      libmono-system-net-http4.0-cil libmono-system-runtime-serialization4.0-cil \
      libmono-system-io-compression-filesystem4.0-cil libmono-system-componentmodel-dataannotations4.0-cil \
      openbox procps python3 python3-websockify r-base-core r-cran-gplots \
      websockify x11-utils x11vnc xauth xdotool xvfb; \
    rm -rf /var/lib/apt/lists/* /var/cache/apt/archives/*

COPY --from=assets /bundle/ /
ENV DOTNET_ROOT=/opt/dotnet DOTNET_CLI_TELEMETRY_OPTOUT=1 DOTNET_NOLOGO=1
ENV PATH="/opt/dotnet:${PATH}"
ARG OPENMS_VERSION=3.6.0
ARG OPENMS_COMMIT=5d5cbff4053b281763a1a79bf69e81c27967cfdf
ARG OPENMS_AMD64_SHA256=e6ef155600648d6e59dab3969035e9bad80acf9bfa2d10c59d89d65e922c55c8
ARG OPENMS_ARM64_SHA256=1cb3e3c279f3a78a82c1959b9792890b8b5b60a42450e679dcdb5183a20d0068
ARG OPENMS_LICENSE_SHA256=9cee9ca86c8cd6e32a5a6b27378f5b23ec364eda092013e7ea5c33fc7a633677
ARG OPENMS_AUTHORS_SHA256=66ab508a07b470190624433d0cf97a8465cb5ea6bb955bf0d26bfbf972b3b400
ARG OPENMS_README_SHA256=477c1b5a030dcdbfd8bbb6e27df6b7fe8c6f8bb4b327072c673a0d082b650be9
# The .deb must not enter a layer, including the Action's intermediate build cache.
# Keep the BSD native bridge and notices. Both managed readers are user-supplied.
SHELL ["/bin/bash", "-euo", "pipefail", "-c"]
FROM runtime AS vendor
RUN --mount=type=tmpfs,target=/tmp \
    arch="$(dpkg --print-architecture)"; \
    case "$arch" in \
      amd64) asset_arch=x86_64; openms_sha="$OPENMS_AMD64_SHA256" ;; \
      arm64) asset_arch=aarch64; openms_sha="$OPENMS_ARM64_SHA256" ;; \
      *) exit 1 ;; \
    esac; \
    url="https://github.com/OpenMS/OpenMS/releases/download/v${OPENMS_VERSION}/OpenMS-${OPENMS_VERSION}-Debian-Linux-${asset_arch}.deb"; \
    curl --http1.1 -fsSL --retry 5 --retry-all-errors -o /tmp/openms.deb "$url"; \
    echo "$openms_sha  /tmp/openms.deb" | sha256sum -c -; \
    test "$(dpkg-deb -f /tmp/openms.deb Architecture)" = "$arch"; \
    test "$(dpkg-deb -f /tmp/openms.deb Version)" = "$OPENMS_VERSION"; \
    mkdir /payload; \
    dpkg-deb --fsys-tarfile /tmp/openms.deb | tar -x -C /payload --no-overwrite-dir \
      --exclude='ThermoRawFileParser' --exclude='openms_thermo_bridge' \
      --exclude='*.a' --exclude='cmake' ./usr/bin ./usr/lib ./usr/share/OpenMS ./usr/include/OpenMS; \
    mv /payload/usr/include /sdk; \
    test -z "$(find /payload -iname 'ThermoFisher*.dll' -o -iname 'ThermoRawFileParser*' -o -iname 'ThermoWrapperManaged*')"; \
    mkdir -p /payload/usr/share/doc/openms-upstream /payload/usr/share/openms-taffish; \
    cd /payload/usr/share/doc/openms-upstream; \
    for file in LICENSE AUTHORS README.md; do \
      curl --http1.1 -fsSL --retry 5 --retry-all-errors -o "$file" \
        "https://raw.githubusercontent.com/OpenMS/OpenMS/${OPENMS_COMMIT}/${file}"; \
    done; \
    echo "$OPENMS_LICENSE_SHA256  LICENSE" | sha256sum -c -; \
    echo "$OPENMS_AUTHORS_SHA256  AUTHORS" | sha256sum -c -; \
    echo "$OPENMS_README_SHA256  README.md" | sha256sum -c -; \
    printf '%s\n' "upstream_repo=https://github.com/OpenMS/OpenMS" \
      "upstream_tag=v$OPENMS_VERSION" "upstream_commit=$OPENMS_COMMIT" \
      "release_asset=$url" "release_asset_sha256=$openms_sha" "architecture=$arch" \
      "thermo_readers=not_bundled" "mono_devel=$(cat /opt/mono-devel.version)" \
      > /payload/usr/share/openms-taffish/source.txt

FROM runtime AS official
COPY --from=vendor /payload/ /
RUN set -eu; \
    cat /opt/runtime-sources.txt >> /usr/share/openms-taffish/source.txt; \
    dpkg-query -W -f='${Package}\t${Version}\t${Installed-Size}\n' > /usr/share/openms-taffish/debian-packages.tsv; \
    ldconfig
ENV OPENMS_DATA_PATH=/usr/share/OpenMS OPENMS_DISABLE_UPDATE_CHECK=ON
ENV LIBGL_ALWAYS_SOFTWARE=1 QT_X11_NO_MITSHM=1 QT_QPA_PLATFORM=xcb
ENV PYTHONDONTWRITEBYTECODE=1
RUN OpenMSInfo > /tmp/identity.txt 2>&1; \
    grep -E 'Version[[:space:]]*:[[:space:]]*3\.6\.0([[:space:]]|$)' /tmp/identity.txt; \
    rm /tmp/identity.txt; \
    for tool in FileInfo FileConverter TOPPView TOPPAS INIFileEditor dotnet mono; do command -v "$tool"; done

# Rebuild only the two patched commands against this architecture's generated
# headers and shared objects from the same .deb as the other TOPP programs.
FROM official AS compiler
ARG BOOST_SHA256=de5e6b0e4913395c6bdfa90537febd9028ea4c0735d2cdb0cd9b45d5f51264f5
WORKDIR /build
RUN apt-get -o Acquire::Retries=5 update; \
    apt-get -o Acquire::Retries=5 install -y --no-install-recommends g++ patch bzip2; \
    curl -fsSL --retry 5 --retry-all-errors -o boost.tar.bz2 \
      https://archives.boost.io/release/1.91.0/source/boost_1_91_0.tar.bz2; \
    echo "$BOOST_SHA256  boost.tar.bz2" | sha256sum -c -; \
    tar -xjf boost.tar.bz2 --strip-components=1 boost_1_91_0/boost boost_1_91_0/LICENSE_1_0.txt; \
    rm boost.tar.bz2
RUN curl -fsSL --retry 5 --retry-all-errors -o IonMobilityBinning.cpp \
      "https://raw.githubusercontent.com/OpenMS/OpenMS/${OPENMS_COMMIT}/src/topp/IonMobilityBinning.cpp"; \
    echo "cb0e8fd7c70ed5980316958a5359a3331c391371e254d73bd4e53f93e1247a73  IonMobilityBinning.cpp" | sha256sum -c -
COPY docker/faims-ranges.patch .
RUN --network=none --mount=from=vendor,source=/sdk,target=/sdk \
    patch --batch --forward --fuzz=0 -p3 < faims-ranges.patch; \
    echo "b300efe443a754074c81aa6f1b54cdd640fb8d2e920178c8540ad1482ea5dbbb  IonMobilityBinning.cpp" | sha256sum -c -; \
    g++ -std=c++23 -O3 -DNDEBUG -fPIC -fopenmp -DWITH_OPENTIMS=1 -DWITH_THERMO_RAW=1 \
      -U__STDCPP_FLOAT16_T__ -U__STDCPP_FLOAT32_T__ -U__STDCPP_FLOAT64_T__ \
      -I/sdk -I/build IonMobilityBinning.cpp -o IonMobilityBinning -lOpenMS_CLI -lOpenMS -s
RUN curl -fsSL --retry 5 --retry-all-errors -o DigestorMotif.cpp \
      "https://raw.githubusercontent.com/OpenMS/OpenMS/${OPENMS_COMMIT}/src/topp/DigestorMotif.cpp"; \
    echo "e12525bc160f6629e17efae799645db681ab1b4ee8e4f99744441d2f4cba396b  DigestorMotif.cpp" | sha256sum -c -
COPY docker/digestor-motif.patch .
RUN --network=none --mount=from=vendor,source=/sdk,target=/sdk \
    echo "76e3fde1e9ec66f889fe201348bd7d171a7eea35a53623b84f50d531d604de79  digestor-motif.patch" | sha256sum -c -; \
    patch --batch --forward --fuzz=0 -p3 < digestor-motif.patch; \
    echo "43cb819bcb923729cddefe08be5089e64ee34a46b029945f91475df5ff7ed367  DigestorMotif.cpp" | sha256sum -c -; \
    g++ -std=c++23 -O3 -DNDEBUG -fPIC -fopenmp -DWITH_OPENTIMS=1 -DWITH_THERMO_RAW=1 \
      -U__STDCPP_FLOAT16_T__ -U__STDCPP_FLOAT32_T__ -U__STDCPP_FLOAT64_T__ \
      -I/sdk -I/build DigestorMotif.cpp -o DigestorMotif -lOpenMS_CLI -lOpenMS -s

FROM official
COPY --from=compiler /build/IonMobilityBinning /usr/bin/IonMobilityBinning
COPY --from=compiler /build/DigestorMotif /usr/bin/DigestorMotif
COPY --from=compiler /build/LICENSE_1_0.txt /usr/share/doc/openms-upstream/BOOST-LICENSE_1_0.txt
COPY docker/faims-ranges.patch docker/digestor-motif.patch /usr/share/doc/openms-upstream/
RUN IonMobilityBinning --help >/dev/null 2>&1; \
    DigestorMotif --help >/dev/null 2>&1; \
    printf '%s\n' 'rebuilt_command=IonMobilityBinning' 'boost_headers=1.91.0' \
      'patch=/usr/share/doc/openms-upstream/faims-ranges.patch' \
      'rebuilt_command=DigestorMotif' 'patch=/usr/share/doc/openms-upstream/digestor-motif.patch' \
      >> /usr/share/openms-taffish/source.txt
COPY docker/openms-gui docker/openms-smoke.sh docker/openms-raw /usr/local/bin/
COPY docker/rfb-probe.py docker/gui-test.py /usr/local/libexec/openms/
RUN mv /usr/local/bin/openms-smoke.sh /usr/local/bin/openms-smoke; \
    chmod 0755 /usr/local/bin/openms-{gui,smoke,raw} /usr/local/libexec/openms; \
    chmod 0644 /usr/local/libexec/openms/*.py; \
    openms-gui --help >/dev/null; openms-raw --help >/dev/null
EXPOSE 5801
WORKDIR /tmp
ENV TAFFISH_ENV=TAFFISH TAFFISH_NAME=openms
