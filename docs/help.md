taf-openms 3.5.0-r1

OpenMS mass-spectrometry command suite and browser-accessible desktop tools.

Usage:
  taf-openms [TAF-APP-OPTION]
  taf-openms -- [OPENMSINFO-OPTION]
  taf-openms OPENMS-COMMAND [ARGS...]
  taf-openms openms-gui [GUI-OPTION...] [-- APPLICATION-ARGS...]

Wrapper options:
  -h, --help       Show this installed-app help
  -v, --version    Show package and command version
  --compile        Print generated shell code instead of running it
  --               Stop parsing TAFFISH wrapper options

Default command and identity:
  taf-openms
  taf-openms -- --help
  The default command is OpenMSInfo 3.5.0.
Common CLI workflows:
  taf-openms FileConverter --help
  taf-openms FileConverter -in input.mzML -out output.mzXML
  taf-openms FileInfo -in output.mzXML
  taf-openms PeakPickerHiRes -in profile.mzML -out centroided.mzML
  taf-openms SimpleSearchEngine --help
  taf-openms OpenSwathWorkflow --help
  Spaced values need literal inner single quotes; ordinary quoting is insufficient:
    taf-openms FileConverter -in "'input file.mzML'" -out "'output file.mzXML'"

Command groups:
  conversion/QC    FileConverter, FileInfo, FileFilter, QCCalculator
  features         PeakPickerHiRes, FeatureFinder*, FeatureLinker*
  identification   SimpleSearchEngine, OpenPepXL, OpenNuXL, adapters
  targeted/DIA     OpenSwath*, MRM*, assay and transition tools
  metabolomics     FeatureFinderMetabo*, SiriusExport, AccurateMassSearch
  desktop          TOPPView, TOPPAS, INIFileEditor, FLASHDeconvWizard,
                   SwathWizard

Inputs:
  spectra          mzML, mzXML, mzData, MGF, DTA, MS2, or supported RAW
  maps/results     featureXML, consensusXML, idXML, mzIdentML, mzTab, OMS
  databases        user-supplied FASTA, spectral libraries, assays, and PQP
  parameters       per-tool CLI options or OpenMS INI files
Key outputs:
  Converted spectra, features, consensus maps, identifications, tables,
  targeted-assay results, QC artifacts, and logs depend on the chosen tool.
  Use a dedicated host-visible directory and inspect that tool's --help.
GUI quick start with host port 8765 and container port 5801:
  TAFFISH_DOCKER_RUN_ARGS="-p 127.0.0.1:8765:5801" \
    taf-openms openms-gui --app TOPPView --port 5801 --host-port 8765
  The starting card prints URL/SSH/log details; wait for the separate ready line.
  To open a file at startup, append: -- sample.mzML

GUI options:
  --app APP          TOPPView, TOPPAS, INIFileEditor, FLASHDeconvWizard,
                     or SwathWizard
  --port PORT        noVNC port inside the container; default 5801
  --host-port PORT   host port used only in the printed URL
  --bind-address IP  noVNC listen address; default 0.0.0.0 in the container
  --geometry WxH     virtual desktop geometry; default 1280x800
  --password PASS    enable VNC password protection
  --startup-timeout SEC  readiness timeout; default 45

GUI security and lifecycle:
  Bind the published port to 127.0.0.1. noVNC has no TLS and no password by
  default; use --password and an SSH tunnel for remote access. Ctrl-C prints a
  stopping line, then stops the GUI, D-Bus, Xvfb, window manager, VNC, and noVNC.
  CLI passwords can appear in shell history/process lists; do not reuse one.

Bundled runtime:
  152 OpenMS executables, runtime data/examples, Qt/noVNC desktop stack,
  Java, Mono, R with gplots, Comet, Sage, Percolator, MSGFPlus, Luciphor2,
  and ThermoRawFileParser. Platforms: linux/amd64 and linux/arm64.
Important boundaries:
  - amd64 includes MaRaCluster, SpectraST, and X!Tandem helper binaries;
    the official arm64 package omits them.
  - MSFraggerAdapter and NovorAdapter require user-supplied licensed jars.
  - MascotAdapterOnline requires a reachable Mascot service and credentials.
  - GenericWrapper may need TPP, msconvert, Hardklor, *2pin, or custom tools.
  - pyOpenMS, reference databases, and spectral libraries are not included.
  - Update checking is disabled; explicitly remote commands may need network.
  - Large datasets may need substantial CPU, RAM, and temporary storage.
  - For Podman use TAFFISH_PODMAN_RUN_ARGS. Apptainer has no -p mapping;
    use --bind-address 127.0.0.1 and a site-approved free port.
Upstream:
  source: https://github.com/OpenMS/OpenMS
  docs: https://openms.readthedocs.io/en/latest/
  upstream license: BSD-3-Clause
  citation DOI: 10.1038/s41592-024-02197-7
