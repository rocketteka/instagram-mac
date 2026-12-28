from PIL import Image, ImageDraw

SIZE = 1024
img = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))

# Diagonal warm-to-cool gradient (yellow -> orange -> pink -> purple -> blue),
# similar palette to Instagram's, on an abstract shape (not the actual logo).
stops = [
    (0.00, (254, 218, 117)),
    (0.25, (250, 126, 30)),
    (0.50, (214, 41, 118)),
    (0.75, (150, 47, 191)),
    (1.00, (79, 91, 213)),
]

radius = 220
mask = Image.new("L", (SIZE, SIZE), 0)
mdraw = ImageDraw.Draw(mask)
mdraw.rounded_rectangle([0, 0, SIZE - 1, SIZE - 1], radius=radius, fill=255)

grad = Image.new("RGB", (SIZE, SIZE))
pixels = grad.load()
for y in range(SIZE):
    for x in range(SIZE):
        # diagonal position: top-right (t=0) to bottom-left (t=1)
        t = ((SIZE - 1 - x) + y) / (2 * (SIZE - 1))
        for i in range(len(stops) - 1):
            t0, c0 = stops[i]
            t1, c1 = stops[i + 1]
            if t0 <= t <= t1:
                f = (t - t0) / (t1 - t0) if t1 > t0 else 0
                r = int(c0[0] + (c1[0] - c0[0]) * f)
                g = int(c0[1] + (c1[1] - c0[1]) * f)
                b = int(c0[2] + (c1[2] - c0[2]) * f)
                pixels[x, y] = (r, g, b)
                break

img.paste(grad, (0, 0), mask)

# Simple generic aperture/ring glyph in the center (not a camera-app-specific logo)
draw = ImageDraw.Draw(img)
cx, cy = SIZE // 2, SIZE // 2
outer_r = 260
ring_width = 46
draw.ellipse(
    [cx - outer_r, cy - outer_r, cx + outer_r, cy + outer_r],
    outline=(240, 242, 245, 255),
    width=ring_width,
)
dot_r = 34
draw.ellipse(
    [cx - dot_r, cy - dot_r, cx + dot_r, cy + dot_r],
    fill=(240, 242, 245, 255),
)

img.save("AppIcon_1024.png")
print("saved")
