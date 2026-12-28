"""Project-local, non-overwriting media operations for QLab Recalls."""
import filecmp
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
from tempfile import TemporaryDirectory


def run(args):
    p = subprocess.run(args, capture_output=True, text=True)
    if p.returncode:
        raise RuntimeError(p.stderr.strip() or p.stdout.strip() or f"{args[0]} failed")
    return p.stdout


def same(a, b):
    return b.is_file() and not b.is_symlink() and filecmp.cmp(a, b, shallow=False)


def publish(staged, destination):
    """Link exclusively on the destination volume. Never replace a racing writer."""
    index = 1
    while True:
        candidate = destination if index == 1 else destination.with_name(
            f"{destination.stem} ({index}){destination.suffix}")
        try:
            os.link(staged, candidate)
            return candidate
        except FileExistsError:
            if same(staged, candidate):
                return candidate
            index += 1
        except OSError as err:
            # FAT/exFAT may lack hard links. Exclusive open preserves existing files.
            import errno
            if err.errno not in (errno.EPERM, errno.ENOTSUP, errno.EOPNOTSUPP):
                raise
            try:
                out = candidate.open("xb")
            except FileExistsError:
                if same(staged, candidate):
                    return candidate
                index += 1
                continue
            try:
                with out, staged.open("rb") as stream:
                    shutil.copyfileobj(stream, out)
                if not same(staged, candidate):
                    raise IOError("Verification failed")
                return candidate
            except BaseException:
                candidate.unlink(missing_ok=True)
                raise


def transfer(src, folder):
    folder.mkdir(exist_ok=True, parents=True)
    dest = folder / src.name
    if same(src, dest):
        return dest
    with TemporaryDirectory(dir=folder) as tmp:
        staged = Path(tmp) / src.name
        shutil.copy2(src, staged)
        if not same(src, staged):
            raise IOError("Source changed during copy")
        return publish(staged, dest)


def media_folder(root, kind):
    if not root.is_dir():
        raise ValueError("Save the workspace first")
    name = "audio" if kind.lower() == "audio" else "video"
    matches = [p for p in root.iterdir() if p.name.lower() == name and p.is_dir()]
    if len(matches) > 1:
        raise ValueError(f"Ambiguous media directory: {name}")
    folder = matches[0] if matches else root / name
    folder.mkdir(exist_ok=True)
    return folder


def probe(src):
    return json.loads(run(["ffprobe", "-v", "error", "-show_streams", "-of", "json", src]))["streams"]


def audio_args(fmt, bits, rate):
    codec = {"wav": f"pcm_{'u8' if bits==8 else 's'+str(bits)+'le'}",
             "aif": "pcm_s8" if bits == 8 else f"pcm_s{bits}be",
             "flac": "flac", "alac": "alac", "mp3": "libmp3lame",
             "aac": "aac", "m4a": "aac", "ogg": "libvorbis", "opus": "libopus"}.get(fmt)
    if not codec:
        raise ValueError("Unsupported audio format: " + fmt)
    flags = ["-c:a", codec]
    if fmt in ("flac", "alac"):
        flags += ["-sample_fmt", ("s16" if bits <= 16 else "s32") + ("p" if fmt == "alac" else "")]
    if rate != "auto":
        flags += ["-ar", rate]
    return flags


def apple_audio(src, dst, fmt, depth, rate):
    types = {"wav": ("WAVE", "LEI"), "aif": ("AIFF", "BEI"), "alac": ("m4af", "alac"),
             "m4a": ("m4af", "aac"), "aac": ("adts", "aac"), "flac": ("flac", "flac")}
    if fmt not in types:
        raise ValueError("Choose FFmpeg for " + fmt)
    container, codec = types[fmt]
    if fmt in ("wav", "aif"):
        codec += str(depth)
    if rate != "auto":
        codec += "@" + rate
    run(["/usr/bin/afconvert", "-f", container, "-d", codec, src, dst])


