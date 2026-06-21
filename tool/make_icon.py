"""DEDUX アイコン生成（PIL）。ノワール調＝ダーク背景に金の虫眼鏡＋疑問符。"""
from PIL import Image, ImageDraw
import os

S = 1024
bg = (18, 21, 28)
gold = (216, 180, 90)
crimson = (193, 66, 78)
ink = (232, 230, 223)

img = Image.new("RGBA", (S, S), bg + (255,))
d = ImageDraw.Draw(img)

# 枠（金の細いボーダー）
m = 70
d.rounded_rectangle([m, m, S - m, S - m], radius=120, outline=gold, width=10)

# 虫眼鏡：レンズ円＋持ち手
cx, cy, r = 430, 410, 210
# レンズ外周
d.ellipse([cx - r, cy - r, cx + r, cy + r], outline=gold, width=34)
# レンズ内の淡い面
d.ellipse([cx - r + 30, cy - r + 30, cx + r - 30, cy + r - 30],
          fill=(216, 180, 90, 28))
# 持ち手
import math
ang = math.radians(45)
hx0 = cx + (r - 6) * math.cos(ang)
hy0 = cy + (r - 6) * math.sin(ang)
hx1 = cx + (r + 220) * math.cos(ang)
hy1 = cy + (r + 220) * math.sin(ang)
d.line([hx0, hy0, hx1, hy1], fill=gold, width=58)
d.ellipse([hx1 - 30, hy1 - 30, hx1 + 30, hy1 + 30], fill=gold)

# レンズ内の「?」を緋色で
qx, qy = cx, cy
d.arc([qx - 78, qy - 120, qx + 78, qy + 20], start=160, end=420,
      fill=crimson, width=40)
d.line([qx + 30, qy + 5, qx - 6, qy + 70], fill=crimson, width=40)
d.ellipse([qx - 26, qy + 110, qx + 22, qy + 158], fill=crimson)

os.makedirs(os.path.join(os.path.dirname(__file__), "..", "assets", "icon"),
            exist_ok=True)
out = os.path.join(os.path.dirname(__file__), "..", "assets", "icon",
                   "icon.png")
img.save(out)

# 前景（adaptive 用：余白を多めに、虫眼鏡を中央寄せで再描画）
fg = Image.new("RGBA", (S, S), (0, 0, 0, 0))
df = ImageDraw.Draw(fg)
cx, cy, r = 470, 420, 175
df.ellipse([cx - r, cy - r, cx + r, cy + r], outline=gold, width=30)
hx0 = cx + (r - 6) * math.cos(ang)
hy0 = cy + (r - 6) * math.sin(ang)
hx1 = cx + (r + 180) * math.cos(ang)
hy1 = cy + (r + 180) * math.sin(ang)
df.line([hx0, hy0, hx1, hy1], fill=gold, width=50)
df.ellipse([hx1 - 26, hy1 - 26, hx1 + 26, hy1 + 26], fill=gold)
qx, qy = cx, cy
df.arc([qx - 66, qy - 102, qx + 66, qy + 16], start=160, end=420,
       fill=crimson, width=34)
df.line([qx + 26, qy + 3, qx - 4, qy + 58], fill=crimson, width=34)
df.ellipse([qx - 22, qy + 92, qx + 18, qy + 132], fill=crimson)
fg.save(os.path.join(os.path.dirname(__file__), "..", "assets", "icon",
                     "icon_fg.png"))
print("icons written")
