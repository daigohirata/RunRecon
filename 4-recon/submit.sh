#!/bin/bash

input_dir="$1"
T2K_RUN=15

#########################################################

LSF_LOG_DIR="/hsm/nu/wagasci/data/run${T2K_RUN}/2-recon/lsf"
mkdir -p "$LSF_LOG_DIR"

for file in "$input_dir"/*.root; do

  [[ -e "$file" ]] || continue

  file_base=$(basename "$file")
  file_base="${file_base%.root}"

  bsub \
    -q s \
    -o "$LSF_LOG_DIR/${file_base}.log" \
    /home/nu/dhirata/RunRecon/4-recon/run_recon.sh "$file" "${T2K_RUN}"

done