#!/bin/bash -l

######################################################################################
# RUN configuration
######################################################################################

T2K_RUN=15

# No data
#   2025/12/03 --> No spill number
#   2026/01/16
#   2026/01/20
#   2026/01/21
PERIODS=(
  "2025/11/29 2025/12/02"
  "2025/12/04 2025/12/22"
  "2026/01/16 2026/01/19"
  "2026/01/22 2026/03/25"
)

######################################################################################

SCRIPT="/home/nu/dhirata/RunRecon/1-split_daily/spill_divider.py"
DATE_TAG_NOW=$(date +"%Y-%m-%d_%H-%M-%S")
LOG_DIR="/home/nu/dhirata/RunRecon/1-split_daily/log/log_${DATE_TAG_NOW}"
mkdir -p ${LOG_DIR}

for PERIOD in "${PERIODS[@]}"; do

  START_DATE=$(echo $PERIOD | awk '{print $1}')
  END_DATE=$(echo $PERIOD | awk '{print $2}')

  echo "Processing period: $START_DATE -> $END_DATE"

  CURRENT_DATE="$START_DATE"

  while [ "$CURRENT_DATE" != "$(date -I -d "$END_DATE + 1 day")" ]; do

    DATE_TAG=$(date -d "$CURRENT_DATE" +"%Y/%m/%d")
    LOG_DATE_TAG=$(date -d "$CURRENT_DATE" +"%Y-%m-%d")

    echo "Submitting job for $DATE_TAG"

    bsub \
      -q l \
      -J wg_${T2K_RUN}_${LOG_DATE_TAG} \
      -o ${LOG_DIR}/log_${LOG_DATE_TAG}.log \
      "python -u ${SCRIPT} \
        --wagasci-database /hsm/nu/wagasci/data/run${T2K_RUN}/database/wagascidb.db \
        --wagasci-decoded /hsm/nu/wagasci/data/run${T2K_RUN}/wagasci/decoded \
        --output-directory /hsm/nu/wagasci/data/run${T2K_RUN}/0-before_converter_daily/wg \
        -a '${DATE_TAG} 00:00:00' \
        -b '${DATE_TAG} 23:59:59' \
        -t ${T2K_RUN} -g"

    CURRENT_DATE=$(date -I -d "$CURRENT_DATE + 1 day")

  done

done