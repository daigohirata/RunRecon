#!/bin/bash

if [ $# -ne 2 ];then
  echo "Usage: $0 <input dir> <output dir>"
  exit 1
fi

input_dir="$1"
output_dir="$2"

#########################################################

run_script="/home/nu/dhirata/RunRecon/4-recon/run_recon_bunchSmearClustering.sh"

echo "===== RunRecon script preview ====="
cat "$run_script"
echo "=================================="

read -p "Are you ok with this script? (y/n): " answer

if [[ "$answer" != "y" ]]; then
  echo "Canceled."
  exit 1
fi

lsf_log_dir="${output_dir}/lsf"
mkdir -p "$lsf_log_dir"

for file in "$input_dir"/*.root; do

  [[ -e "$file" ]] || continue

  file_base=$(basename "$file")
  file_base="${file_base%.root}"

  bsub \
    -q s \
    -o "$lsf_log_dir/${file_base}.log" \
    "$run_script" "${file}" "${output_dir}"

done