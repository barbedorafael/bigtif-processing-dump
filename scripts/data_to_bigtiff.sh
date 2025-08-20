#!/bin/bash
# Define common creation options
co_params="-of COG -co BLOCKSIZE=256 -co COMPRESS=DEFLATE -co PREDICTOR=2 -co BIGTIFF=YES"
extent="-projwin -82 13 -34 -56"

input_dir="/media/rafbar/TOSHIBA EXT/anadem"
output_dir="../data"

gdal_translate $co_params $extent \
                -scale 0 1 0 100 \
                -ot Int32 \
                "$input_dir/anadem_v020.tif" \
                "$output_dir/dem_sa.tif"

gdal_translate $co_params $extent \
                -ot Int32 \
                "$input_dir/tps_anadem_v020.tif" \
                "$output_dir/strl_sa.tif"

gdal_translate $co_params $extent \
                -scale 0 1 0 100 \
                -ot Int32 \
                "$input_dir/hand_anadem_v020.tif" \
                "$output_dir/hand_sa.tif"
