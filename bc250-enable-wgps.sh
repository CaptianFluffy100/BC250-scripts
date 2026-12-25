#!/bin/bash
set -e

cd /home/bc250/bc250-cu-live-manager

./bc250-cu-live-manager.sh --yes enable-wgp \
  0.0.3 0.0.4 \
  1.0.3 1.0.4 \
  0.1.3 0.1.4 \
  1.1.3 1.1.4