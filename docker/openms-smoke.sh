#!/bin/sh
set -eu

mode="${1:-}"

identity() {
    command -v OpenMSInfo >/dev/null
    command -v FileConverter >/dev/null
    command -v TOPPView >/dev/null
    command -v openms-gui >/dev/null
    command -v dbus-run-session >/dev/null
    command -v dbus-daemon >/dev/null
    command -v timeout >/dev/null
    case "$(dpkg --print-architecture)" in
        amd64)
            binary_short=c1370fb
            binary_revision=c1370fb7f7c478574c9f48797e526ebca7736bee
            ;;
        arm64)
            binary_short=bf3bc3f
            binary_revision=bf3bc3faeb6286b7d3d39e1113e169528895d968
            ;;
        *) echo "unsupported architecture" >&2; return 1 ;;
    esac
    info="$(OpenMSInfo 2>&1)"
    printf '%s\n' "$info" | grep -F 'Version      : 3.5.0' >/dev/null
    printf '%s\n' "$info" | grep -F "Git sha1     : $binary_short" >/dev/null
    FileConverter --help 2>&1 | grep -F 'FileConverter' >/dev/null
    openms-gui --help | grep -F 'OpenMS desktop application through noVNC' >/dev/null
    test "${OPENMS_DISABLE_UPDATE_CHECK:-}" = ON
    test -s /usr/share/OpenMS/CV/psi-ms.obo
    test -s /usr/share/doc/openms-upstream/LICENSE
    grep -Fx 'upstream_commit=c49149d47d6fcc76d1271d87d3a7fad15d2219de' \
      /usr/share/openms-taffish/source.txt >/dev/null
    grep -Fx "binary_revision=$binary_revision" \
      /usr/share/openms-taffish/source.txt >/dev/null
    ! ldd /usr/bin/OpenMSInfo | grep -F 'not found'
}

core() {
    tmp="/tmp/taf-openms-core-$$"
    trap 'rm -rf "$tmp"' 0 1 2 3
    mkdir -p "$tmp"
    cp /usr/share/OpenMS/examples/peakpicker_tutorial_1.mzML "$tmp/input.mzML"
    FileConverter -in "$tmp/input.mzML" -out "$tmp/output.mzXML" \
      >"$tmp/converter.log" 2>&1
    test -s "$tmp/output.mzXML"
    FileInfo -in "$tmp/output.mzXML" >"$tmp/info.txt" 2>&1
    grep -F 'File name:' "$tmp/info.txt" >/dev/null
    grep -F 'Number of spectra: 1' "$tmp/info.txt" >/dev/null
}

adapters() {
    tmp="/tmp/taf-openms-adapters-$$"
    trap 'rm -rf "$tmp"' 0 1 2 3
    mkdir -p "$tmp"
    command -v java >/dev/null
    command -v mono >/dev/null
    command -v R >/dev/null
    command -v Rscript >/dev/null
    java -version 2>&1 | grep -F 'version' >/dev/null
    R --version | grep -F 'R version' >/dev/null
    Rscript -e 'stopifnot(requireNamespace("gplots", quietly = TRUE))'
    sage_path=/usr/share/OpenMS/THIRDPARTY/Sage/sage
    comet_path=/usr/share/OpenMS/THIRDPARTY/Comet/comet.exe
    percolator_path=/usr/share/OpenMS/THIRDPARTY/Percolator/percolator
    msgf_path=/usr/share/OpenMS/THIRDPARTY/MSGFPlus/MSGFPlus.jar
    luciphor_path=/usr/share/OpenMS/THIRDPARTY/LuciPHOr2/luciphor2.jar
    thermo_path=/usr/share/OpenMS/THIRDPARTY/ThermoRawFileParser/ThermoRawFileParser.exe
    "$sage_path" --help 2>&1 | grep -F 'Usage:' >/dev/null
    "$percolator_path" --help 2>&1 | grep -i -F 'percolator' >/dev/null
    (cd "$tmp" && "$comet_path" -p >comet.log 2>&1)
    test -s "$tmp/comet.params.new"
    grep -F 'Created:' "$tmp/comet.log" >/dev/null
    java -jar "$msgf_path" 2>&1 | grep -F 'MS-GF+' >/dev/null
    java -jar "$luciphor_path" 2>&1 | grep -F 'Version: 1.2014Oct10' >/dev/null
    if [ "$(dpkg --print-architecture)" = amd64 ]; then
        # Mono's amd64 JIT aborts under Docker Desktop's arm64 emulation.
        # The interpreter validates the assembly without weakening native builds.
        mono --interp "$thermo_path" --version | grep -Fx '1.4.4' >/dev/null
        test -x /usr/share/OpenMS/THIRDPARTY/MaRaCluster/maracluster
        test -x /usr/share/OpenMS/THIRDPARTY/SpectraST/spectrast
        test -x /usr/share/OpenMS/THIRDPARTY/XTandem/tandem.exe
    else
        mono "$thermo_path" --version | grep -Fx '1.4.4' >/dev/null
        test ! -e /usr/share/OpenMS/THIRDPARTY/MaRaCluster/maracluster
        test ! -e /usr/share/OpenMS/THIRDPARTY/SpectraST/spectrast
        test ! -e /usr/share/OpenMS/THIRDPARTY/XTandem/tandem.exe
    fi
}

