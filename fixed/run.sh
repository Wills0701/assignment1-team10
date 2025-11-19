#!/bin/bash
IMAGE_NAME="assignment10-fixed"

echo "================================================="
echo "Building comparison environment (Before vs. After)..."
echo "================================================="
# Build the Docker image using the Dockerfile in the current directory.
docker build -t $IMAGE_NAME .

if [ $? -ne 0 ]; then
    echo "Build failed. Please check your Dockerfile."
    exit 1
    # Exit the script immediately if the build fails.
fi

echo ""
echo "================================================="
echo " [COMPARISON 1/2: BEFORE PATCH]"
echo "================================================="
echo "Running the *VULNERABLE* './js_vulnerable' with 'crash_input'..."
echo "EXPECTED: A red AddressSanitizer (ASan) crash report."
echo "-------------------------------------------------"



# Run the "BEFORE" version
# 'docker run ...' will execute './js_vulnerable crash_input'
# We add '|| true' to prevent the script from stopping
# when this (expected) crash occurs.
docker run --rm -it $IMAGE_NAME ./js_vulnerable crash_input || true


echo ""
echo "================================================="
echo "[COMPARISON 2/2: AFTER PATCH]"
echo "================================================="
echo "Running the *FIXED* './js_fixed' with 'crash_input'..."
echo "-------------------------------------------------"
#  Run the "AFTER" version
#  'docker run ...' will execute './js_fixed crash_input'
#  We also add '|| true' to catch the safe 'exit(1)'
docker run --rm -it $IMAGE_NAME ./js_fixed crash_input || true

echo ""
echo "================================================="
echo "Comparison complete."
echo "As you can see, the 'BEFORE' version had a memory overflow crash."
echo "The 'AFTER' version had no crash and safely reported a parse error."
echo "================================================="