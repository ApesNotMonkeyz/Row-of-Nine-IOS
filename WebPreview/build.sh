#!/bin/sh
# Builds the web preview into WebPreview/dist. Needs Swift 6.2 and its WebAssembly SDK:
#   swift sdk install https://github.com/swiftwasm/swift/releases/download/swift-wasm-6.2-RELEASE/swift-wasm-6.2-RELEASE-wasm32-unknown-wasip1.artifactbundle.zip --checksum f206a9ff2352f726d88a59d2241b9581264326471265229b7ffd133d2593b92b
set -eu
cd "$(dirname "$0")"
swift build -c release --swift-sdk 6.2-RELEASE-wasm32-unknown-wasip1
mkdir -p dist
cp page/* dist/
cp .build/wasm32-unknown-wasip1/release/WebPreview.wasm dist/engine.wasm
