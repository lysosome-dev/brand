#!/bin/bash
# Adds the machine-wide part of a developer's disk to a synthetic demo home made by
# make-demo-tree.sh: local AI models (Ollama, Hugging Face, LM Studio), Xcode, package
# caches, plus fake `docker` and `xcrun` tools that answer with synthetic data.
#   terminal/make-demo-system.sh <demo-home> <fake-bin-dir>
# Files are APFS clones of one random blob, so ~80 GB of "models" costs ~300 MB of disk.
# Nothing here reads the real machine: the capture runs with HOME=<demo-home> and
# PATH=<fake-bin-dir>, so the real Docker daemon, simulators and caches are never seen.
set -e
D="$1"; FB="$2"; mkdir -p "$D/.blobs2" "$FB"
B="$D/.blobs2"
dd if=/dev/urandom of=$B/m256 bs=1m count=256 2>/dev/null
dd if=/dev/urandom of=$B/m16 bs=1m count=16 2>/dev/null
age() { # path days
  local t=$(date -v-"$2"d +%Y%m%d%H%M); find "$1" -exec touch -h -t $t {} + ; }
# clone n256 x 256 MB + n16 x 16 MB into dir (file names get prefix $4)
fill() { # dir n256 n16 [prefix]
  mkdir -p "$1"; local i; for ((i=0;i<$2;i++)); do cp -c $B/m256 "$1/${4:-c}$i.bin"; done
  for ((i=0;i<$3;i++)); do cp -c $B/m16 "$1/${4:-s}x$i.bin"; done; }
hex() { printf '%s' "$1" | shasum -a 256 | cut -c1-64; }

# --- Ollama: manifests/<host>/library/<model>/<tag> list layers stored in blobs/sha256-<hex>
O="$D/.ollama/models"; mkdir -p "$O/blobs"
ollama() { # model tag n256 days [shared-layer]
  local layers="" i h
  for ((i=0;i<$3;i++)); do h=$(hex "$1:$2:$i"); cp -c $B/m256 "$O/blobs/sha256-$h"; layers="$layers{\"digest\":\"sha256:$h\",\"size\":268435456},"; done
  if [ -n "$5" ]; then layers="$layers{\"digest\":\"sha256:$(hex "$5")\",\"size\":16777216},"; fi
  local cfg=$(hex "$1:$2:cfg"); echo '{}' > "$O/blobs/sha256-$cfg"
  local m="$O/manifests/registry.ollama.ai/library/$1"; mkdir -p "$m"
  printf '{"schemaVersion":2,"config":{"digest":"sha256:%s"},"layers":[%s]}\n' "$cfg" "${layers%,}" > "$m/$2"
  for ((i=0;i<$3;i++)); do age "$O/blobs/sha256-$(hex "$1:$2:$i")" "$4"; done; age "$m/$2" "$4"; age "$O/blobs/sha256-$cfg" "$4"
}
cp -c $B/m16 "$O/blobs/sha256-$(hex llama-tokenizer)"; age "$O/blobs/sha256-$(hex llama-tokenizer)" 52
ollama llama3.1 70b 152 52 llama-tokenizer
ollama qwen2.5-coder 32b 76 21
ollama llama3.1 8b 18 3 llama-tokenizer
ollama gemma2 27b 60 88

# --- Hugging Face hub cache: models--<org>--<name>/{blobs,snapshots,refs}
hf() { # repo n256 days
  local r="$D/.cache/huggingface/hub/models--${1//\//--}"
  fill "$r/blobs" "$2" 2 b; mkdir -p "$r/snapshots/$(hex "$1" | cut -c1-40)" "$r/refs"
  hex "$1" | cut -c1-40 > "$r/refs/main"; age "$r" "$3"; }
hf meta-llama/Llama-3.1-8B-Instruct 60 64
hf mistralai/Mistral-7B-v0.3 54 128
hf black-forest-labs/FLUX.1-schnell 92 41

# --- LM Studio: models/<publisher>/<model>/*.gguf
lm() { fill "$D/.lmstudio/models/$1" "$2" 1 q; age "$D/.lmstudio/models/$1" "$3"; }
lm lmstudio-community/DeepSeek-R1-Distill-Qwen-14B-GGUF 34 37
lm lmstudio-community/Qwen3-8B-GGUF 19 12

