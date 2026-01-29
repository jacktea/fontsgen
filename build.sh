#!/bin/bash

set -e

# 获取当前目录
CURDIR=$(cd $(dirname $0); pwd)

docker buildx build \
  --platform linux/amd64 \
  -t jacktea/allfontsgen:latest \
  $CURDIR


