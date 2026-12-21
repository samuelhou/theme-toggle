#!/usr/bin/env python3
"""生成 app.ico（256px 起，含 16/20/24/32/40/48/64/128/256 各尺寸）。"""
import math

from PIL import Image, ImageChops, ImageDraw

S = 1024  # 超采样画布
CX = CY = S // 2


def circle_mask(box, size=S):
    m = Image.new("L", (size, size), 0)
    ImageDraw.Draw(m).ellipse(box, fill=255)
    return m


def draw_icon() -> Image.Image:
    img = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)

    pad, radius = 56, 200
    d.rounded_rectangle([pad, pad, S - pad, S - pad], radius=radius, fill=(28, 28, 31, 255))
    d.rounded_rectangle([pad, pad, S - pad, S - pad], radius=radius,
                        outline=(74, 74, 80, 255), width=10)

    r = 296
    # 右半：深色月面底圆
    d.ellipse([CX - r, CY - r, CX + r, CY + r], fill=(56, 56, 62, 255))

    # 左半：黄色太阳 + 八道光芒，只保留左半
    sun = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    ds = ImageDraw.Draw(sun)
    ds.ellipse([CX - r, CY - r, CX + r, CY + r], fill=(255, 205, 74, 255))
    for i in range(8):
        a = math.radians(i * 45 + 22.5)
        x1, y1 = CX + math.cos(a) * (r + 40), CY + math.sin(a) * (r + 40)
        x2, y2 = CX + math.cos(a) * (r + 112), CY + math.sin(a) * (r + 112)
        ds.line([x1, y1, x2, y2], fill=(255, 205, 74, 255), width=36)

    left_half = Image.new("L", (S, S), 0)
    ImageDraw.Draw(left_half).rectangle([0, 0, CX - 4, S], fill=255)
    sun.putalpha(ImageChops.multiply(sun.split()[3], left_half))
    img = Image.alpha_composite(img, sun)

    # 中缝
    d = ImageDraw.Draw(img)
    d.rectangle([CX - 5, CY - r, CX + 5, CY + r], fill=(28, 28, 31, 255))

    # 右半：白色弯月（大圆减小圆）
    moon = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    ImageDraw.Draw(moon).ellipse([CX + 110 - 195, CY - 195, CX + 110 + 195, CY + 195],
                                 fill=(237, 239, 244, 255))
    cut = circle_mask([CX + 30 - 172, CY - 25 - 172, CX + 30 + 172, CY - 25 + 172])
    moon.putalpha(ImageChops.multiply(moon.split()[3], ImageChops.invert(cut)))
    img = Image.alpha_composite(img, moon)

    return img


def main():
    big = draw_icon()
    sizes = [16, 20, 24, 32, 40, 48, 64, 128, 256]
    imgs = [big.resize((s, s), Image.LANCZOS) for s in sizes]
    imgs[-1].save("app.ico", format="ICO", sizes=[(s, s) for s in sizes])
    imgs[-1].save("preview_256.png")
    imgs[3].save("preview_32.png")


if __name__ == "__main__":
    main()
