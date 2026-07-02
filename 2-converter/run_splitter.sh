#!/bin/bash

T2K_RUN=$1

DATA_DIR="/hsm/nu/wagasci/data/run${T2K_RUN}/1-converter_wgnohit"
TMP_OUT_DIR="${DATA_DIR}/tmp"
mkdir ${TMP_OUT_DIR}

# ./b2split_at_time <file> <YYYY-MM-DD_HH-MM-SS> <output_dir>
B2SPLIT="/home/nu/dhirata/RunRecon/1-split_daily/b2split_at_time"

if [ ${T2K_RUN} = "13" ]; then

  echo "--> No need to split any file for Run13"
  echo "--> exit."

elif [ ${T2K_RUN} = "14" ]; then

  # FHC --> RHC
  ${B2SPLIT} \
    ${DATA_DIR}/b2physics_2024-12-10_00-00-00.root \
    2024-12-10_12-00-00 \
    ${TMP_OUT_DIR}

elif [ ${T2K_RUN} = "15" ]; then

  # BM dead plane handling
  ${B2SPLIT} \
    ${DATA_DIR}/b2physics_2026-01-24_00-00-00.root \
    2026-01-24_15-29-01 \
    ${TMP_OUT_DIR}

  # FHC --> RHC
  ${B2SPLIT} \
    ${DATA_DIR}/b2physics_2026-01-28_00-00-00.root \
    2026-01-28_12-00-00 \
    ${TMP_OUT_DIR}

  # RHC --> FHC
  ${B2SPLIT} \
    ${DATA_DIR}/b2physics_2026-03-11_00-00-00.root \
    2026-03-11_12-00-00 \
    ${TMP_OUT_DIR}

fi

