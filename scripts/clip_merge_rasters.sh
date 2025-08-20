#!/bin/bash

set -euo pipefail

if [ $# -ne 1 ]; then
  echo "Usage: $0 <input_raster_folder>"
  exit 1
fi

INPUT_DIR="$1"
OUTPUT_DIR="/media/rafbar/toshiba_ext/cerrado_data"
LAYER="hybas_sa_lev06_v1c"
VECTOR="data/hybas_sa_v1c/"$LAYER".shp"
ID_FIELD="PFAF_ID"
CLIPPED_DIR=""$OUTPUT_DIR"/tmp_clipped"
PREFIX=$(basename "$INPUT_DIR" | cut -d'_' -f2)
VRT_OUTPUT=""$OUTPUT_DIR"/"$PREFIX"_merged.vrt"
FINAL_TIF=""$OUTPUT_DIR"/"$PREFIX"_merged.tif"

# Output COG compression options
CO_PARAMS="-of COG -co BLOCKSIZE=256 -co COMPRESS=DEFLATE -co PREDICTOR=2 -co BIGTIFF=YES"

mkdir -p "$CLIPPED_DIR"

clip_raster() {
  raster="$1"
  filename=$(basename "$raster")
  poly_id="${filename##*_}"
  poly_id="${poly_id%.tif}"
  out_file="$CLIPPED_DIR/clipped_${poly_id}.tif"

  echo "→ Clipping $filename to polygon ID=$poly_id"

  # Get raster type
  dtype=$(gdalinfo "$raster" | grep "Type=" | sed -E 's/.*Type=([^,]+),.*/\1/')

  SCALE_ARGS="-ot Int32"
  if [[ "$dtype" == Float* ]]; then
    SCALE_ARGS="-scale 0 1 0 100 -ot Int32"
  fi

  # Clip and reproject from EPSG:5880 to match polygon CRS
  gdalwarp -t_srs EPSG:4326 \
    -cutline "$VECTOR" -cl "$LAYER" -cwhere "$ID_FIELD = '$poly_id'" \
    -crop_to_cutline -of GTiff -co TILED=YES \
    "$raster" "$out_file"
}

export -f clip_raster
export VECTOR LAYER ID_FIELD CLIPPED_DIR

find "$INPUT_DIR" -name "*.tif" | parallel -j "$(nproc)" clip_raster

echo "✅ All rasters clipped."

echo "→ Building VRT..."
gdalbuildvrt "$VRT_OUTPUT" "$CLIPPED_DIR"/*.tif

# echo "→ Translating VRT to final COG..."
# gdal_translate $CO_PARAMS $SCALE_ARGS "$VRT_OUTPUT" "$FINAL_TIF"

# echo "🧹 Cleaning up..."
# rm -rf "$CLIPPED_DIR"
# rm -f "$VRT_OUTPUT"

# echo "🎉 Done: $FINAL_TIF"
