#!/bin/bash
# Clip DEM using polygons from the Tiles layer where cerrado=1, with compression

INPUT_GPKG="data/tiles.gpkg"
DEM="data/hand_anadem_intbig.tif"
OUTPUT_DIR="data/tiles_hand"
LAYER="Tiles"
ATTR_FILTER="cerrado = 1"
ID_FIELD="Id"  # Change this to your actual ID field name

mkdir -p "$OUTPUT_DIR"

# Get list of IDs where cerrado = 1
ids=$(ogrinfo -q -geom=no -al "$INPUT_GPKG" "$LAYER" \
  -where "$ATTR_FILTER" | grep "$ID_FIELD" | awk '{print $NF}' | sort -n)

for id in $ids; do
  echo "Clipping tile $ID_FIELD=$id → dem_${id}.tif"

  # Extract selected tile to temporary FGB
  ogr2ogr -f FlatGeobuf -nln temp_tile data/temp_tile.fgb "$INPUT_GPKG" "$LAYER" \
    -where "$ID_FIELD = '$id'"

  # Clip DEM to this tile with compression
  gdalwarp -cutline data/temp_tile.fgb -cl temp_tile \
    -crop_to_cutline -of GTiff \
    -co COMPRESS=DEFLATE -co PREDICTOR=2 -co ZLEVEL=9 \
    "$DEM" "$OUTPUT_DIR/hand_${id}.tif"

  rm -f data/temp_tile.fgb
done
