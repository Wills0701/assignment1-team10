FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

# Install build tools and the "patch" utility
RUN apt-get update && apt-get install -y \
    clang \
    patch \
    && rm -rf /var/lib/apt/lists/*


WORKDIR /fixed
COPY js.c .          
COPY js.patch .    
  # The input file that causes the crash 
COPY crash_input .
# Compile the "BEFORE" (VULNERABLE) version
# We compile the original js.c with AddressSanitizer (ASan)
# so we can see the full crash report.
RUN clang -g -fsanitize=address -o js_vulnerable js.c
 # Apply the patch
 
#  Compile the "AFTER" (FIXED) version
#  First, we apply our patch to the original js.c
RUN patch -p0 < js.patch

# Compile the *patched* program
RUN clang -o js_fixed js.c

