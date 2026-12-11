import sys
from pathlib import Path

from PIL import Image


def main():
    if len(sys.argv) != 5:
        sys.exit("usage: make_gif.py <frames-dir> <out.gif> <fps> <width>")
    frames_dir, out, fps, width = Path(sys.argv[1]), sys.argv[2], float(sys.argv[3]), int(sys.argv[4])
    frames = []
    for path in sorted(frames_dir.glob("*.png")):
        image = Image.open(path).convert("RGB")
        height = round(image.height * width / image.width)
        frames.append(image.resize((width, height), Image.LANCZOS))
    palette = frames[len(frames) // 2].quantize(colors=128, method=Image.MEDIANCUT)
    quantized = [frame.quantize(palette=palette, dither=Image.NONE) for frame in frames]
    quantized[0].save(
        out,
        save_all=True,
        append_images=quantized[1:],
        duration=round(1000 / fps),
        loop=0,
        optimize=True,
    )
    print(f"{len(frames)} frames -> {out} ({Path(out).stat().st_size // 1024}KB)")


if __name__ == "__main__":
    main()
