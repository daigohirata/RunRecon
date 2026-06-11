#!/bin/bash

input_file=$1
T2K_RUN=$2

########################################################################

OUTPUT_BASE="/hsm/nu/wagasci/data/run${T2K_RUN}/2-recon"
WAGASCI_RECON="/home/nu/dhirata/tmp/WagasciTR_fhirata/bin/WagasciRecon"
GEOMETRY="/home/nu/dhirata/wg_app/WagasciMC/etc/wagasci/b2/geometry"

########################################################################

input_name=$(basename ${input_file})
postfix=${input_name#b2physics_}

mkdir -p "${OUTPUT_BASE}/seed" "${OUTPUT_BASE}/vertex" "${OUTPUT_BASE}/track"
seed_out="${OUTPUT_BASE}/seed/b2physics_seed_${postfix}"
vertex_out="${OUTPUT_BASE}/vertex/b2physics_vertex_${postfix}"
track_out="${OUTPUT_BASE}/track/b2physics_track_${postfix}"

mkdir -p "${OUTPUT_BASE}/log/seed" "${OUTPUT_BASE}/log/vertex" "${OUTPUT_BASE}/log/track"
seed_log_file="${OUTPUT_BASE}/log/seed/${input_name%.root}.log"
vertex_log_file="${OUTPUT_BASE}/log/vertex/${input_name%.root}.log"
track_log_file="${OUTPUT_BASE}/log/track/${input_name%.root}.log"

###########

if [[ $input_name =~ ([0-9]{4}-[0-9]{2}-[0-9]{2}_[0-9]{2}-[0-9]{2}-[0-9]{2}) ]]; then
  date="${BASH_REMATCH[1]}"
fi

if [[ "$date" < "2024-06-01_00-00-00" ]]; then
  option=()
elif [[ "$date" < "2026-01-24_15-00-00" ]]; then
  option=(--wagasci-jitter)
else
  option=(--wagasci-jitter --deadpln_bm_run15)
fi

###########

echo "Processing: $input_file"

${WAGASCI_RECON} \
  --input-file-path "${input_file}" \
  --output-file-path "${seed_out}" \
  --log-file-path "${seed_log_file}" \
  --geometry-dir-path "${GEOMETRY}" \
  --reconstruction-seed-mode \
  "${option[@]}" \
  --data-type data

echo
${WAGASCI_RECON} \
  --input-file-path "${seed_out}" \
  --output-file-path "${vertex_out}" \
  --log-file-path "${vertex_log_file}" \
  --geometry-dir-path "${GEOMETRY}" \
  --reconstruction-vertex-mode \
  "${option[@]}" \
  --data-type data

echo
${WAGASCI_RECON} \
  --input-file-path "${vertex_out}" \
  --output-file-path "${track_out}" \
  --log-file-path "${track_log_file}" \
  --geometry-dir-path "${GEOMETRY}" \
  --reconstruction-track-mode \
  "${option[@]}" \
  --data-type data
