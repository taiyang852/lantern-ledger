"""Generate the 1024x1024 Lantern Ledger app icon."""

from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

SIZE = 1024
OUT = Path(__file__).resolve().parent.parent / "LanternLedger" / "Assets.xcassets" / "AppIcon.appiconset" / "icon-1024.png"

CREAM = (247, 241, 230)
TEAL = (14, 77, 74)
DEEP_TEAL = (9, 54, 52)
GOLD = (232, 176, 75)
AMBER = (255, 204, 112)
PAPER = (255, 249, 235)


def rounded(draw, box, radius, fill):
    draw.rounded_rectangle(box, radius=radius, fill=fill)


def main() -> None:
    icon = Image.new("RGB", (SIZE, SIZE), CREAM)
    draw = ImageDraw.Draw(icon)

    # Soft paper vignette.
    for i in range(12):
        inset = 18 + i * 8
        alpha = 10 - i
        if alpha <= 0:
            continue
        overlay = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
        od = ImageDraw.Draw(overlay)
        od.rounded_rectangle(
            (inset, inset, SIZE - inset, SIZE - inset),
            radius=90,
            outline=(14, 77, 74, alpha * 7),
            width=3,
        )
        icon = Image.alpha_composite(icon.convert("RGBA"), overlay).convert("RGB")
        draw = ImageDraw.Draw(icon)

    # Teal card.
    rounded(draw, (92, 92, SIZE - 92, SIZE - 92), 196, TEAL)
    rounded(draw, (128, 128, SIZE - 128, SIZE - 128), 166, DEEP_TEAL)

    # Lantern glow.
    glow = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse((300, 248, 724, 672), fill=(255, 196, 92, 120))
    glow = glow.filter(ImageFilter.GaussianBlur(90))
    icon = Image.alpha_composite(icon.convert("RGBA"), glow).convert("RGB")
    draw = ImageDraw.Draw(icon)

    # Lantern handle.
    draw.arc((392, 226, 632, 466), 180, 360, fill=GOLD, width=22)

    # Lantern roof.
    draw.polygon([(334, 402), (690, 402), (642, 330), (382, 330)], fill=GOLD)
    draw.rounded_rectangle((318, 396, 706, 438), radius=21, fill=GOLD)

    # Lantern body.
    rounded(draw, (362, 438, 662, 744), 54, PAPER)
    draw.rounded_rectangle((388, 468, 636, 708), radius=34, outline=(215, 162, 68), width=8)

    # Ledger lines inside the lantern.
    for y in (520, 584, 648):
        draw.rounded_rectangle((432, y, 592, y + 12), radius=6, fill=(207, 188, 156))
    draw.rounded_rectangle((432, 492, 536, 504), radius=6, fill=(207, 188, 156))

    # Lantern base.
    draw.rounded_rectangle((330, 728, 694, 776), radius=22, fill=GOLD)
    draw.rounded_rectangle((378, 770, 646, 800), radius=15, fill=(210, 150, 55))

    # Small flame mark.
    draw.polygon([(512, 548), (546, 610), (512, 640), (478, 610)], fill=AMBER)
    draw.ellipse((496, 592, 528, 624), fill=(255, 232, 170))

    # Bottom ledger rule.
    draw.rounded_rectangle((318, 850, 706, 866), radius=8, fill=(190, 145, 58))

    # Ensure the final image is opaque RGB at exactly 1024x1024.
    icon = icon.convert("RGB").resize((SIZE, SIZE), Image.Resampling.LANCZOS)
    OUT.parent.mkdir(parents=True, exist_ok=True)
    icon.save(OUT, format="PNG", optimize=True)
    print(f"wrote {OUT} ({icon.size[0]}x{icon.size[1]}, {icon.mode})")


if __name__ == "__main__":
    main()
