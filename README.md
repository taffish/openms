# OpenMS

OpenMS inspects and converts mass spectra, picks peaks and displays spectra in a browser desktop.

OpenMS is developed by the [OpenMS project](https://www.openms.org/). [TAFFISH](https://taffish.com) maintains this package and its container images.

> If you find TAFFISH useful in your research, please [cite our paper](https://doi.org/10.1093/bioinformatics/btag825).

**TAFFISH Tool** · `openms` · `3.6.0-r1`

📖 **Usage guide** — See how to install and use this version on [TAFFISH Hub](https://taffish.github.io/en/apps/openms/3.6.0-r1/).\
📦 **Container images** — Available on [Docker Hub](https://hub.docker.com/r/taffish/openms) and [GHCR](https://github.com/taffish/openms/pkgs/container/openms).

**[Installation](#installation) · [Data and Databases](#data-and-databases) · [Quick Start](#quick-start) · [Usage](#usage) · [Graphical Interface](#graphical-interface) · [Inputs and Outputs](#inputs-and-outputs) · [Citation](#license-and-citation)**

## What's Included

OpenMS 3.6.0 starts with `OpenMSInfo`. Select a TOPP program or open the graphical desktop.

- `FileInfo` inspects spectra and `FileConverter` converts formats. `openms-raw` requires a separately supplied Thermo RAW reader. Use fresh output names because `FileInfo` can truncate a report even on input errors.
- Processing tools include `PeakPickerHiRes`, `IonMobilityBinning` and `FLASHDeconv` for peak picking, mobility bins and deconvolution. `OpenSwathWorkflow` runs targeted analysis.
- `openms-gui` provides browser access to `TOPPView` for data, `TOPPAS` for workflows and `INIFileEditor` for settings. Keep the session private. The FLASHDeconv and SWATH wizards are absent in this release.

Bundled search tools include Comet, Sage and MS-GF+. Percolator and LuciPHOr2 are also included. MaRaCluster is available only in the amd64 image. The MSFragger, Novor and SpectraST adapters need separate engines. The X! Tandem adapter alone does not establish engine availability. The online Mascot adapter needs an external server. Supply project libraries separately.

## Installation

New to TAFFISH? [Install TAFFISH](https://github.com/taffish/taffish-docs/blob/main/en/quick-start.en.md#install-taffish) and prepare a supported container backend first.

Container platforms: `linux/amd64`, `linux/arm64`.

```sh
taf update
taf install openms 3.6.0-r1
```

## Data and Databases

<details>
<summary>Resources, Databases, and Platform</summary>

The native Linux amd64 and arm64 images use the corresponding
[official Debian assets](https://github.com/OpenMS/OpenMS/releases/tag/v3.6.0)
from commit `5d5cbff4053b281763a1a79bf69e81c27967cfdf`.
The build verifies the package hash, version and architecture. Runtime
data are at `/usr/share/OpenMS` (`OPENMS_DATA_PATH`). Source, dependency
and runtime information is under `/usr/share/openms-taffish`.
The wrapper does not download a database or fetch a reader at launch.
The image sets `OPENMS_DISABLE_UPDATE_CHECK=ON`. This is not a firewall
for other executables or user-defined workflows.

The built-in tables do not replace a project database. For a private or
site-provided library, pin its version, keep it separate from results and
give readers only the required access. Use a real absolute host directory
without spaces, commas or colons in mount options. The following are
**alternatives**, for a directory containing `project.mzML`:

```sh
library=/absolute/path/to/project/v1
TAFFISH_CONTAINER_BACKEND=docker TAFFISH_DOCKER_RUN_ARGS="-v $library:/project:ro" \
  taf-openms FileInfo -in /project/project.mzML
TAFFISH_CONTAINER_BACKEND=podman TAFFISH_PODMAN_RUN_ARGS="-v $library:/project:ro" \
  taf-openms FileInfo -in /project/project.mzML
TAFFISH_CONTAINER_BACKEND=apptainer TAFFISH_APPTAINER_RUN_ARGS="--bind $library:/project:ro" \
  taf-openms FileInfo -in /project/project.mzML
```

The read-only example is for **reading**, not indexing or database updates.
Copy a library to private writable storage when a program writes beside
its input. Keep each run in its own directory:

- MS-GF+ can create index and lock files next to the FASTA. OpenNuXL
  can add a CSV next to the run and several tables or files beside its
  requested output. Sage can write fixed names such as `results.json`
  and `results.sage.tsv` in the working directory.
- Work on a disposable **copy** of an OSW file. Scoring and inference
  can update in place without `-out`. Even export or failed inference
  can modify the input database. Check for the required score tables,
  especially `SCORE_MS2`, before inference or export.
- For `SequenceCoverageCalculator`, specify `-out coverage.idXML`.
  Omitting it can print a coverage table but fail to write identifications.
  A table on screen does not mean the command succeeded.
- `PeptideIndexer` can write an idXML and still report failure. Check the
  exit status and unmatched entries before using the file. Likewise, a
  well-formed mzML or mzTab can have no spectra or no matches.
- Keep a fresh output stem for `MaRaClusterAdapter` on amd64. Besides
  `combined.mzML`, it can leave parts such as `combined.part1.mzML`.
  Check input and output paths in a project INI before loading it.
- `MassCalculator -format table` and both `MetaProSIP` reports use tabs
  even when the filename ends in `.csv`. Inspect the header before import.
- `SemanticValidator` checks term names, types and units against the
  mapping. Warnings can mean failure. When using `-cv`, supply the full
  set of vocabularies needed by the mapping, including dependent units;
  an explicit list replaces the defaults.

#### Optional Thermo RAW

If mzML is available, skip this section. Otherwise first check the
[reader terms](https://github.com/thermofisherlsms/RawFileReader/blob/80963674b5c10e58236da63023ad6fa0264bbb00/License.doc)
and [OpenMS vendor format guidance](https://openms.readthedocs.io/en/latest/getting-started/vendor-formats.html).
Use only software you are authorized to run on the actual host. Access to
a download, a successful hash check or use of this helper does not grant
permission to share or redistribute it. Do not place readers in the app,
container image, public archives or a shared directory by default.

For an authorized local copy, choose the exact OpenMS 3.6.0 Debian
package for the **container architecture**, not the host desktop OS:

| Architecture | Release asset | SHA-256 |
| --- | --- | --- |
| amd64 | `OpenMS-3.6.0-Debian-Linux-x86_64.deb` | `e6ef155600648d6e59dab3969035e9bad80acf9bfa2d10c59d89d65e922c55c8` |
| arm64 | `OpenMS-3.6.0-Debian-Linux-aarch64.deb` | `1cb3e3c279f3a78a82c1959b9792890b8b5b60a42450e679dcdb5183a20d0068` |

Verify the hash first. On a machine with `dpkg-deb`, extract privately into a
new directory outside the working tree, e.g. `dpkg-deb -x "$package" "$private"`.
Here `package` is the verified asset path and `private` is a new, access-controlled,
versioned directory. Do not install the package system-wide for this step.

```sh
reader="$private/usr/share/OpenMS/openms_thermo_bridge/managed"
mode=inprocess
# Alternative: select BOTH of the following instead:
# reader="$private/usr/share/OpenMS/THIRDPARTY/ThermoRawFileParser"
# mode=external
```

Keep the complete physical directory unchanged. In the following examples
`$reader` is absolute, the working directory contains `sample.raw`, and
`sample.mzML` must not already exist. Choose **one** backend and keep its
mount active for both commands:

```sh
TAFFISH_CONTAINER_BACKEND=docker TAFFISH_DOCKER_RUN_ARGS="-v $reader:/reader:ro" \
  taf-openms openms-raw --reader "$mode" --root /reader --check &&
TAFFISH_CONTAINER_BACKEND=docker TAFFISH_DOCKER_RUN_ARGS="-v $reader:/reader:ro" \
  taf-openms openms-raw --reader "$mode" --root /reader --input sample.raw --output sample.mzML
```

```sh
TAFFISH_CONTAINER_BACKEND=podman TAFFISH_PODMAN_RUN_ARGS="-v $reader:/reader:ro" \
  taf-openms openms-raw --reader "$mode" --root /reader --check &&
TAFFISH_CONTAINER_BACKEND=podman TAFFISH_PODMAN_RUN_ARGS="-v $reader:/reader:ro" \
  taf-openms openms-raw --reader "$mode" --root /reader --input sample.raw --output sample.mzML
```

```sh
TAFFISH_CONTAINER_BACKEND=apptainer TAFFISH_APPTAINER_RUN_ARGS="--bind $reader:/reader:ro" \
  taf-openms openms-raw --reader "$mode" --root /reader --check &&
TAFFISH_CONTAINER_BACKEND=apptainer TAFFISH_APPTAINER_RUN_ARGS="--bind $reader:/reader:ro" \
  taf-openms openms-raw --reader "$mode" --root /reader --input sample.raw --output sample.mzML
```

The helper checks the entire relative file and SHA-256 inventory (12 files
for the managed bridge, 48 for the external parser, with a platform-specific
parser digest) on every invocation. It rejects writable mounts, symlinks
and missing or modified files. Use a trusted, stable copy; do not change
it while a conversion is running. A failed check does not fetch or fix
anything. Re-extract a verified copy into a new directory. If conversion
is interrupted, inspect the partial output and choose a new name.

`inprocess` sets `OPENMS_THERMO_MANAGED_DIR` for FileConverter.
`external` points its external reader at `ThermoRawFileParser.exe`
and `/usr/bin/mono`. Neither falls back silently to the other.
`--include-noise` and `--no-peak-picking` pass options to the converter,
not to `--check`. Record the reader and options with the data: metadata,
arrays and chromatograms can differ across readers; one is not a
byte-for-byte reference for the other.

</details>

## Quick Start

Start in a writable directory where `demo.mzXML` does not exist. The input mzML spectrum comes with OpenMS.

```sh
taf-openms-v3.6.0-r1 FileConverter -in /usr/share/OpenMS/examples/peakpicker_tutorial_1.mzML -out demo.mzXML
taf-openms-v3.6.0-r1 FileInfo -in demo.mzXML
```

Check the `FileInfo` summary in the terminal to confirm that OpenMS can read the newly converted `demo.mzXML`.

## Usage

Use `FileInfo` to inspect spectra or `FileConverter` to write them in another supported format.

Start in a writable directory containing your input. Use a fresh output name.

```sh
taf-openms
taf-openms -- --help
taf-openms FileInfo -in sample.mzML
taf-openms FileInfo -in sample.mzML -out report.txt -out_tsv report.tsv
taf-openms FileInfo -v -in sample.mzML
taf-openms FileInfo -i -in indexed.mzML
taf-openms FileInfo -write_ini settings.ini
taf-openms INIFileEditor -print settings.ini
taf-openms FileConverter -in sample.mzML -out converted.mzXML
taf-openms PeakPickerHiRes -in profile.mzML -out picked.mzML
taf-openms OpenMSDatabasesInfo -enzymes_out enzymes.tsv -mods_out mods.tsv
taf-openms FileConverter --helphelp
```

For a self-contained example with the packaged profile spectrum:

```sh
taf-openms FileConverter -in /usr/share/OpenMS/examples/peakpicker_tutorial_1.mzML -out demo.mzXML
taf-openms FileInfo -in demo.mzXML
```

### Command Mode

With no arguments you get OpenMSInfo. A non-option command selects that
executable instead. `taf-openms --help`, `--version` and `--compile` are
wrapper controls; use `taf-openms -- --help` to reach OpenMSInfo.
An argument containing a space needs preserved inner quotes in this wrapper:

```sh
taf-openms FileInfo -in "'my run.mzML'"
```

Use simple, trusted paths. This example is not a general escaping scheme
for shell syntax or embedded quotes.

### Backend Usage and Capability Matrix

| Capability | Docker | Podman | Apptainer | Boundary |
| --- | --- | --- | --- | --- |
| CLI and tables | Same commands | Same commands | Same commands | Local inputs and writable output |
| Optional reader | `-v` with `:ro` | `-v` with `:ro` | `--bind` with `:ro` | One trusted reader per invocation |
| Browser desktop | Publish only host loopback | Publish only host loopback | Bind loopback directly | Not for untrusted networks |

Docker and Podman already use an init process through the wrapper.
For rootless Podman on Linux choose a supported forwarding network
(e.g. `--network=slirp4netns` if installed) when the default cannot
publish to loopback. Sites must allow the mounts and networking requested
below. With Podman Machine, host directories must also be shared with the VM.

### TAFFISH help

```sh
taf-openms-v3.6.0-r1 --help
```

See [this release on TAFFISH Hub](https://taffish.github.io/en/apps/openms/3.6.0-r1/) for the original help and, where available, structured guides, parameters and command previews.

## Graphical Interface

Use `openms-gui` with TOPPView and a loopback port mapping. After `openms-gui: ready`, open the printed URL and save work to a mounted path before pressing Ctrl-C.

### Browser Desktop

Run one of these commands from the directory containing `sample.mzML`:

```sh
TAFFISH_CONTAINER_BACKEND=docker \
TAFFISH_DOCKER_RUN_ARGS="-p 127.0.0.1:8765:5801" \
  taf-openms openms-gui --app TOPPView --host-port 8765 -- sample.mzML
```

```sh
TAFFISH_CONTAINER_BACKEND=podman \
TAFFISH_PODMAN_RUN_ARGS="-p 127.0.0.1:8765:5801" \
  taf-openms openms-gui --app TOPPView --host-port 8765 -- sample.mzML
```

```sh
TAFFISH_CONTAINER_BACKEND=apptainer \
  taf-openms openms-gui --bind-address 127.0.0.1 --port 8765 -- sample.mzML
```

Wait for `openms-gui: ready` before opening
[the local desktop](http://127.0.0.1:8765/vnc.html?autoconnect=1&resize=scale).
For a remote host, first run the following on your workstation and leave it open:

```sh
ssh -N -L 8765:127.0.0.1:8765 user@server
```

The default is **no password and no TLS**. The desktop can read and write
mounted files. Use only a trusted host and isolated working directory.
Do not expose HTTP or VNC to the public network. Other users on a shared
host may also reach its loopback ports. SSH protects the tunnel, not the
HTTP endpoints. Optional `--password` is legacy VNC authentication (1–8
printable non-space ASCII characters, visible in process arguments);
it adds no TLS. Never reuse a real account password. `--no-password`
selects the default explicitly.

- Omit `-- sample.mzML` to start blank. To open a different file,
  keep the same network settings and change the application and the
  argument after the literal `--`. For example, with the Docker or Podman
  mapping above use `openms-gui --app TOPPAS --host-port 8765 -- workflow.toppas`
  for a trusted workflow, or `openms-gui --app INIFileEditor --host-port 8765 -- settings.ini`
  for the settings exported by FileInfo. Wait for the document itself to
  appear. A ready message confirms the service, not a successful file load.
- `--port` controls the HTTP listener (default 5801). `--host-port` and
  `--url-host` change the printed address only. `--bind-address` defaults
  to 0.0.0.0 **inside** the network namespace. Use 127.0.0.1 with native
  Apptainer. When running multiple sessions change host ports and, if
  sharing the network or temporary directory, use distinct `--display`
  (default :1), `--vnc-port` (loopback, default 5901) and HTTP ports.
- Desktop size defaults to 1440x900. Set `--geometry` between 1200x768
  and 3840x2160. Browser scaling preserves proportions; black margins
  can be normal. Collapse the noVNC sidebar for more room.
- To keep a spectrum in TOPPView, choose **Layer → Save all data** and
  enter an absolute path under your mounted working directory. Use
  **File → Open file** to reopen it. The default dialog can point into
  the installation. Keep workflow files, settings and exports outside
  the private desktop home.
- Save before Ctrl-C in the launch terminal. Closing a browser tab is
  not a stop command. Close the SSH tunnel separately. The helper
  supervises its desktop and supporting processes; a setup failure or
  failed cleanup reports an error. Watch the terminal for the private
  log path; logs in ephemeral containers need not survive removal.

## Inputs and Outputs

### Inputs

| Input | Use | Notes |
| --- | --- | --- |
| Spectrum file | FileInfo, FileConverter or TOPPView | Match extensions and formats to the selected tool. |
| Profile mzML | PeakPickerHiRes | Do not treat already centroided data as profile input. |
| Local FASTA, spectral library or INI | Project-specific tools | Provide explicit paths, record versions and check rights. |
| Thermo RAW | Optional conversion | Needs one authorized external directory, detailed below. |

### Output Notes

FileInfo writes a summary to the terminal by default. **Even a failed
`FileInfo -out` with a missing input can truncate a previous report.**
Use new destinations for both the text report and the optional flat TSV.
Adding `-out_tsv` alone keeps the main summary on the terminal.

With `FileInfo -v`, read the schema check and, for mzML, the semantic check.
An mzXML schema error can appear as `Failed - errors are listed above!`
even with exit code 0. Neither a readable summary nor an aborted check
establishes validity. Use `-i` to check an mzML index separately. A valid
unindexed file can fail the index check.

FileConverter writes the requested format, not every
format pair is supported, and conversion need not preserve all metadata.
PeakPickerHiRes produces centroided output. OpenMSDatabasesInfo writes
the two requested text tables. Supply two distinct, fresh names: the enzyme
table can already exist when the missing modification output is reported.
For `FLASHDeconv`, a successful run without features may omit the feature
TSV. Use `-keep_empty_out` to retain it; a header is not a feature row.

With `OpenSwathMzMLFileCacher`, reserve both the requested output path and
the same path with `.cached` appended. Keep the two files together.
For `FuzzyDiff`, use two different paths. A nonzero status can mean an
invalid comparison as well as different file contents. Read the diagnostic.

For TOPP tools with `-threads`, set a positive number within your CPU
allocation. The default is one. Zero requests all detected cores; this
version also treats negative counts that way.

For `ParquetConverter`, keep the entire output directory together.
When converting back, pass the directory rather than one of its tables.

The GUI saves files on the machine hosting
the container, not in your browser's Downloads directory.

#### Ion mobility and FAIMS

```sh
taf-openms IonMobilityBinning -in frames.mzML -out bins -bins 5
taf-openms IonMobilityBinning -in faims.mzML -out split
```

Use a new **prefix** in a writable directory. Check all matching files
before running: a name such as `split_part1of1_-65--65.mzML` is derived
from the prefix and voltage, not an additional input. Ordinary frames use
five bins by default. FAIMS compensation voltages in the input select a
different mode automatically: expect one numbered file per distinct voltage
in ascending order. Setting `-bins` does not select or control that mode.

**Packaging patch:** the original 3.6.0 command can exit with status 139
when writing FAIMS ranges. We rebuild this command from the
[release source](https://github.com/OpenMS/OpenMS/blob/5d5cbff4053b281763a1a79bf69e81c27967cfdf/src/topp/IonMobilityBinning.cpp)
using the same architecture's release headers and libraries and Boost
1.91.0 headers. The [one-line change](docker/faims-ranges.patch) allocates
one range per already computed group before assigning its bounds. It
does not change grouping, merging, binning or filenames. The image keeps
the patch and Boost license in `/usr/share/doc/openms-upstream/`.

#### DigestorMotif output

```sh
taf-openms DigestorMotif -in records.fasta -out table.idXML
```

Use a fresh output path. Despite the required `.idXML` suffix, this command
writes tab-separated text with multiple sections, **not** an XML document.
Check the `ProteinID` and `PeptideSequence` columns in the first section.
A header alone does not establish that there were matching rows.
When a later record fails, a valid-looking prefix may already be on disk.
Check the exit status and discard the incomplete file. The native
`-out_option` selects the detail table (1, default), statistics (2)
or both (3). Additional ion headings can occur in all three modes.
Statistics mode repeats the calculation as the mass window decreases;
the first summary field reports the counter **after** decrementing it.

**Packaging patch:** the [3.6.0 source](https://github.com/OpenMS/OpenMS/blob/5d5cbff4053b281763a1a79bf69e81c27967cfdf/src/topp/DigestorMotif.cpp)
reads an empty list when recording identifiers and can exit with status
139 after opening the output. The [patch](docker/digestor-motif.patch)
uses the current FASTA record's identifier in both places and removes
the unused list. It leaves selection, calculations and output format
unchanged. The build uses the same release headers, libraries and Boost
headers as above. Both patches are in `/usr/share/doc/openms-upstream/`.

#### Run a workflow without a display

Review every command, resource URL and output path in a trusted TOPPAS
graph first. Create an empty writable directory called `outputs`. Paths
in the resource file must resolve **inside the container**.

```sh
taf-openms env QT_QPA_PLATFORM=offscreen ExecutePipeline -in workflow.toppas -resource_file inputs.trf -out_dir outputs
```

The setting applies to this invocation only. Check the exit status,
`outputs/TOPPAS.log` and the individual results under `outputs/TOPPAS_out`.
Other paths depend on the workflow. Opening the graph in TOPPAS does not
run it.

On macOS, the last copy to a Podman shared directory can fail with
`Could not copy temporary output file` and leave a zero-byte file.
Use a fresh native Linux location instead. For example, mount an empty
Podman volume as `/results` using `TAFFISH_PODMAN_RUN_ARGS` and give
`-out_dir /results`. The files stay in the volume, not in the local
`outputs` folder. Copy them out and verify them before removing the volume.

#### Interpreting other TOPP outputs

- `ClusterMassTraces` can fail when writing grouped spectra: the first
  peak has no corresponding entries in five auxiliary arrays. A file
  with no spectra or only single peaks does not confirm grouping.
  `ClusterMassTracesByPrecursor` is a different operation.
- `MRMPairFinder` reads single-space-separated fields in its `.csv` pair
  list. Read the ratio lines and check the members of each pair in the
  consensusXML. A range error can occur even with matching inputs.
  Do not change the intensity scale just to avoid that error. The writer
  can report invalid IDs and repeat `e_0`. Do not join on that ID.
- `LuciphorAdapter`: use paths with **no spaces**, including every parent
  of the input files and the working directory. The bundled Java engine
  can remove spaces from the spectrum directory, even with shell quoting.
  If no output appears, use `-debug 4` and check the printed Spectrum Path.
  Keep debug output private. Use a manually reviewed command for this tool.
- `PhosphoScoring` needs the matching spectra and identifications.
  A file usable by a different adapter can still cause abnormal termination.
  Check for a complete scored idXML, not just a new filename.
- `MetaboliteSpectralMatcher` needs an annotated library. Inspect the
  `SML` records in mzTab; a metadata-only file contains no matches.
  Check for unrecognized parameter warnings: a result does not confirm
  which tolerances the scorer used.
- Check the calibration requirements before using
  `OpenSwathPeakMapExtractor`. A calibration error can leave partial output.
  Do not disable calibration to force an export.

## Technical Details

Release: [v3.6.0-r1](https://github.com/taffish/openms/tree/v3.6.0-r1) · [Package manifest](https://github.com/taffish/openms/blob/2cf7d6dc08c3e1f38110b63894e1584887da83a6/taffish.toml) · Image: `ghcr.io/taffish/openms:3.6.0-r1`

<details>
<summary>Package overview</summary>

`openms` packages OpenMS for TAFFISH.

Package identity:

- name: `openms`
- command: `taf-openms`
- kind: `tool`
- version: `3.6.0-r1`
- license: Apache-2.0 (packaging)
- upstream: [OpenMS v3.6.0](https://github.com/OpenMS/OpenMS/releases/tag/v3.6.0)

</details>

<details>
<summary>What This App Packages</summary>

Use TOPP tools in a working directory, or open a private Linux desktop in a
browser. The default command is `OpenMSInfo`, not a desktop or a task runner.
The [terminal manual](docs/help.md) covers routine use. The bundled
[help-v1 interface](docs/interface.cwl) describes selected invocations,
not every parameter of the suite.

</details>

<details>
<summary>Scope</summary>

- Inspect spectra, convert supported formats, pick peaks in profile data
  and export enzyme and modification tables.
- Open TOPPView for data, TOPPAS for workflows or INIFileEditor for settings.
- Optionally convert Thermo RAW using one of two separately supplied readers.
  **Neither proprietary reader is distributed with this image.**
- Outside this package: pyOpenMS, a managed search service, reference database
  installation, vendor licenses, a GPU stack and guaranteed operation of all
  third-party adapters.

#### Moving from 3.5

The 3.6 release no longer supplies FLASHDeconvWizard or SwathWizard.
Use the upstream CLI tools `FLASHDeconv` and `OpenSwathWorkflow` where
appropriate; there is no replacement wizard here. Check old workflows
and regenerate version-specific INIs. For RAW, use the read-only setup
below or convert to mzML before starting. Do not rely on the previous
image layout, a search adapter name or an old INI as proof of a bundled engine.

</details>

<details>
<summary>Container Contents</summary>

- The upstream Linux tools, OpenMS runtime libraries and built-in data
  (ontologies, schemas, definitions, examples and tutorials). Only
  [IonMobilityBinning](#ion-mobility-and-faims) and
  [DigestorMotif](#digestormotif-output) are rebuilt.
- Comet, Sage, Percolator, MS-GF+ and LuciPHOr2; Java and R with gplots.
  MaRaCluster is specific to the x86_64 bundle. Do not assume X! Tandem
  is installed just because its adapter exists.
- `MSFraggerAdapter`, `NovorAdapter` and `SpectraSTSearchAdapter` require
  separate installations of MSFragger, Novor and SpectraST, respectively.
  `MascotAdapterOnline` requires access to a separately configured Mascot
  server. Generating an INI does not test an engine or connect to a server.
  Check the applicable terms and permission to send data before using
  an external service.
- `openms-gui`: Qt/X11, software rendering, Xvfb, Openbox, x11vnc,
  websockify and noVNC 1.7.0.
- `openms-raw`: local reader verification and FileConverter dispatch;
  .NET Runtime 10.0.16, the native OpenMS bridge and Mono/netstandard.
  This is not an installer, license manager or independent RAW decoder.

</details>

<details>
<summary>Boundaries</summary>

- Native Linux x86_64 and aarch64 only. Apart from the two commands
  rebuilt as described above, the OpenMS programs come directly from
  the release packages. We do not change scientific algorithms.
  Static development libraries, CMake exports
  and both proprietary reader trees are omitted. Building from the
  official Debian download still requires access to a package containing
  third-party software. Review its terms before building.
- The built-in adapter smoke checks cover startup or parameter generation,
  not complete searches. MSFragger needs a separately licensed engine.
  A GUI launching does not validate a particular TOPPAS workflow.
- `INIFileEditor -print` can report a missing file on stderr and still
  exit successfully. Check the file and actual output.

</details>

<details>
<summary>Testing</summary>

Direct container smoke checks command discovery, runtime identity, local
conversion, inspection, peak picking, tables, selected adapters, GUI startup,
signal cleanup and negative paths. It also checks that the external readers
are not installed. This is not a production dataset or scientific validation.

For a local check, use the packaged example above and inspect the resulting
mzXML with FileInfo. Read-only input mounts are sufficient for CLI sources;
keep output and desktop scratch writable. If a desktop times out, check the
logs and confirm that the previous session has stopped before retrying.

#### From a source checkout

A short `taf run -b podman -- FileConverter -in /usr/share/OpenMS/examples/peakpicker_tutorial_1.mzML -out dev.mzXML` runs in development
mode. Do **not** use this mode to supervise the desktop: in a local TAFFISH
0.13.0 Podman test it buffered startup output and Ctrl-C left the runtime
running. From the checkout, build the wrapper with the matching local
image available and launch it directly:

```sh
taf build
TAFFISH_CONTAINER_BACKEND=podman \
TAFFISH_PODMAN_RUN_ARGS="-p 127.0.0.1:8765:5801" \
  ./target/taf-openms-v3.6.0-r1 openms-gui --host-port 8765
```

Use the URL, tunnel and stop procedure above. Installed users run
`taf-openms` instead. Interrupt the foreground terminal; sending a
signal only to the outer shell PID is not a service management API.

</details>

## Troubleshooting

- Use `taf-openms FileInfo --help` for tool options. If a path is missing,
  check working-directory visibility, filename case and mount access.
- On a desktop timeout, read the component log tails. Check available
  display and ports, writable temporary storage and the forwarding network.
  A window manager timeout means Openbox did not confirm startup. A GUI
  readiness timeout can also mean the application window never became
  visible. A printed URL alone does not mean the desktop is ready.
  Use a fresh session; do not remove another session's lock. Adjust
  `--startup-timeout` (1–300 seconds, default 60) for a slow host only.
- A reader inventory mismatch usually means the wrong directory level,
  version, architecture or a writable bind. Do not copy extra files into
  the reader tree.

## License and Citation

TAFFISH packaging: `Apache-2.0`.

Upstream license information: BSD-3-Clause.

TAFFISH app packaging is Apache-2.0. OpenMS remains BSD-3-Clause licensed, and
bundled third-party components retain their own upstream terms.

For scientific use, cite Pfeuffer J, Bielow C, Wein S, et al. (2024), *OpenMS 3
enables reproducible analysis of large-scale mass spectrometry data*, Nature
Methods 21, 365–367, DOI:
[10.1038/s41592-024-02197-7](https://doi.org/10.1038/s41592-024-02197-7).

- Source: <https://github.com/OpenMS/OpenMS>
- Documentation: <https://openms.readthedocs.io/en/latest/>
- Release: <https://github.com/OpenMS/OpenMS/releases/tag/v3.6.0>

### Citing TAFFISH

Han K et al. [TAFFISH: shell-native command-level reproducibility for bioinformatics](https://doi.org/10.1093/bioinformatics/btag825). *Bioinformatics*. 2026;42(12):btag825.
