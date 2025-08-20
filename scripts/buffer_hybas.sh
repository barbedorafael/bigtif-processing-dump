#!/bin/bash
# Buffer HydroBASINS polygons and save to FGB

cd "$(dirname "$0")/.."

LAYER=hybas_sa_lev06_v1c
INPUT=data/hybas_sa_v1c/"$LAYER".shp
OUTPUT=data/hybas_buffered.fgb
BUFFER_DIST=0.01  # degrees (~1 km at equator)

# Create buffered output
ogr2ogr -f FlatGeobuf "$OUTPUT" "$INPUT" \
  -dialect sqlite \
  -sql "SELECT ST_Buffer(geometry, $BUFFER_DIST) AS geom, * FROM $LAYER" \
  -nln basins_buffered
