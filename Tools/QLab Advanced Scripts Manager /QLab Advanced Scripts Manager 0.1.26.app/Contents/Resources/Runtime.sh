# Sourced by ManagerBackend.sh. Install versioned, user-local tools atomically.
runtime="$state/runtime/py31216-ff611-$(uname -m)"
fetch_https(){
 /usr/bin/curl -q -gfLSs --proto '=https' --proto-redir '=https' --retry 2 --connect-timeout 20 --max-time 600 -o "$2" "$1"
}
asset(){
 local name=$1 url=$2 expected=$3
 emit INFO Dependencies "Preparing $name"
 if [[ -f "$resources/Offline/$name" ]]; then
  cp "$resources/Offline/$name" "$work/$name"
 else
  fetch_https "$url" "$work/$name" || die "Cannot download $name. Check internet access to GitHub."
 fi
 [[ "$(sha "$work/$name")" == "$expected" ]] || die "Checksum mismatch: $name"
}
install_runtime() (
 set -euo pipefail
 mkdir -p "$state/runtime"
 work=$(mktemp -d "$state/runtime/setup.XXXXXX")
 trap 'rm -rf "$work"' EXIT
 case "$(uname -m)" in
 arm64)
  cpu=aarch64; ff=arm64
  pyhash=608715a9847420a9928bdf8d2fb8138b85fdd688880a5f957c25513160597255
  mhash=8923876afa8db5585022d7860ec7e589af192f441c56793971276d450ed3bbfa
  phash=d986a8ec7b030899fe66a8a288ed809a3543338705a3ce178cfb85869c5d80be ;;
 x86_64)
  cpu=x86_64; ff=x64
  pyhash=c6383b7e07bfda82bde259e716b1a66b57e794601bc883c4a60a14d5685fa995
  mhash=929b375c1182d956c51f7ac25e0b2b0411fb01f6f407aa15c9758efeb4242106
  phash=d4da574d6e2e197bd259b47d69cf262df9e312af24ad960444f6d806d3d4c186 ;;
 *) die "Unsupported processor." ;;
 esac
 asset "python-$cpu.tgz" "https://github.com/astral-sh/python-build-standalone/releases/download/20261215/cpython-3.12.16%2B20261215-$cpu-apple-darwin-install_only_stripped.tar.gz" "$pyhash"
 tar -xzf "$work/python-$cpu.tgz" -C "$work"
 for tool in ffmpeg ffprobe; do
  digest=$mhash
  if [[ "$tool" == ffprobe ]]; then digest=$phash; fi
  name="$tool-darwin-$ff.gz"
  asset "$name" "https://github.com/eugeneware/ffmpeg-static/releases/download/b6.1.1/$name" "$digest"
  gzip -dc "$work/$name" > "$work/python/bin/$tool"
  chmod 700 "$work/python/bin/$tool"
 done
 install -m 700 "$resources/measure-lufs" "$work/python/bin/measure-lufs"
 check_runtime "$work/python"
 mv "$work/python" "$runtime"
)
check_runtime(){
 [[ -x "$1/bin/measure-lufs" ]] &&
 "$1/bin/python3" -IB -c 'import sqlite3, ssl, json, subprocess' &&
 "$1/bin/ffmpeg" -version >/dev/null &&
 "$1/bin/ffprobe" -version >/dev/null || die "Runtime validation failed: $1"
}
ensure_runtime(){
 if [[ -d "$runtime" ]]; then check_runtime "$runtime"; else install_runtime; fi
 emit SUCCESS Dependencies "Python, FFmpeg and FFprobe ready: $runtime/bin"
}