def convert(src, root, mode, fmt, engine, rate, depth, cue_kind):
    mode, fmt, engine = mode.upper(), fmt.lower(), engine.lower()
    if mode == "AUTO":
        mode = cue_kind.upper()
    if engine not in ("auto", "afconvert", "ffmpeg"):
        raise ValueError("Invalid engine")
    if rate != "auto" and not (rate.isdigit() and 8000 <= int(rate) <= 384000):
        raise ValueError("Invalid sample rate")
    if depth not in ("auto", "8", "16", "24", "32"):
        raise ValueError("Invalid bit depth")
    if fmt == "aiff":
        fmt = "aif"
    if mode == "AUDIO" and not shutil.which("ffprobe") and engine != "ffmpeg":
        info = run(["/usr/bin/afinfo", src])
        bit = re.search(r'\b(8|16|24|32)\s*bits?', info, re.I)
        streams = [{"codec_type":"audio","index":0,"bits_per_sample":bit.group(1) if bit else 0}]
    else:
        streams = probe(src)
    kinds = {"AUDIO":["audio"], "VIDEO":["video"], "EXTRACT_AUDIO":["audio"],
             "EXTRACT_VIDEO":["video"], "EXTRACT_SUBTITLES":["subtitle"],
             "DEMUX":["audio","video","subtitle"]}
    selected = [s for s in streams if s["codec_type"] in kinds[mode]
                and not s.get("disposition", {}).get("attached_pic")]
    if mode in ("AUDIO", "VIDEO"):
        selected = selected[:1]
    if not selected:
        raise ValueError("No matching media streams")
    if engine == "afconvert" and mode != "AUDIO":
        raise ValueError("Select AUTO or FFmpeg for video and stream extraction")
    results = []
    for stream in selected:
        kind, idx = stream["codec_type"], stream["index"]
        folder = media_folder(root, kind)
        suffix = "" if mode in ("AUDIO","VIDEO") else f" - {kind} {idx+1}"
        outfmt = fmt
        if kind == "subtitle":
            outfmt = "sup" if stream.get("codec_name") == "hdmv_pgs_subtitle" else "srt"
        elif mode == "DEMUX" or fmt == "auto":
            outfmt = "wav" if kind == "audio" else "mov"
        if kind == "video" and outfmt not in ("mov","mp4","mkv","webm"):
            raise ValueError("Choose mov, mp4, mkv or webm")
        bits = int(stream.get("bits_per_raw_sample") or 0) or int(stream.get("bits_per_sample") or 0)
        bits = bits if bits in (8,16,24,32) else 24
        if depth != "auto":
            bits = int(depth)
        ext = "m4a" if outfmt == "alac" else outfmt
        if not re.fullmatch("[a-z0-9]+", ext):
            raise ValueError("Invalid format")
        dest = folder / (src.stem + suffix + "." + ext)
        with TemporaryDirectory(dir=folder) as tmp:
            temp = Path(tmp) / dest.name
            use_apple = mode == "AUDIO" and engine != "ffmpeg"
            if use_apple:
                try:
                    apple_audio(src, temp, outfmt, bits, rate)
                    if not temp.stat().st_size:
                        raise RuntimeError("Empty afconvert output")
                except (RuntimeError, ValueError, OSError):
                    if engine == "afconvert":
                        raise
                    temp.unlink(missing_ok=True)
                    use_apple = False
            if not use_apple:
                cmd = ["ffmpeg","-nostdin","-v","error","-n","-i",src,"-map",f"0:{idx}"]
                if kind == "audio":
                    cmd += audio_args(outfmt, bits, rate)
                elif kind == "video":
                    if mode == "VIDEO":
                        cmd += ["-map","0:a?", "-c:a","libopus" if ext=="webm" else "aac"]
                    cmd += ["-c:v","libvpx-vp9" if ext=="webm" else "libx264"]
                else:
                    cmd += ["-c:s","copy" if ext=="sup" else "srt"]
                run(cmd+[temp])
            if not temp.stat().st_size:
                raise ValueError("No data in stream")
            if shutil.which("ffprobe") and not any(s["codec_type"]==kind for s in probe(temp)):
                raise ValueError("Output stream verification failed")
            results.append((kind, publish(temp,dest)))
    return results


def main(op, source, directory, *args):
    src, root = Path(source), Path(directory)
    if not src.is_file() or not src.is_absolute() or not root.is_absolute():
        raise ValueError("Select a local file and save the workspace")
    if any(ch in source + directory for ch in "\r\n\t"):
        raise ValueError("Unsupported control character in path")
    if op == "copy":
        print(transfer(src, media_folder(root,args[0]) if args else root))
    elif op == "analysis":
        print(convert(src, root, "AUDIO","wav","auto","auto","auto","Audio")[0][1])
    elif op == "convert":
        for kind, path in convert(src, root, *args):
            print(kind+"\t"+str(path))
    else:
        raise ValueError("Unknown operation")


if __name__ == "__main__":
    try:
        main(*sys.argv[1:])
    except Exception as error:
        sys.exit(str(error))
