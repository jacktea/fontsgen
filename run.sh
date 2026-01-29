#!/bin/bash

if [ "$#" -ne 2 ]; then
    echo "Usage: run.sh <fonts_dir> <out_dir>"
    exit 1
fi

docker run --rm \
  --user $(id -u):$(id -g) \
  -v $1:/fonts \
  -v $2:/out \
  jacktea/allfontsgen:latest \
  /fonts /out