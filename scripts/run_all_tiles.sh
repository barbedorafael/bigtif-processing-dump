#!/bin/bash

for tif in data/hybas_dem/dem_*.tif; do
  echo "Running for $tif"
  ./scripts/run_tile.sh "$tif"
done
