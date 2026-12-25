#!/usr/bin/env bash
set -euo pipefail
mkdir -p build_java
javac -d build_java java/com/genesisai/*.java
java -cp build_java com.genesisai.OmniNamespaceVerifier
