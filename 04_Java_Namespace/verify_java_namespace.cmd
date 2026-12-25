@echo off
mkdir build_java 2>nul
javac -d build_java java\com\genesisai\*.java
java -cp build_java com.genesisai.OmniNamespaceVerifier
