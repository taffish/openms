#!/bin/bash
set -euo pipefail

usage='usage: openms-smoke {identity|core|adapters|raw|gui|gui-interrupt|errors}'
if [[ $# != 1 ]]; then echo "$usage" >&2; exit 2; fi
work=$(mktemp -d /tmp/openms-smoke-XXXXXXXX)
trap 'rm -rf -- "$work"' EXIT
cd "$work"
export HOME="$work"
third=/usr/share/OpenMS/THIRDPARTY

check() {
    local pattern=$1
    shift
    if ! "$@" >check.log 2>&1 || ! grep -iFq -- "$pattern" check.log; then
        cat check.log >&2
        return 1
    fi
}

reject() {
    local status=0
    "$@" >negative.log 2>&1 || status=$?
    if [[ $status != 2 ]] || ! grep -q 'error:' negative.log; then
        cat negative.log >&2
        return 1
    fi
}

case "$1" in
    identity|buildtime)
        OpenMSInfo >info.txt 2>&1
        grep -E 'Version[[:space:]]*:[[:space:]]*3\.6\.0([[:space:]]|$)' info.txt
        grep -E 'Git sha1[[:space:]]*:[[:space:]]*5d5cbff' info.txt
        grep -Fx 'upstream_commit=5d5cbff4053b281763a1a79bf69e81c27967cfdf' /usr/share/openms-taffish/source.txt
        test -s /usr/share/OpenMS/CV/psi-ms.obo
        test -s /usr/share/doc/openms-upstream/LICENSE
        test "$OPENMS_DISABLE_UPDATE_CHECK" = ON
        ldd /usr/bin/OpenMSInfo >libs
        if grep 'not found' libs; then exit 1; fi
        check 'FileConverter' FileConverter --help
        check 'noVNC' openms-gui --help
        ;;
    core)
        cp /usr/share/OpenMS/examples/peakpicker_tutorial_1.mzML 'sample input.mzML'
        FileConverter -in 'sample input.mzML' -out 'converted output.mzXML'
        test -s 'converted output.mzXML'
        PeakPickerHiRes -in 'sample input.mzML' -out picked.mzML
        for f in 'converted output.mzXML' picked.mzML; do
            FileInfo -in "$f" >file-info 2>&1
            grep -E '^Number of spectra: 1[[:space:]]*$' file-info
            grep -E '^Total number of peaks: [1-9][0-9]*' file-info
        done
        OpenMSDatabasesInfo -enzymes_out enzymes.tsv -mods_out mods.tsv
        test -s enzymes.tsv
        test -s mods.tsv
        # Exercise the FAIMS output container with a synthetic CV on one scan.
        python3 -I - <<'PY'
import xml.etree.ElementTree as et
ns = "http://psi.hupo.org/ms/mzml"
et.register_namespace("", ns)
tree = et.parse("sample input.mzML")
scan = tree.find(".//{*}scan")
et.SubElement(scan, "{%s}cvParam" % ns, cvRef="MS", accession="MS:1001581",
              name="FAIMS compensation voltage", value="-65", unitCvRef="UO",
              unitName="volt", unitAccession="UO:0000218")
tree.write("mobility.mzML", encoding="utf-8", xml_declaration=True)
PY
        IonMobilityBinning -in mobility.mzML -out split
        FileInfo -in split_part1of1_-65--65.mzML >mobility-info 2>&1
        grep -E '^Number of spectra: 1[[:space:]]*$' mobility-info
        grep -E '^Total number of peaks: [1-9][0-9]*' mobility-info
        # The native command requires .idXML but writes tab-separated text.
        printf '>first description\nMAAAAAA\n>second description\nMGGGGGG\n' > ids.fasta
        DigestorMotif -in ids.fasta -out ids.idXML
        awk -F '\t' '
            NR == 1 && $2 == "ProteinID" { header = 1 }
            $1 ~ /^[0-9]+$/ && NF >= 35 {
                ++rows
                if ($2 == ">first" && $4 == "MAAAAAA") ++first
                if ($2 == ">second" && $4 == "MGGGGGG") ++second
            }
            END { exit !(header && rows == 2 && first == 1 && second == 1) }
        ' ids.idXML
        ;;
    adapters)
        check 'version' java -version
        check 'R version' R --version
        Rscript -e 'stopifnot(requireNamespace("gplots", quietly=TRUE))'
        check 'Usage:' "$third/Sage/sage" --help
        check 'Percolator' "$third/Percolator/percolator" --help
        check 'Created:' "$third/Comet/comet.exe" -p
        test -s comet.params.new
        check 'MS-GF+' java -jar "$third/MSGFPlus/MSGFPlus.jar"
        check 'luciphor2' java -jar "$third/LuciPHOr2/luciphor2.jar"
        if [[ $(dpkg --print-architecture) = amd64 ]]; then
            test -x "$third/MaRaCluster/maracluster"
        fi
        ;;
    raw)
        check 'Microsoft.NETCore.App 10.0.16' dotnet --list-runtimes
        check 'Mono' mono --version
        test -s /usr/lib/mono/4.5/Facades/netstandard.dll
        test ! -e "$third/ThermoRawFileParser"
        test ! -e /usr/share/OpenMS/openms_thermo_bridge
        check 'read-only' openms-raw --help
        for reader in inprocess external; do
            reject openms-raw --reader "$reader" --root "$work" --check
            grep -q 'read-only' negative.log
            reject openms-raw --reader "$reader" --root "$work/absent" --check
        done
        ;;
    gui|gui-interrupt)
        mode=session
        if [[ $1 = gui-interrupt ]]; then mode=early; fi
        python3 -I /usr/local/libexec/openms/gui-test.py "$mode" "$work"
        ;;
    errors)
        reject openms-gui --app NotAnOpenMSApp
        reject openms-gui --geometry invalid
        reject openms-gui --port 0
        reject openms-gui --port 65536
        reject openms-gui --bind-address ''
        if FileInfo -in missing.mzML >missing.log 2>&1; then exit 1; fi
        grep -Fiq 'missing.mzML' missing.log
        ;;
    *) echo "$usage" >&2; exit 2 ;;
esac
echo "openms-smoke $1: PASS"
