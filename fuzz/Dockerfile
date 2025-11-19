# Use the specified Ubuntu 24.04 base image
from ubuntu:24.04

# Set non-interactive mode for package installation
ENV DEBIAN_FRONTEND=noninteractive

# This env var tells AFL to run even without CPU frequency scaling
ENV AFL_SKIP_CPUFREQ=0

# Copying in the target program source code
RUN mkdir /target
COPY js.c /target

## 1. Install relevant software
RUN apt-get update && apt-get install -y \
    build-essential \
    git \
    clang \
    llvm \
    automake \
    libtool \
    python3-dev \
    && rm -rf /var/lib/apt/lists/*

## 2. Clone, build, and install AFL++
RUN git clone https://github.com/AFLplusplus/AFLplusplus /AFLplusplus
WORKDIR /AFLplusplus
RUN make all && make install

## 3. Compile the target js.c for fuzzing
WORKDIR /target
# Compile the target
RUN afl-clang-fast -o js_fuzzed js.c

# --- DEBUG STEP ---
# List the contents of /target to verify the binary was created
RUN echo "--- Listing /target after build ---" && ls -la /target
# --- END DEBUG STEP ---

## Copy in our launcher and seed files
COPY in /in
COPY fuzzer_launcher.sh /fuzzer_launcher.sh
RUN chmod +x /fuzzer_launcher.sh

# Set the container's entrypoint to our launcher script.
ENTRYPOINT ["/fuzzer_launcher.sh"]
