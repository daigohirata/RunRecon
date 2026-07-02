#!/bin/bash

if [ $# -lt 2 ];then
  echo "Usage: $0 <input dir> <output dir> [option for EventDisplay]"
  echo "e.g.) \$ $0 \\
          /hsm/nu/wagasci/data/run15/2-recon/daily \\
          ${HOME}/event_display_check \\
          --recon-tracks --bunch 1-10"
  exit 1
fi

INPUT_DIR="$1"
OUTPUT_DIR="$2"

shift 2
OPTION=("$@")

echo "INPUT_DIR: $INPUT_DIR"
echo "OUTPUT_DIR: $OUTPUT_DIR"
echo "OPTION elements:"
for opt in "${OPTION[@]}"; do
  echo "  $opt"
done


###########################################

LSF_LOG_DIR="${OUTPUT_DIR}/lsf"
mkdir -p "${LSF_LOG_DIR}"

EVENT_DISPLAY="${HOME}/local/wgbm/bin/EventDisplay"
GEOMETRY="${HOME}/local/wgbm/etc/wagasci/b2/geometry"

PDF_EVENT_FIRST="1"
PDF_EVENT_LAST="500"

shopt -s nullglob

for input_file in "${INPUT_DIR}"/*.root; do

  file_base=$(basename "${input_file}" .root)
  output_pdf="${OUTPUT_DIR}/${file_base}_event${PDF_EVENT_FIRST}-${PDF_EVENT_LAST}.pdf"

  log_name="${file_base}.log"
  log_file="${LSF_LOG_DIR}/${log_name}"

  bsub -q s -o "${log_file}" \
    "${EVENT_DISPLAY}" \
    -f "${input_file}" \
    -g "${GEOMETRY}" \
    "${OPTION[@]}" \
    --save-pdf "${output_pdf}" \
    --event-first "${PDF_EVENT_FIRST}" \
    --event-last "${PDF_EVENT_LAST}"

done