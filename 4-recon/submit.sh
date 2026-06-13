#!/bin/bash

if [ $# -ne 2 ];then
  echo "Usage: $0 <input dir> <output dir>";
  exit 1
fi

input_dir="$1"
output_dir="$2"

if [ -z ${T2K_RUN} ]; then
  echo "Usage) ./submit.sh <input dir> <output dir>"
fi

#########################################################

lsf_log_dir="${output_dir}/lsf"
mkdir -p "$lsf_log_dir"

for file in "$input_dir"/*.root; do

  [[ -e "$file" ]] || continue

  file_base=$(basename "$file")
  file_base="${file_base%.root}"

  bsub \
    -q s \
    -o "$lsf_log_dir/${file_base}.log" \
    /home/nu/dhirata/RunRecon/4-recon/run_recon.sh "${file}" "${output_dir}"

done