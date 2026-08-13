# taf-openms

`taf-openms` packages [OpenMS](https://github.com/OpenMS/OpenMS), an open-source
platform for LC-MS/MS data processing, proteomics, metabolomics, targeted
analysis, quality control, and visualization.

## Package Identity

| Field | Value |
| --- | --- |
| name | `openms` |
| command | `taf-openms` |
| kind | `tool` |
| version | `3.5.0-r1` |
| container | `ghcr.io/taffish/openms:3.5.0-r1` |
| native platforms | `linux/amd64`, `linux/arm64` |
| app license | Apache-2.0 |
| upstream | OpenMS tag `release/3.5.0`, BSD-3-Clause |

The image uses OpenMS's checksum-verified Debian release assets for each native
architecture. It exposes the complete 152-command OpenMS package, its runtime
data and examples, the helper engines supplied by that package, and five
desktop applications through a browser-accessible noVNC session.

## Scope

The packaged command surface includes:

- file inspection and conversion: `OpenMSInfo`, `FileInfo`, `FileConverter`,
  `FileFilter`, `FileMerger`, and format-specific import/export tools;
- signal and feature processing: peak picking, filtering, calibration, feature
  finding/linking, alignment, normalization, and quantification;
- identification and inference: `SimpleSearchEngine`, `NucleicAcidSearchEngine`,
  `OpenPepXL`, `OpenNuXL`, FDR tools, protein inference, and search adapters;
- targeted/DIA analysis: the OpenSWATH command family, assay generation, MRM
  mapping, chromatogram extraction, and scoring;
- metabolomics, QC, RNA, cross-linking, and file-validation utilities;
- desktop applications: `TOPPView`, `TOPPAS`, `INIFileEditor`,
  `FLASHDeconvWizard`, and `SwathWizard`.

The app does not package the separately distributed pyOpenMS Python bindings,
instrument vendor software beyond the upstream-supplied ThermoRawFileParser,
reference databases, spectral libraries, production workflow definitions, or
licensed external search engines that OpenMS itself does not distribute.

## Installation

Install the current release from the TAFFISH Hub:

```sh
taf install openms
```

The installed command is `taf-openms`. Select a working container backend in
the usual TAFFISH way; the examples below use Docker where a host port must be
published for the noVNC desktop.

## Basic CLI Usage

The default command is `OpenMSInfo`:

```sh
taf-openms
taf-openms -- --help
```

Run any packaged OpenMS executable through automatic command mode:

```sh
taf-openms FileConverter --help
taf-openms PeakPickerHiRes --help
taf-openms OpenSwathWorkflow --help
```

For example, convert an mzML file to mzXML and inspect the result:

```sh
taf-openms FileConverter -in input.mzML -out output.mzXML
taf-openms FileInfo -in output.mzXML
```

OpenMS TOPP programs usually use single-dash options such as `-in`, `-out`,
`-threads`, and `-ini`; inspect the exact command's help before a production
run. Keep inputs and outputs below a path visible to the selected container
backend, normally the working directory.

## Command Mode

`src/main.taf` is intentionally thin: it selects the fixed container and runs
`OpenMSInfo` by default. A non-option first word selects an executable in the
container, so use the explicit OpenMS program name for all analysis commands:

```sh
taf-openms FileConverter -in input.mzML -out output.mzXML
```

`taf-openms --help` shows installed-app help. `taf-openms -- --help` passes an
option-leading argument to the default `OpenMSInfo` command. For a named tool,
prefer `taf-openms FileConverter --help` instead of relying on the separator.

Current TAFFISH automatic command mode reconstructs the container command as a
shell command line. Prefer values without whitespace. If a path, GUI password,
or other argument contains spaces, pass literal single quotes as part of that
argument so its boundary survives reconstruction:

```sh
taf-openms FileConverter \
  -in "'data/input spectrum.mzML'" \
  -out "'results/converted spectrum.mzXML'"
```

This exact literal-quote form is covered by the generated-wrapper regression;
ordinary shell quoting without the embedded quotes is insufficient in the
current TAFFISH command-mode implementation. Direct commands inside the image
use ordinary shell quoting.

## Desktop GUI Through noVNC

The `openms-gui` helper provides the main supported GUI path. Publish its
internal HTTP port only on loopback, start one of the supported applications,
then open the URL printed by the helper:

```sh
TAFFISH_DOCKER_RUN_ARGS="-p 127.0.0.1:5801:5801" \
  taf-openms openms-gui --app TOPPView
```

For different host and container ports, keep all three values aligned:

```sh
TAFFISH_DOCKER_RUN_ARGS="-p 127.0.0.1:8765:5801" \
  taf-openms openms-gui --app TOPPView --port 5801 --host-port 8765
```

Open a data file at startup by placing application arguments after `--`:

```sh
TAFFISH_DOCKER_RUN_ARGS="-p 127.0.0.1:5801:5801" \
  taf-openms openms-gui --app TOPPView -- sample.mzML
```

The helper supports `TOPPView`, `TOPPAS`, `INIFileEditor`,
`FLASHDeconvWizard`, and `SwathWizard`. Relevant options are `--port`,
`--host-port`, `--url-host`, `--geometry`, `--display`, `--vnc-port`,
`--startup-timeout`, and `--password`. If the host mapping differs, keep
`--port` equal to the container-side port and use `--host-port` only for the
URL shown to the user.

The raw desktop executables remain callable for environments that already
provide a compatible X display. `openms-gui` is the supported self-contained
container/browser path because it creates and supervises that display stack.
Use the installed `taf-openms` command for this long-running session. In the
current TAFFISH development runtime, `taf run ... openms-gui` buffers readiness
output and does not cleanly forward Ctrl-C; it is therefore not a supported GUI
launch form. This is a TAFFISH core boundary, not an `openms-gui` requirement.

For local validation from this source directory before installation, build the
real wrapper and use it with the same port contract as the installed command:

```sh
taf build
TAFFISH_CONTAINER_BACKEND=docker \
TAFFISH_DOCKER_RUN_ARGS="-p 127.0.0.1:8765:5801" \
  target/taf-openms-v3.5.0-r1 openms-gui \
    --app TOPPView --port 5801 --host-port 8765
```

If an earlier interrupted `taf run` left a container, identify the exact
published host port, for example with `docker ps --filter publish=8765`, then
stop its specific container ID after confirming no unsaved GUI work is needed.
Do not stop unrelated containers.

The session runs Xvfb, Openbox, a tracked D-Bus session, x11vnc, and noVNC in
one foreground lifecycle. Before starting those processes it immediately prints
a starting card containing the host URL, SSH command, Ctrl-C instruction, and
component-log directory. A separate ready marker appears only after the HTTP
endpoint and application are alive. Ctrl-C prints a stopping confirmation,
returns 130, and removes the session; TERM follows the same bounded cleanup and
returns 143. A five-second grace period prevents an unresponsive child from
making shutdown hang indefinitely.

noVNC has no TLS and password protection is off by default. Do not publish it
on `0.0.0.0` or a public interface. Use a loopback mapping, optionally add
`--password`, and use the printed SSH-tunnel pattern for a remote host. Treat
the VNC password only as transport access control, not as a substitute for TLS
or an authenticated reverse proxy. A password supplied on the command line may
be visible in shell history or process listings; do not reuse a sensitive
credential.

The desktop can expose sample names, absolute paths, spectrum identifiers, and
other project metadata. Treat the session as data-bearing and restrict access
according to the sensitivity of the loaded experiment.

For Podman, use the same mapping in `TAFFISH_PODMAN_RUN_ARGS`. Apptainer shares
the host network namespace and does not use Docker-style `-p`; use
`openms-gui --bind-address 127.0.0.1`, choose a free port permitted by the site,
and apply an SSH tunnel for remote access. The default `0.0.0.0` listen address
exists for Docker/Podman port forwarding and is not a safe Apptainer default.

## Inputs and Outputs

| Input family | Typical formats | Notes |
| --- | --- | --- |
| raw spectra | mzML, mzXML, mzData, MGF, DTA, MS2, vendor RAW | exact support depends on the selected program and converter |
| features and consensus maps | featureXML, consensusXML, EDTA, OMS | use matching OpenMS tools and schemas |
| identifications | idXML, mzIdentML, pepXML, protXML, mzTab | search-engine-specific conversions have their own constraints |
| sequences and assays | FASTA, TraML, PQP, TSV, MRM | databases and libraries are user-supplied |
| annotations and parameters | INI, CTD, OBO/CV data | packaged OpenMS CV/schema data are available at runtime |

Output names and overwrite behavior are controlled by each upstream program.
OpenMS may create mzML/mzXML, featureXML, consensusXML, idXML, mzTab, OMS,
PQP, TSV/CSV, images, reports, logs, or intermediate parameter files. Use a
dedicated host-visible output directory and retain the command plus INI files
needed to reproduce an analysis.

## Runtime Data and Hidden Dependencies

The image retains `/usr/share/OpenMS`, including controlled vocabularies,
schemas, chemistry data, examples, external-tool configurations, and official
third-party payloads. Runtime support includes:

- Qt 6/X11/OpenGL software rendering plus Xvfb, Openbox, D-Bus, x11vnc,
  noVNC, and websockify for the desktop applications;
- a Java runtime for MSGFPlus and Luciphor2 adapters;
- Mono plus the required `netstandard.dll` facade for ThermoRawFileParser;
- R and the `gplots` package for `MetaProSIP` and R-backed OpenMS paths;
- the official Comet, Sage, Percolator, MSGFPlus, Luciphor2, and
  ThermoRawFileParser payloads.

OpenMS's automatic update check is disabled so ordinary CLI and GUI startup do
not silently contact the network. Commands explicitly designed for remote
services or user-supplied URLs still need network access.

## Architecture-Specific and External Boundaries

- The official amd64 release additionally supplies MaRaCluster, SpectraST, and
  X!Tandem helper binaries. The official arm64 release does not. Their OpenMS
  adapter commands still exist on arm64 but require compatible user-provided
  executables via the adapter option.
- The official package contains MSFragger license/readme files but not an
  `MSFragger.jar`; `MSFraggerAdapter` requires a separately obtained, licensed
  jar. `NovorAdapter` similarly requires `novor.jar`.
- `MascotAdapterOnline` requires access and credentials for a Mascot server.
- `GenericWrapper` configurations may invoke user-supplied Hardklor,
  ProteinProphet/RefreshParser, ProteoWizard `msconvert`, `msgf2pin`,
  `tandem2pin`, MascotPercolator, mail, or custom scripts. Bundled `Rscript`,
  Java, and Percolator paths are available, but a configuration file does not
  imply every referenced executable or service is bundled.
- Some SwathWizard workflows use optional pyProphet or msproteomicstools
  programs. Supply compatible tools when choosing those paths.
- pyOpenMS is not installed. Use the upstream Python distribution when a Python
  API rather than TOPP executables is required.
- Thermo RAW conversion is available through the upstream parser but remains
  subject to vendor-format/platform limitations. Validate converted files.

The app declares native `linux/amd64` and `linux/arm64`. It has no GPU/device
requirement. Large LC-MS experiments can require substantial CPU, memory, and
temporary/output storage; the packaging smoke fixtures are not sizing guidance.

## Troubleshooting

- If OpenMS cannot see a file, run from its host directory and use paths below
  that mounted working tree rather than unrelated absolute host paths.
- If an adapter reports a missing executable, check the boundaries above and
  pass its explicit executable/jar parameter where supported.
- If the GUI URL does not load, confirm that the host-to-container port mapping
  matches `--port`, read the printed component logs, and keep the container
  session running in the foreground.
- If remote GUI access is needed, bind on the remote loopback interface and use
  SSH forwarding rather than exposing noVNC directly.
- For unsupported formats or scientific parameter questions, consult the
  selected TOPP tool's `--help` output and the upstream documentation.

## Reproducibility and Test Scope

This release binds upstream tag `release/3.5.0`, commit
`c49149d47d6fcc76d1271d87d3a7fad15d2219de`, and architecture-specific release
asset checksums. The official release binaries identify their build revision as
`c1370fb7f7c478574c9f48797e526ebca7736bee` on amd64 and
`bf3bc3faeb6286b7d3d39e1113e169528895d968` on arm64. These official assets
were built from different revisions around the tag, so the tag commit and the
architecture-specific binary identity are recorded and checked separately. The
image also records its Debian package inventory and source provenance. Upstream
license, authors, and README files are preserved.

Independent fresh-container smoke paths cover identity and dynamic libraries;
real mzML-to-mzXML conversion and inspection; Java, Mono, R, and bundled search
engine helpers; architecture-specific payload expectations; GUI/noVNC
starting-before-ready output, HTTP readiness, startup Ctrl-C, ready-state TERM
cleanup; and invalid helper arguments. These checks
validate packaging and minimal execution, not scientific correctness on a
production dataset or every parameter combination across 152 programs.
Browser visual QA additionally confirmed the real TOPPView window and a plotted
spectrum from an upstream mzML example, not merely the noVNC landing page.
GUI interaction QA opened `Layer` → `Save all data`, wrote a non-empty mzML with
a spaced filename, and validated the exported file as a one-spectrum dataset.
The installed-wrapper-equivalent target exposes the starting card before
readiness and is separately checked for Ctrl-C both during startup and after
readiness. Current development-mode `taf run` was audited and excluded from GUI
examples because it buffers child output until exit and its interrupt can leave
the container running; this core behavior cannot be repaired by a container
helper.

## License and Citation

TAFFISH app packaging is Apache-2.0. OpenMS remains BSD-3-Clause licensed, and
bundled third-party components retain their own upstream terms.

For scientific use, cite Pfeuffer J, Bielow C, Wein S, et al. (2024), *OpenMS 3
enables reproducible analysis of large-scale mass spectrometry data*, Nature
Methods 21, 365–367, DOI:
[10.1038/s41592-024-02197-7](https://doi.org/10.1038/s41592-024-02197-7).

- Source: <https://github.com/OpenMS/OpenMS>
- Documentation: <https://openms.readthedocs.io/en/latest/>
- Release: <https://github.com/OpenMS/OpenMS/releases/tag/release/3.5.0>
