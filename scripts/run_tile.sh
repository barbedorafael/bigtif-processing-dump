#!/bin/bash

# Get absolute path to the input tile
tile_path=$(realpath "$1")
tile_file=$(basename "$tile_path")
tile_code="${tile_file%.*}"
tile_code="${tile_code##*_}"

# Get absolute paths to output folders
project_root=$(realpath "$(dirname "$0")/..")
log_path="$project_root/logs/${tile_code}.log"
INPUT_DIR="$project_root/data/hybas_dem"
SLOPE_DIR="$project_root/data/hybas_slp"
FAC_DIR="$project_root/data/hybas_fac"
TWI_DIR="$project_root/data/hybas_twi"

echo "Processing $tile_code"

WBT=$(which whitebox_tools)

# wbt Verbose mode
"$WBT" -v=true

# Absolute paths for outputs
filled_path="$project_root/data/tmp/dem_filled_${tile_code}.tif"
slope_path="$SLOPE_DIR/slp_${tile_code}.tif"
fac_path="$FAC_DIR/fac_${tile_code}.tif"
twi_path="$TWI_DIR/twi_${tile_code}.tif"

# Run WhiteboxTools with absolute paths
"$WBT" -r=FillDepressionsWangAndLiu -i="$tile_path" -o="$filled_path" --fix_flats >> "$log_path" 2>&1
"$WBT" -r=Slope -i="$tile_path" -o="$slope_path" -units=radians --zfactor=1.0 >> "$log_path" 2>&1
"$WBT" -r=DInfFlowAccumulation -i="$filled_path" -o="$fac_path" --out_type=sca --pntr=false >> "$log_path" 2>&1

rm -f "$filled_path"

gdal_calc.py \
  -A "$fac_path" \
  -B "$slope_path" \
  --outfile="$twi_path" \
  --calc="numpy.where((A>0) & (B>0), numpy.log(A / numpy.tan(B)), -9999)" \
  --NoDataValue=-9999 \
  --quiet