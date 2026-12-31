#!/bin/bash
# Package only the interpreter, standard library and extensions used offline.
set -eu
out="$1/runtime"
temp=$(mktemp -d)
package() {
    local version=$1 url=$2 hash=$3 pkg="$temp/$1.pkg"
    if [[ -f "${PYTHON_PKG_DIR:-$temp}/${url##*/}" ]]; then
        pkg="${PYTHON_PKG_DIR:-$temp}/${url##*/}"
    else
        curl -fsSL "$url" -o "$pkg"
    fi
    echo "$hash  $pkg" | shasum -a 256 -c -
    pkgutil --expand-full "$pkg" "$temp/$version"
    local src="$temp/$version/Python_Framework.pkg/Payload/Versions/$version"
    local dest="$out/$version" lib="lib/python$version"
    mkdir -p "$dest/bin" "$dest/$lib/lib-dynload"
    cp -f "$src/Resources/Python.app/Contents/MacOS/Python" "$src/bin/python$version"
    for file in Python "bin/python$version" "$lib"/lib-dynload/{_bisect,_blake2,_bz2,_datetime,_decimal,_heapq,_lzma,_md5,_posixsubprocess,_random,_sha1,_sha256,_sha3,_sha512,_struct,_uuid,binascii,fcntl,math,pyexpat,select,zlib}; do
        case "$file" in
            *lib-dynload*) set -- "$src/$file".*.so; file=${1#"$src/"} ;;
        esac
        [[ -f "$src/$file" ]] || continue
        if [[ $version == 3.7 ]]; then
            if [[ $file == bin/* ]]; then
                clang -target x86_64-apple-macos10.8 Native/LegacyPython.c "$dest/Python" -o "$dest/$file"
                install_name_tool -change @loader_path/Python @executable_path/../Python "$dest/$file"
            else
                lipo "$src/$file" -thin x86_64 -output "$dest/$file"
            fi
        else
            cp -f "$src/$file" "$dest/$file"
        fi
        case "$file" in
            Python) install_name_tool -id @loader_path/Python "$dest/$file" ;;
            bin/*) install_name_tool -change "/Library/Frameworks/Python.framework/Versions/$version/Python" @executable_path/../Python "$dest/$file" ;;
        esac
        codesign --force --sign - "$dest/$file" 2>/dev/null
    done
    cp "$src/$lib/LICENSE.txt" "$dest/$lib/"
    python3 - "$src/$lib" "$dest/$lib" <<'PY'
from pathlib import Path
from shutil import copyfile
import sys
src, dst = map(Path, sys.argv[1:])
for path in src.rglob('*.py'):
    rel = path.relative_to(src)
    if len(rel.parts) > 1 and rel.parts[0] not in ('encodings','collections','xml','re','importlib','urllib','json'):
        continue
    (dst/rel).parent.mkdir(exist_ok=True, parents=True)
    copyfile(path, dst/rel)
PY
}
package 3.11 https://www.python.org/ftp/python/3.11.9/python-3.11.9-macos11.pkg b6cfdee2571ca56ee895043ca1e7110fb78a878cee3eb0c21accb2de34d24b55
package 3.7 https://www.python.org/ftp/python/3.7.3/python-3.7.3-macosx10.6.pkg a2e4383ff879011fdad68491d9cce8fd22b1f4e813872b5a7368c576e6d019dd
# plistlib.UID is required by NSKeyedArchiver, including on Mountain Lion.
cp "$out/3.11/lib/python3.11/plistlib.py" "$out/3.7/lib/python3.7/"
