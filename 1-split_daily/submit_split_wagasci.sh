#!/bin/bash -l

######################################################################################

# Usage:

# $0 <input_dir> <output_dir> <T2K_run>
# e.g.) Input dir : /hsm/nu/wagasci/data/run15/wagasci/decoded
#       Output dir: /hsm/nu/wagasci/data/run15/0-before_converter_daily/wg

######################################################################################

if [ "$#" -ne 3 ]; then
  echo "Usage) $0 <input_dir> <output_dir> <T2K_run>"
  exit 1
fi

INPUT_DIR=$1
OUTPUT_DIR=$2
T2K_RUN=$3

######################################################################################

# Period definition (hardcoded per run)

######################################################################################

PERIODS=()

if [ "$T2K_RUN" -eq 12 ]; then
  PERIODS=(
    "2023/04/23 2023/04/25"
  )
elif [ "$T2K_RUN" -eq 13 ]; then
  PERIODS=(
    "2023/11/19 2023/12/16"
    "2023/12/20 2023/12/25"
    "2024/02/06 2024/02/27"
    "2024/06/05 2024/06/28"
  )
elif [ "$T2K_RUN" -eq 14 ]; then
  PERIODS=(
    "2024/11/26 2024/12/22"
    "2025/02/27 2025/03/04"
  )
elif [ "$T2K_RUN" -eq 15 ]; then
  PERIODS=(
    "2025/11/29 2025/12/02"
    "2025/12/04 2025/12/22"
    "2026/01/16 2026/01/19"
    "2026/01/22 2026/03/25"
  )
else
  echo "Error: No period defined for T2K_RUN=$T2K_RUN"
  exit 1
fi

######################################################################################

SCRIPT="${HOME}/RunRecon/1-split_daily/spill_divider.py"
DATE_TAG_NOW=$(date +"%Y-%m-%d_%H-%M-%S")
LOG_DIR="${HOME}/RunRecon/1-split_daily/log/log_${DATE_TAG_NOW}"
mkdir -p ${LOG_DIR}

for PERIOD in "${PERIODS[@]}"; do

  START_DATE=$(echo $PERIOD | awk '{print $1}')
  END_DATE=$(echo $PERIOD | awk '{print $2}')

  echo "Processing period: $START_DATE -> $END_DATE"

  CURRENT_DATE="$START_DATE"

  while [ "$CURRENT_DATE" != "$(date -I -d "$END_DATE + 1 day")" ]; do

    DATE_TAG=$(date -d "$CURRENT_DATE" +"%Y/%m/%d")
    LOG_DATE_TAG=$(date -d "$CURRENT_DATE" +"%Y-%m-%d")

    echo "    Submitting job for $DATE_TAG"

    echo bsub \
      -q l \
      -J wg_${T2K_RUN}_${LOG_DATE_TAG} \
      -o ${LOG_DIR}/log_${LOG_DATE_TAG}.log \
      "python -u ${SCRIPT} \
        --wagasci-database /hsm/nu/wagasci/data/run${T2K_RUN}/database/wagascidb.db \
        --wagasci-decoded ${INPUT_DIR} \
        --output-directory ${OUTPUT_DIR} \
        -a '${DATE_TAG} 00:00:00' \
        -b '${DATE_TAG} 23:59:59' \
        -t ${T2K_RUN} -g"

    CURRENT_DATE=$(date -I -d "$CURRENT_DATE + 1 day")

  done

done
