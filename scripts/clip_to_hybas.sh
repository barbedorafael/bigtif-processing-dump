#!/bin/bash
# Loop through HydroBASINS PFAF_IDs to clip, reproject, and compress DEM tiles

# cd "$(dirname "$0")/.."

INPUT_FGB="data/cerrado_hybas.fgb"
DEM="data/dem_sa.tif"
OUTPUT_DIR="data/hybas_dem"

# Reprojected CRS (Brazil Polyconic)
TARGET_EPSG="EPSG:5880"

# GDAL creation options for output COGs
co_params="-co COMPRESS=DEFLATE -co PREDICTOR=2 -co BIGTIFF=YES"

# Extract unique PFAF_IDs
ids=$(ogrinfo -q -geom=no -al "$INPUT_FGB" | grep PFAF_ID | awk '{print $NF}' | sort -n | uniq)

for id in $ids; do
  code=$(printf "%03d" "$id")  # 3-digit padding for PFAF_ID

  echo "Clipping + Reprojecting basin PFAF_ID=$id → dem_${code}.tif"

  # Extract basin polygon
  ogr2ogr -f FlatGeobuf -nln temp_basin data/temp_basin.fgb "$INPUT_FGB" \
    -where "PFAF_ID = $id"

  # Clip and reproject DEM to basin
  gdalwarp -cutline data/temp_basin.fgb -cl temp_basin \
    -crop_to_cutline -t_srs "$TARGET_EPSG" \
    $co_params \
    "$DEM" "$OUTPUT_DIR/dem_${code}.tif"

  rm -f data/temp_basin.fgb
done
