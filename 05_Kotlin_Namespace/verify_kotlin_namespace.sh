#!/usr/bin/env bash
set -euo pipefail
mkdir -p build_kt
kotlinc kotlin/com/genesisai/*.kt -include-runtime -d build_kt/omni_namespace_kt.jar
java -jar build_kt/omni_namespace_kt.jar
