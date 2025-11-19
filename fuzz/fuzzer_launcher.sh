
#!/bin/bash

# FIX 1: Skip the core_pattern check
export AFL_I_DONT_CARE_ABOUT_MISSING_CRASHES=1

# FIX 2: Skip the CPU frequency scaling check
export AFL_SKIP_CPUFREQ=1

# Create the output directory inside the container
mkdir -p /out

# Start the fuzzer
afl-fuzz -i /in -o /out -- /target/js_fuzzed @@