# --- Xcode: DerivedData, device support, archives
X="$D/Library/Developer/Xcode"
for p in ShopApp-ahdkqz Widgets-bfzlwm ShopAppTests-cuxqpe Onboarding-dpqaxv; do fill "$X/DerivedData/$p" 16 4; done
age "$X/DerivedData" 9
fill "$X/iOS DeviceSupport/17.5.1 (21F90)" 12 0; age "$X/iOS DeviceSupport/17.5.1 (21F90)" 210
fill "$X/iOS DeviceSupport/18.2 (22C152)" 13 0; age "$X/iOS DeviceSupport/18.2 (22C152)" 120
fill "$X/Archives/2026-06-12/ShopApp 3.2.xcarchive" 3 2; age "$X/Archives" 170

# --- package and tool caches (each at the path the CLI falls back to without the tool)
fill "$D/.npm/_cacache/content-v2" 14 6; age "$D/.npm" 2
fill "$D/.cargo/registry/cache" 9 3; fill "$D/.cargo/git/db" 2 4; age "$D/.cargo" 5
fill "$D/Library/Caches/pip/http-v2" 7 5; age "$D/Library/Caches/pip" 30
fill "$D/Library/Caches/Homebrew/downloads" 8 2; age "$D/Library/Caches/Homebrew" 14
fill "$D/Library/Caches/CocoaPods/Pods" 4 6; age "$D/Library/Caches/CocoaPods" 48
fill "$D/.gradle/caches/modules-2" 11 0; age "$D/.gradle" 75
fill "$D/go/pkg/mod/cache" 6 4; age "$D/go" 19
rm -rf "$B"

# --- fake tools: synthetic `docker system df -v` and an `xcrun` that has no simulators
cat > "$FB/docker" <<'EOF'
#!/bin/sh
# synthetic demo: answers like a running Docker Desktop with a few images
case "$1 $2" in
  "version --format") echo "28.1.1" ;;
  "context show") echo "desktop-linux" ;;
  "system df") /bin/cat <<'JSON'
{"Images":[
 {"Containers":"0","CreatedAt":"2026-08-14 10:02:11 -0700 PDT","ID":"sha256:3f1c9a7be2d04c55","Repository":"pytorch/pytorch","Tag":"2.4.0-cuda12.4-cudnn9-devel","SharedSize":"0B","Size":"21.4GB","UniqueSize":"21.4GB"},
 {"Containers":"0","CreatedAt":"2026-09-30 16:40:52 -0700 PDT","ID":"sha256:8b72e0c41f9a6d13","Repository":"shop-web","Tag":"dev","SharedSize":"412MB","Size":"2.31GB","UniqueSize":"1.9GB"},
 {"Containers":"0","CreatedAt":"2026-07-02 09:15:30 -0700 PDT","ID":"sha256:c04d61e9a8b27f55","Repository":"node","Tag":"20","SharedSize":"412MB","Size":"1.12GB","UniqueSize":"708MB"},
 {"Containers":"1","CreatedAt":"2026-05-21 11:11:11 -0700 PDT","ID":"sha256:5e9d0f3a71bc2c88","Repository":"postgres","Tag":"16","SharedSize":"0B","Size":"453MB","UniqueSize":"453MB"},
 {"Containers":"0","CreatedAt":"2026-06-09 18:03:47 -0700 PDT","ID":"sha256:a1b2c3d4e5f60718","Repository":"<none>","Tag":"<none>","SharedSize":"0B","Size":"3.2GB","UniqueSize":"3.2GB"}],
 "Containers":[],
 "Volumes":[{"Name":"shop-web_pgdata","Links":"1","Size":"2.7GB","Mountpoint":"/var/lib/docker/volumes/shop-web_pgdata/_data"}],
 "BuildCache":[
 {"ID":"q1","InUse":"false","Shared":"false","Size":"5.8GB","LastUsedAt":"2026-10-28 09:00:00 +0000 UTC"},
 {"ID":"q2","InUse":"false","Shared":"true","Size":"410MB","LastUsedAt":"2026-11-20 09:00:00 +0000 UTC"}]}
JSON
  ;;
  *) exit 1 ;;
esac
EOF
printf '#!/bin/sh\nexit 1\n' > "$FB/xcrun"
chmod +x "$FB/docker" "$FB/xcrun"
ln -sf "$(command -v git)" "$FB/git"
echo done; du -sh "$D"
