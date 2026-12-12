# Store thumbnails (1920x1080) from raw Studio frames: caption + logo in the paper style.
# Run: py marketing/thumbnails/make_thumbs.py
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont, ImageEnhance

HERE = Path(__file__).parent
FONT = "C:/Windows/Fonts/impact.ttf"
CREAM, NAVY, YELLOW = (255, 246, 224), (27, 34, 56), (255, 207, 64)

SHOTS = [  # (raw frame, caption, output)
    ("loop_closing_v1.jpg", "CLOSE THE LOOP!", "thumb_1_close_the_loop.png"),
    ("staged_wide_v1.jpg", "TAKE THE WHOLE MAP!", "thumb_2_take_the_map.png"),
    ("staged_cut_v1.jpg", "CUT THEIR TRAIL!", "thumb_3_cut_their_trail.png"),
    ("hero_run_v2.jpg", "LOOP IT. OWN IT.", "thumb_4_hero_run.png"),
    ("hero_turf_v2.jpg", "CLAIM YOUR TURF!", "thumb_5_hero_turf.png"),
]


def text(draw, xy, s, size, fill, anchor):
    f = ImageFont.truetype(FONT, size)
    draw.text(xy, s, font=f, fill=fill, anchor=anchor, stroke_width=max(6, size // 9), stroke_fill=NAVY)


def make(src, caption, out):
    im = Image.open(HERE / src).convert("RGB")
    # cover-fit to 16:9 then scale to 1920x1080
    w, h = im.size
    tw = min(w, h * 16 // 9)
    th = tw * 9 // 16
    im = im.crop(((w - tw) // 2, (h - th) // 2, (w + tw) // 2, (h + th) // 2)).resize((1920, 1080), Image.LANCZOS)
    im = ImageEnhance.Color(im).enhance(1.15)
    d = ImageDraw.Draw(im)
    text(d, (960, 40), caption, 150, CREAM, "mt")
    text(d, (1880, 1040), "TURF LOOP", 90, YELLOW, "rd")
    im.save(HERE / out)
    return out


if __name__ == "__main__":
    for s in SHOTS:
        print("wrote", make(*s))
