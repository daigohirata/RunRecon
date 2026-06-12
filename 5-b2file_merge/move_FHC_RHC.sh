#!/bin/bash -l

input_dir="/hsm/nu/wagasci/data/run15/2-recon/daily"
mkdir -p "${input_dir}/FHC" "${input_dir}/RHC"


for file in ${input_dir}/*.root; do
  input_name=$(basename ${file})

  if [[ $input_name =~ ([0-9]{4}-[0-9]{2}-[0-9]{2}_[0-9]{2}-[0-9]{2}-[0-9]{2}) ]]; then
    date="${BASH_REMATCH[1]}"
  fi

  if [[ "$date" < "2026-01-28_10-00-00" ]]; then
    dest=${input_dir}/FHC/
  elif [[ "$date" < "2026-03-11_10-00-00" ]]; then
    dest=${input_dir}/RHC/
  else
    dest=${input_dir}/FHC/
  fi

  mv "${file}" "${dest}"

done