gui() {
    tmp="/tmp/taf-openms-gui-$$"
    mkdir -p "$tmp"
    pid=
    trap 'test -z "$pid" || kill "$pid" 2>/dev/null || true; rm -rf "$tmp"' 0 1 2 3
    openms-gui --app TOPPView --bind-address 127.0.0.1 \
      --geometry 800x600 --startup-timeout 45 \
      >"$tmp/session.log" 2>&1 &
    pid=$!
    i=0
    until grep -F 'OpenMS TOPPView GUI is starting.' "$tmp/session.log" >/dev/null; do
        kill -0 "$pid" 2>/dev/null || {
            cat "$tmp/session.log" >&2
            exit 1
        }
        i=$((i + 1))
        [ "$i" -lt 3 ] || {
            echo 'OpenMS GUI starting marker was not visible within 3 seconds' >&2
            cat "$tmp/session.log" >&2
            exit 1
        }
        sleep 1
    done
    grep -F 'Open this URL after mapping the container port to the host:' \
      "$tmp/session.log" >/dev/null
    grep -F 'ssh -N -L 5801:127.0.0.1:5801 user@server' \
      "$tmp/session.log" >/dev/null
    grep -F 'Press Ctrl-C to stop this GUI session.' "$tmp/session.log" >/dev/null
    grep -F 'Internal session logs:' "$tmp/session.log" >/dev/null
    i=0
    until curl -fsS http://127.0.0.1:5801/vnc.html >/dev/null 2>&1 \
      && grep -F 'OpenMS TOPPView GUI is ready.' "$tmp/session.log" >/dev/null; do
        kill -0 "$pid" 2>/dev/null || {
            cat "$tmp/session.log" >&2
            exit 1
        }
        i=$((i + 1))
        [ "$i" -lt 60 ] || {
            cat "$tmp/session.log" >&2
            exit 1
        }
        sleep 1
    done
    grep -F 'http://127.0.0.1:5801/vnc.html?autoconnect=1&resize=scale' \
      "$tmp/session.log" >/dev/null
    starting_line="$(grep -n -m 1 -F 'OpenMS TOPPView GUI is starting.' \
      "$tmp/session.log" | cut -d: -f1)"
    ready_line="$(grep -n -m 1 -F 'OpenMS TOPPView GUI is ready.' \
      "$tmp/session.log" | cut -d: -f1)"
    [ "$starting_line" -lt "$ready_line" ]
    kill -TERM "$pid"
    status=0
    wait "$pid" || status=$?
    pid=
    test "$status" -eq 143
    grep -F 'Stopping OpenMS TOPPView GUI (TERM).' "$tmp/session.log" >/dev/null
    test ! -S /tmp/.X11-unix/X1
}

gui_interrupt() {
    tmp="/tmp/taf-openms-gui-interrupt-$$"
    trap 'rm -rf "$tmp"' 0 1 2 3
    mkdir -p "$tmp/bin"
    cat >"$tmp/bin/curl" <<'EOF'
#!/bin/sh
sleep 30
exit 1
EOF
    chmod 0755 "$tmp/bin/curl"
    status=0
    PATH="$tmp/bin:$PATH" timeout --preserve-status --signal=INT --kill-after=5 2 \
      openms-gui --app TOPPView --bind-address 127.0.0.1 \
        --port 5819 --vnc-port 5919 --display :19 --geometry 800x600 \
        --startup-timeout 45 >"$tmp/session.log" 2>&1 || status=$?
    test "$status" -eq 130
    grep -F 'OpenMS TOPPView GUI is starting.' "$tmp/session.log" >/dev/null
    ! grep -F 'OpenMS TOPPView GUI is ready.' "$tmp/session.log" >/dev/null
    grep -F 'Stopping OpenMS TOPPView GUI (Ctrl-C).' "$tmp/session.log" >/dev/null
    test ! -S /tmp/.X11-unix/X19
}

errors() {
    tmp="/tmp/taf-openms-errors-$$"
    trap 'rm -rf "$tmp"' 0 1 2 3
    mkdir -p "$tmp"
    status=0
    openms-gui --app NotAnOpenMSApp >"$tmp/app.log" 2>&1 || status=$?
    test "$status" -eq 2
    grep -F 'unsupported --app' "$tmp/app.log" >/dev/null
    status=0
    openms-gui --geometry invalid >"$tmp/geometry.log" 2>&1 || status=$?
    test "$status" -eq 2
    grep -F 'must look like 1280x800' "$tmp/geometry.log" >/dev/null
    status=0
    openms-gui --port 0 >"$tmp/port-zero.log" 2>&1 || status=$?
    test "$status" -eq 2
    grep -F -- '--port must be a positive integer' "$tmp/port-zero.log" >/dev/null
    status=0
    openms-gui --port 65536 >"$tmp/port-range.log" 2>&1 || status=$?
    test "$status" -eq 2
    grep -F -- '--port must be at most 65535' "$tmp/port-range.log" >/dev/null
    status=0
    openms-gui --bind-address '' >"$tmp/bind.log" 2>&1 || status=$?
    test "$status" -eq 2
    grep -F -- 'missing value for --bind-address' "$tmp/bind.log" >/dev/null
}

case "$mode" in
    buildtime|identity) identity ;;
    core) core ;;
    adapters) adapters ;;
    gui) gui ;;
    gui-interrupt) gui_interrupt ;;
    errors) errors ;;
    *) echo "usage: openms-smoke {buildtime|identity|core|adapters|gui|gui-interrupt|errors}" >&2; exit 2 ;;
esac
