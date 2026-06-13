#!/bin/bash -l

if [ $# -ne 1 ]; then
  echo "Usage) $0 <target dir>"
fi

target_dir="$1"
mkdir -p "${target_dir}/FHC" "${target_dir}/RHC"

for file in ${target_dir}/*.root; do
  input_name=$(basename ${file})

  if [[ $input_name =~ ([0-9]{4}-[0-9]{2}-[0-9]{2}_[0-9]{2}-[0-9]{2}-[0-9]{2}) ]]; then
    date="${BASH_REMATCH[1]}"
  fi

  if [[ "$date" < "2026-01-28_10-00-00" ]]; then
    dest=${target_dir}/FHC/
  elif [[ "$date" < "2026-03-11_10-00-00" ]]; then
    dest=${target_dir}/RHC/
  else
    dest=${target_dir}/FHC/
  fi

  mv "${file}" "${dest}"

done
