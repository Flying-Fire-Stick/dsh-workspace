#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
生成外接显示器 (SGT0000 / HDMI 1080p@240) 的 ICC 色彩配置文件。

依据: 显示器 EDID 声明的 CIE1931 xy 色度坐标 + 伽马
  R (0.6396, 0.3301)  G (0.2598, 0.6504)  B (0.1504, 0.0596)
  W (0.3135, 0.3291)  gamma 2.20

输出 ICC v2.1 mntr / RGB / XYZ 矩阵+曲线型配置文件:
  - 白点写入 D65 附近实测值 (与 Microsoft sRGB 配置文件的习惯一致)
  - 三原色色料经 Bradford 色适应到 D50 PCS
"""

import struct
import os

D50 = (0.96420, 1.0, 0.82490)

BRADFORD = (
    (0.8951, 0.2664, -0.1614),
    (-0.7502, 1.7135, 0.0367),
    (0.0389, -0.0685, 1.0296),
)


def xyY_to_XYZ(x, y, Y=1.0):
    return (x * Y / y, Y, (1.0 - x - y) * Y / y)


def mat_mul(A, B):
    return [[sum(A[i][k] * B[k][j] for k in range(3)) for j in range(3)] for i in range(3)]


def mat_vec(A, v):
    return [sum(A[i][k] * v[k] for k in range(3)) for i in range(3)]


def mat_inv(m):
    a, b, c = m[0]
    d, e, f = m[1]
    g, h, i = m[2]
    det = a * (e * i - f * h) - b * (d * i - f * g) + c * (d * h - e * g)
    return [
        [(e * i - f * h) / det, (c * h - b * i) / det, (b * f - c * e) / det],
        [(f * g - d * i) / det, (a * i - c * g) / det, (c * d - a * f) / det],
        [(d * h - e * g) / det, (b * g - a * h) / det, (a * e - b * d) / det],
    ]


def bradford(src_w, dst_w):
    """返回把 src 白点适应到 dst 白点的 3x3 矩阵"""
    M = [[BRADFORD[i][j] for j in range(3)] for i in range(3)]
    Mi = mat_inv(M)
    s = mat_vec(M, list(src_w))
    d = mat_vec(M, list(dst_w))
    scale = [[d[0] / s[0], 0, 0], [0, d[1] / s[1], 0], [0, 0, d[2] / s[2]]]
    return mat_mul(Mi, mat_mul(scale, M))


def s15(v):
    return struct.pack(">i", int(round(v * 65536.0)))


def xyz_tag(v):
    return b"XYZ " + b"\x00" * 4 + s15(v[0]) + s15(v[1]) + s15(v[2])


def desc_tag(text):
    ascii_bytes = text.encode("ascii", "replace") + b"\x00"
    payload = (
        b"desc" + b"\x00" * 4
        + struct.pack(">I", len(ascii_bytes)) + ascii_bytes
        + struct.pack(">I", 0)          # unicode language code
        + struct.pack(">I", 0)          # unicode count
        + struct.pack(">H", 0)          # scriptcode code
        + b"\x00"                       # scriptcode count
        + b"\x00" * 67                  # scriptcode string
    )
    return payload


def text_tag(sig, text):
    ascii_bytes = text.encode("ascii", "replace") + b"\x00"
    return sig + b"\x00" * 4 + struct.pack(">I", len(ascii_bytes)) + ascii_bytes


def curve_tag(gamma):
    return b"curv" + b"\x00" * 4 + struct.pack(">I", 1) + struct.pack(">H", int(round(gamma * 256.0)))


def build(prim, white, gamma, description, copyright_text, path):
    Xr = xyY_to_XYZ(*prim["R"])
    Xg = xyY_to_XYZ(*prim["G"])
    Xb = xyY_to_XYZ(*prim["B"])
    W = xyY_to_XYZ(*white)

    M = [[Xr[0], Xg[0], Xb[0]],
         [Xr[1], Xg[1], Xb[1]],
         [Xr[2], Xg[2], Xb[2]]]
    S = mat_vec(mat_inv(M), list(W))
    Mscaled = [[M[i][j] * S[j] for j in range(3)] for i in range(3)]

    C = bradford(W, D50)
    M50 = mat_mul(C, Mscaled)
    rXYZ = [M50[i][0] for i in range(3)]
    gXYZ = [M50[i][1] for i in range(3)]
    bXYZ = [M50[i][2] for i in range(3)]

    tags = {}
    tags[b"desc"] = desc_tag(description)
    tags[b"cprt"] = text_tag(b"cprt", copyright_text)
    tags[b"wtpt"] = xyz_tag(W)
    tags[b"rXYZ"] = xyz_tag(rXYZ)
    tags[b"gXYZ"] = xyz_tag(gXYZ)
    tags[b"bXYZ"] = xyz_tag(bXYZ)
    tags[b"rTRC"] = curve_tag(gamma)
    tags[b"gTRC"] = curve_tag(gamma)
    tags[b"bTRC"] = curve_tag(gamma)
    tags[b"chad"] = (
        b"sf32" + b"\x00" * 4
        + b"".join(s15(C[i][j]) for i in range(3) for j in range(3))
    )

    sigs = sorted(tags.keys())
    count = len(sigs)
    header_size = 128
    table_size = 4 + 12 * count
    offset = header_size + table_size
    entries = []
    blob = b""
    for sig in sigs:
        data = tags[sig]
        pad = (-offset) % 4
        offset += pad
        blob += b"\x00" * pad
        entries.append((sig, offset, len(data)))
        blob += data
        offset += len(data)
    total_size = offset
    pad_end = (-total_size) % 4
    blob += b"\x00" * pad_end
    total_size += pad_end

    header = bytearray(128)
    struct.pack_into(">I", header, 0, total_size)
    header[4:8] = b"Lino"                    # CMM
    header[8] = 2                            # major
    header[9] = 0x10                         # minor 1.0
    header[12:16] = b"mntr"
    header[16:20] = b"RGB "
    header[20:24] = b"XYZ "
    struct.pack_into(">H", header, 24, 2026)
    struct.pack_into(">H", header, 26, 11)
    struct.pack_into(">H", header, 28, 24)
    struct.pack_into(">H", header, 30, 22)
    struct.pack_into(">H", header, 32, 0)
    struct.pack_into(">H", header, 34, 0)
    header[36:40] = b"acsp"
    header[40:44] = b"MSFT"
    struct.pack_into(">I", header, 44, 0)     # flags
    header[48:52] = b"DSH "
    struct.pack_into(">I", header, 52, 0x53475430)   # 'SGT0' as model
    header[56:64] = b"\x00" * 8               # attributes
    struct.pack_into(">I", header, 64, 0)     # rendering intent: perceptual
    header[68:72] = s15(D50[0])
    header[72:76] = s15(D50[1])
    header[76:80] = s15(D50[2])
    header[80:84] = b"DSH "
    header[84:100] = b"\x00" * 16             # profile ID (未计算)
    header[100:128] = b"\x00" * 28

    table = struct.pack(">I", count)
    for sig, off, size in entries:
        table += sig + struct.pack(">II", off, size)

    data = bytes(header) + table + blob
    assert len(data) == total_size, (len(data), total_size)
    with open(path, "wb") as f:
        f.write(data)

    # 反算实际色域面积用于报告
    def xy(v):
        s = sum(v)
        return (v[0] / s, v[1] / s)

    def area(a, b, c):
        return abs(a[0] * (b[1] - c[1]) + b[0] * (c[1] - a[1]) + c[0] * (a[1] - b[1])) / 2.0

    def unadapt(v):
        return mat_vec(mat_inv(C), v)

    pR, pG, pB = xy(unadapt(rXYZ)), xy(unadapt(gXYZ)), xy(unadapt(bXYZ))
    a = area(pR, pG, pB)
    return {
        "path": path,
        "size": total_size,
        "primaries": {"R": pR, "G": pG, "B": pB},
        "white": (W[0] / sum(W), W[1] / sum(W)),
        "area": a,
        "srgb_ratio": a / 0.112050 * 100.0,
        "p3_ratio": a / 0.152000 * 100.0,
    }


EDID_PRIM = {
    "R": (0.6396, 0.3301),
    "G": (0.2598, 0.6504),
    "B": (0.1504, 0.0596),
}
EDID_WHITE = (0.3135, 0.3291)
SRGB_PRIM = {
    "R": (0.6400, 0.3300),
    "G": (0.3000, 0.6000),
    "B": (0.1500, 0.0600),
}
SRGB_WHITE = (0.3127, 0.3290)

OUT = os.path.dirname(os.path.abspath(__file__))

specs = [
    ("SGT0000-EDID-Native-g2.2.icm", EDID_PRIM, EDID_WHITE, 2.2,
     "DSH ext monitor SGT0000 native gamut g2.2 (EDID derived)",
     "No measurement: derived from monitor EDID chromaticity"),
    ("SGT0000-EDID-Native-g2.4.icm", EDID_PRIM, EDID_WHITE, 2.4,
     "DSH ext monitor SGT0000 native gamut g2.4 (EDID derived)",
     "No measurement: derived from monitor EDID chromaticity"),
    ("SGT0000-sRGB-g2.2.icm", SRGB_PRIM, SRGB_WHITE, 2.2,
     "DSH ext monitor SGT0000 sRGB reference g2.2",
     "Standard sRGB primaries, no measurement"),
]

results = []
for name, prim, white, gamma, desc, cprt in specs:
    results.append(build(prim, white, gamma, desc, cprt, os.path.join(OUT, name)))

for r in results:
    print("=" * 70)
    print("生成: %s  (%d 字节)" % (os.path.basename(r["path"]), r["size"]))
    for k in "RGB":
        print("  %s 原色 xy: x=%.4f y=%.4f" % (k, r["primaries"][k][0], r["primaries"][k][1]))
    print("  白点 xy : x=%.4f y=%.4f" % r["white"])
    print("  色域面积: %.6f  = sRGB 的 %.1f%% / DCI-P3 的 %.1f%%" % (r["area"], r["srgb_ratio"], r["p3_ratio"]))
