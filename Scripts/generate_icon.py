import math
from PIL import Image, ImageDraw, ImageFilter

SIZE = 1024
CENTER = SIZE // 2

# 1. Deep temporal navy-indigo radial background
img = Image.new("RGBA", (SIZE, SIZE), (10, 16, 36, 255))
bg = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
bg_draw = ImageDraw.Draw(bg)
for r in range(540, 0, -4):
    t = 1.0 - (r / 540.0)
    c_r = int(12 + 24 * (t ** 1.6))
    c_g = int(22 + 68 * (t ** 1.6))
    c_b = int(48 + 115 * (t ** 1.6))
    bg_draw.ellipse((CENTER - r, CENTER - r, CENTER + r, CENTER + r), fill=(c_r, c_g, c_b, 255))
img = Image.alpha_composite(img, bg)

# 2. Soft cyan aura glow behind the Time Gear
glow = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
glow_draw = ImageDraw.Draw(glow)
glow_draw.ellipse((CENTER - 370, CENTER - 370, CENTER + 370, CENTER + 370), fill=(45, 225, 245, 95))
glow = glow.filter(ImageFilter.GaussianBlur(55))
img = Image.alpha_composite(img, glow)

# 3. Draw the 8 signature Time Gear teeth & crystalline cyan body
gear_layer = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
g_draw = ImageDraw.Draw(gear_layer)

NUM_TEETH = 8
OUTER_R = 395
INNER_R = 305
TOOTH_HALF_ANGLE = math.radians(13.5)
BASE_HALF_ANGLE = math.radians(17.5)

poly_points = []
for i in range(NUM_TEETH):
    theta = (2 * math.pi * i / NUM_TEETH) - math.pi / 2
    angles_radii = [
        (theta - BASE_HALF_ANGLE, INNER_R),
        (theta - TOOTH_HALF_ANGLE, OUTER_R),
        (theta + TOOTH_HALF_ANGLE, OUTER_R),
        (theta + BASE_HALF_ANGLE, INNER_R),
    ]
    for a, rad in angles_radii:
        poly_points.append((CENTER + rad * math.cos(a), CENTER + rad * math.sin(a)))

# Outer glowing cyan crystal silhouette
g_draw.polygon(poly_points, fill=(32, 205, 232, 255))

# Inner faceted lighter cyan highlight polygon
inner_poly = []
for i in range(NUM_TEETH):
    theta = (2 * math.pi * i / NUM_TEETH) - math.pi / 2
    for a, rad in [
        (theta - math.radians(15), INNER_R - 18),
        (theta - math.radians(10.5), OUTER_R - 22),
        (theta + math.radians(10.5), OUTER_R - 22),
        (theta + math.radians(15), INNER_R - 18),
    ]:
        inner_poly.append((CENTER + rad * math.cos(a), CENTER + rad * math.sin(a)))
g_draw.polygon(inner_poly, fill=(105, 242, 255, 255))

# Facet highlight lines across each tooth
for i in range(NUM_TEETH):
    theta = (2 * math.pi * i / NUM_TEETH) - math.pi / 2
    p1 = (CENTER + 170 * math.cos(theta), CENTER + 170 * math.sin(theta))
    p2 = (CENTER + (OUTER_R - 12) * math.cos(theta), CENTER + (OUTER_R - 12) * math.sin(theta))
    g_draw.line([p1, p2], fill=(215, 252, 255, 190), width=6)

# 4. Concentric metallic gold & bright turquoise rings
g_draw.ellipse((CENTER - 255, CENTER - 255, CENTER + 255, CENTER + 255), fill=(218, 168, 54, 255))
g_draw.ellipse((CENTER - 235, CENTER - 235, CENTER + 235, CENTER + 235), fill=(248, 206, 92, 255))
g_draw.ellipse((CENTER - 210, CENTER - 210, CENTER + 210, CENTER + 210), fill=(28, 178, 212, 255))
g_draw.ellipse((CENTER - 185, CENTER - 185, CENTER + 185, CENTER + 185), fill=(118, 245, 255, 255))

# Inner golden hub ring
g_draw.ellipse((CENTER - 135, CENTER - 135, CENTER + 135, CENTER + 135), fill=(224, 172, 56, 255))
g_draw.ellipse((CENTER - 118, CENTER - 118, CENTER + 118, CENTER + 118), fill=(252, 214, 102, 255))

# 5. Cut out the central axle hole so background shows cleanly through
hole_mask = Image.new("L", (SIZE, SIZE), 255)
m_draw = ImageDraw.Draw(hole_mask)
m_draw.ellipse((CENTER - 76, CENTER - 76, CENTER + 76, CENTER + 76), fill=0)

gear_cut = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
gear_cut.paste(gear_layer, (0, 0), mask=hole_mask)

# Subtle drop shadow under the gear
shadow = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
s_draw = ImageDraw.Draw(shadow)
s_draw.polygon([(x, y + 14) for x, y in poly_points], fill=(4, 10, 24, 160))
shadow = shadow.filter(ImageFilter.GaussianBlur(18))

final = Image.alpha_composite(img, shadow)
final = Image.alpha_composite(final, gear_cut)

# Inner golden bevel rim around the center cutout hole
f_draw = ImageDraw.Draw(final)
f_draw.ellipse((CENTER - 82, CENTER - 82, CENTER + 82, CENTER + 82), outline=(190, 140, 38, 255), width=8)

# Save solid RGB PNG (Apple requires no alpha channel on AppIcon)
out_path = "Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png"
final.convert("RGB").save(out_path, "PNG")
print(f"Generated {out_path}")
