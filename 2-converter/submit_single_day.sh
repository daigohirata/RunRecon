#!/bin/bash

set -eu

if [ "$#" -ne 2 ]; then
  echo "Usage) ./submit.sh <T2K run number> <YYYY-MM-DD>"
  exit
fi
T2K_RUN=$1
PROCESS_DATE=$2

# ========= path settings =========
PM_DIR="/hsm/nu/wagasci/data/run${T2K_RUN}/0-before_converter_daily/pm"
WG_DIR="/hsm/nu/wagasci/data/run${T2K_RUN}/0-before_converter_daily/wg"
BM_DIR="/hsm/nu/wagasci/data/run${T2K_RUN}/0-before_converter_daily/bm"
ROOT_OUT_DIR="/hsm/nu/wagasci/dhirata/data/run${T2K_RUN}/1-converter"
LSF_DIR="$ROOT_OUT_DIR/out"
LOG_DIR="$ROOT_OUT_DIR/log"
TMP_DIR="/var/tmp"

# SIF="/home/nu/notani/wagasci_ana_0.2.4.sif"
CONVERTER="/home/nu/dhirata/local/wgbm/bin/Converter"
# CONVERTER="/home/nu/dhirata/tmp/WagasciCV_onlyhit/bin/Converter"
GEOMETRY_DIR="/home/nu/dhirata/wg_app/WagasciMC/etc/wagasci/b2/geometry"

QUEUE="s"

# ========= prepare directories =========
mkdir -p "$LSF_DIR" "$LOG_DIR" "$ROOT_OUT_DIR"

pm_file_list=${PM_DIR}/*${PROCESS_DATE}*


for pm_file in ${pm_file_list[@]}; do
  # Safeguard for the case where the glob matches nothing
  [ -e "$pm_file" ] || continue

  pm_base=$(basename "$pm_file")

  # Common part obtained by removing "PMBSD_"
  suffix="${pm_base#PMBSD_}"

  bm_file="$BM_DIR/BMBSD_$suffix"
  suffix_no_ext="${suffix%.root}"
  wg_directory="$WG_DIR/physics_run_${suffix_no_ext}_0"
  lsf_file="$LSF_DIR/Converter_BMPMWG_${suffix%.root}.log"
  log_file="$LOG_DIR/Converter_BMPMWG_${suffix%.root}.log"
  root_out_file="$ROOT_OUT_DIR/b2physics_$suffix"

  # ========= BM file check =========
  bm_args=()
  use_bm=1

  if [ ! -f "$bm_file" ]; then
    echo "Info: BM file not found for $pm_base"
    echo "      expected: $bm_file"
    echo "      --> running WITHOUT BM"
    use_bm=0
  else
    bm_args=(
      --baby-mind
      --baby-mind-path "$bm_file"
    )
  fi

  # ========= WG option control =========
  wg_args=()
  use_wg=1

  case "$pm_base" in
    PMBSD_2025-02-27_00-00-00.root|\
    PMBSD_2025-12-03_00-00-00.root|\
    PMBSD_2026-01-16_00-00-00.root|\
    PMBSD_2026-01-20_00-00-00.root|\
    PMBSD_2026-01-21_00-00-00.root)
      use_wg=0
      ;;
  esac

  if [ "$use_wg" -eq 1 ]; then
    if [ ! -d "$wg_directory" ]; then
      echo "Skip: corresponding WG directory not found for $pm_base"
      echo "      expected: $wg_directory"
    fi

    wg_args=(
      --wagasci
      --wagasci-path "$wg_directory"
    )
  fi


  echo "Submitting job for:"
  echo "  PM  : $pm_file"
  if [ "$use_wg" -eq 1 ]; then
    echo "  WG  : $wg_directory"
  else
    echo "  WG  : disabled for this PM file"
  fi
  echo "  BM  : $bm_file"
  echo "  OUT : $lsf_file"
  echo "  LOG : $log_file"
  echo "  ROOT: $root_out_file"

  date_part="${suffix%%_*}"   # Get YYYY-MM-DD
  extra_args=()
  if [[ "$date_part" < "2024-06-01" ]]; then
    wallmrd_tol=0
  else
    wallmrd_tol=1
    extra_args+=(--wagasci-jitter)
  fi

  bsub -q "$QUEUE" -o "$lsf_file" -N \
    "$CONVERTER" \
    --output-file-path "$root_out_file" \
    --proton-module \
    --proton-module-path "$pm_file" \
    "${wg_args[@]}" \
    "${bm_args[@]}" \
    --log-file-path "$log_file" \
    --temporary-dir-path "$TMP_DIR" \
    --geometry-dir-path "$GEOMETRY_DIR" \
    --wallmrd-bcid-tolerance "$wallmrd_tol" \
    "${extra_args[@]}"
done
