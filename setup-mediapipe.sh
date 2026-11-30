#!/bin/sh
# Downloads MediaPipe (tasks-vision 0.10.14) and the person-detection model into ./mediapipe so the site
# does not depend on CDNs (a host's CSP or a content blocker can refuse the .wasm fetch from a CDN).
# Run once from this folder, then deploy the "mediapipe" folder next to index.html.
# All files come from the SAME package version (0.10.14): the loader .js and the .wasm must match exactly.
set -e
V=0.10.14; B=https://cdn.jsdelivr.net/npm/@mediapipe/tasks-vision@$V
mkdir -p mediapipe/wasm
get(){ curl -fL --retry 3 "$1" -o "$2"; }
get $B/vision_bundle.mjs mediapipe/vision_bundle.mjs
for f in vision_wasm_internal.js vision_wasm_internal.wasm vision_wasm_nosimd_internal.js vision_wasm_nosimd_internal.wasm; do
  get $B/wasm/$f mediapipe/wasm/$f
done
get https://storage.googleapis.com/mediapipe-models/object_detector/efficientdet_lite0/float16/1/efficientdet_lite0.tflite mediapipe/efficientdet_lite0.tflite

# Verify the downloads (a failed download can leave an HTML error page that looks like a file)
bad(){ echo "ERROR: $1"; exit 1; }
for f in mediapipe/wasm/*.wasm; do
  [ "$(head -c 4 "$f" | od -An -tx1 | tr -d ' \n')" = "0061736d" ] || bad "$f is not a valid WASM file"
  [ "$(wc -c < "$f")" -gt 1000000 ] || bad "$f is too small"
done
[ "$(wc -c < mediapipe/efficientdet_lite0.tflite)" -gt 100000 ] || bad "efficientdet_lite0.tflite is too small"
head -c 300 mediapipe/vision_bundle.mjs | grep -q '<html' && bad "vision_bundle.mjs is an HTML page"
echo "OK. Now serve this folder, e.g.:  python3 -m http.server 8000   and open  http://localhost:8000/?debug"
echo "The debug panel should show 'fuente local' and 'Autoprueba de inferencia: superada'."
