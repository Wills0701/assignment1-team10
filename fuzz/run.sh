#!/bin/bash

set -e

IMAGE_NAME="fuzz-assignment"

echo "[*] Building fuzzing container..."
docker build -t $IMAGE_NAME .

echo "[*] Creating local 'out' directory for crashes..."
mkdir -p ./out

echo "[*] Starting fuzzer. Press Ctrl+C to stop."
# We link ./out to /out so crashes are saved to the host
docker run -it --rm --name fuzzer-instance -v $(pwd)/out:/out $IMAGE_NAME