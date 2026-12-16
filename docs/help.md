openms 3.6.0-r1

Purpose:
  Inspect or convert mass spectra, pick peaks and open the OpenMS desktop.

Usage:
  taf-openms
  taf-openms FileInfo -in sample.mzML
  taf-openms FileInfo -in sample.mzML -out report.txt -out_tsv report.tsv
  taf-openms FileInfo -v -in sample.mzML
  taf-openms FileConverter -in sample.mzML -out converted.mzXML
  taf-openms PeakPickerHiRes -in profile.mzML -out picked.mzML
  taf-openms IonMobilityBinning -in frames.mzML -out split
  taf-openms DigestorMotif -in records.fasta -out table.idXML
  taf-openms OpenMSDatabasesInfo -enzymes_out enzymes.tsv -mods_out mods.tsv

Inputs and outputs:
  With no arguments, print OpenMSInfo. FileInfo prints a summary.
  FileInfo -out can truncate an existing report even on input errors.
  Use profile data for PeakPickerHiRes. Choose fresh -out names in your
  working directory. Conversion pairs depend on the input and output formats.
  For spaces include literal inner quotes: taf-openms FileInfo -in "'my run.mzML'"
  Request BOTH table paths; the first can be written even if the second is missing.
  Bring your own project libraries. Read the FileInfo -v messages: validation
  can fail with exit code 0. Use -i instead of -v to check an mzML index.
  IonMobilityBinning uses a fresh prefix, not a directory or a single file.
  Check split_part*.mzML. Regular frames use five bins by default; FAIMS
  input splits automatically by compensation voltage, regardless of -bins.
  DigestorMotif requires an .idXML output name but writes tab-separated
  text, not XML. Discard partial output on failure. Check the data rows.

Settings:
  taf-openms FileInfo -write_ini settings.ini
  taf-openms INIFileEditor -print settings.ini
  Check that settings were printed; a missing file can still return success.

Run a trusted workflow without a display:
  taf-openms env QT_QPA_PLATFORM=offscreen ExecutePipeline -in workflow.toppas \
    -resource_file inputs.trf -out_dir outputs
  Check every node and container path first. Use an empty writable outputs
  directory. Read TOPPAS.log and the files in TOPPAS_out inside it.
  If copying fails on a Mac share, use native Linux storage (see README).

Thermo RAW (optional):
  Use mzML directly, or supply an authorized 3.6.0 reader directory mounted
  read-only as /reader. Verify it before converting to a new file:
  taf-openms openms-raw --reader inprocess --root /reader --check
  taf-openms openms-raw --reader inprocess --root /reader \
    --input sample.raw --output sample.mzML
  Use external for the separate parser. Neither reader is bundled.
  See the README for the exact directories, license and mount commands.

Desktop with Docker:
  TAFFISH_CONTAINER_BACKEND=docker \
  TAFFISH_DOCKER_RUN_ARGS="-p 127.0.0.1:8765:5801" \
    taf-openms openms-gui --app TOPPView --host-port 8765 -- sample.mzML

Desktop with Podman:
  TAFFISH_CONTAINER_BACKEND=podman \
  TAFFISH_PODMAN_RUN_ARGS="-p 127.0.0.1:8765:5801" \
    taf-openms openms-gui --app TOPPView --host-port 8765 -- sample.mzML

Desktop with Apptainer (native Linux):
  TAFFISH_CONTAINER_BACKEND=apptainer \
    taf-openms openms-gui --bind-address 127.0.0.1 --port 8765 -- sample.mzML

Open and stop:
  Wait for "openms-gui: ready", then open the printed URL:
  http://127.0.0.1:8765/vnc.html?autoconnect=1&resize=scale
  No TLS or default password. Keep access on loopback. For a remote host:
  ssh -N -L 8765:127.0.0.1:8765 user@server
  For an empty desktop omit "-- sample.mzML". In the same backend setup,
  replace the application and file together, keeping the port options:
    --app TOPPAS -- workflow.toppas
    --app INIFileEditor -- settings.ini
  Put all listener options BEFORE "--". Try --geometry 1200x768 for small screens.
  Save to a mounted path before Ctrl-C. Closing a tab does not stop the service.

More help:
  taf-openms FileConverter --helphelp
  taf-openms openms-raw --help
  taf-openms openms-gui --help
  https://github.com/taffish/openms

Wrapper options:
  taf-openms --help       Show this manual.
  taf-openms --version    Show the package version.
  taf-openms --compile    Print the generated shell.
  taf-openms -- --help    Show upstream OpenMSInfo options.
