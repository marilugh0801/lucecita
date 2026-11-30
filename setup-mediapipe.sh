#!/bin/sh
# Downloads MediaPipe (tasks-vision 0.10.14) and the person-detection model into ./mediapipe so the site
# does not depend on CDNs. Run once from this folder, then deploy the "mediapipe" folder with index.html.
set -e
V=0.10.14; B=https://cdn.jsdelivr.net/npm/@mediapipe/tasks-vision@$V
mkdir -p mediapipe/wasm
curl -fL $B/vision_bundle.mjs -o mediapipe/vision_bundle.mjs
for f in vision_wasm_internal.js vision_wasm_internal.wasm vision_wasm_nosimd_internal.js vision_wasm_nosimd_internal.wasm; do
  curl -fL $B/wasm/$f -o mediapipe/wasm/$f
done
curl -fL https://storage.googleapis.com/mediapipe-models/object_detector/efficientdet_lite0/float16/1/efficientdet_lite0.tflite -o mediapipe/efficientdet_lite0.tflite
echo "Done. Reload the page: the debug panel should show 'fuente local'."
