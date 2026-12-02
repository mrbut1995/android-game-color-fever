#!/usr/bin/env python3
"""Sinh SVG placeholder của 8 khối (mockup BLK-5 bộ A, happy theo BLK-2, scared có giọt mồ hôi).

Mọi SVG dùng chung viewBox vuông nên các lớp (thân, mặt, mắt) xếp chồng khít nhau trong một ô vuông:
  block_N.svg            khối đầy đủ (thân + mặt + mắt), dùng cho ghost, bắn, Dock
  block_N_dmg.svg        khối hư hại (nứt, mắt nheo)
  block_N_body.svg       chỉ thân
  block_N_face.svg       lông mày + miệng lúc bình thường
  block_N_eyes.svg       hai mắt chấm (chớp/liếc)
  block_N_face_happy.svg khuôn mặt vui đầy đủ (mắt cười, má hồng, miệng mở)
  block_N_face_scared.svg khuôn mặt sợ đầy đủ (mắt to, miệng tròn, giọt mồ hôi)
Chạy: python3 tools/gen_block_svgs.py
"""
import os
import re

OUT = os.path.join(os.path.dirname(__file__), '..', 'assets', 'images-placeholder', 'blocks')
VB = '0.415 0 83.17 83.17'
BH = 71.17
# mã 1..8: Đỏ, Xanh dương, Tím, Vàng, Cam, Xanh lá, Trắng, Đen
COLORS = {
    1: dict(b='#FFA8A8', l='#D1636E', f='#3B0E17', brow='M23 27.5 L30.5 30.5', mouth='omega'),
    2: dict(b='#9CCBFF', l='#5F90D1', f='#0E2340', brow='M23.5 29 L30.5 28.5', mouth='smile'),
    3: dict(b='#CDB3FF', l='#8F6FD1', f='#2A1247', brow='M23 30.5 L30.5 29', mouth='smirk'),
    4: dict(b='#FFE08A', l='#D9A94A', f='#3D2A06', brow='M23.5 29 Q27 25.5 30.5 28', mouth='wide'),
    5: dict(b='#FFBE8A', l='#D98A52', f='#40200A', brow='M22.5 26 L30.5 31', mouth='flat'),
    6: dict(b='#A6EBC0', l='#5FB887', f='#0E3320', brow='M23 30 L30.5 27.5', mouth='o'),
    7: dict(b='#FBF6FF', l='#C9BCD3', f='#3A2F45', brow='M23 29 L30.5 29', browR='M53.5 27 Q57 23.5 61 27', mouth='wide'),
    8: dict(b='#6E6A80', l='#3F3B52', f='#F5EFFF', brow='M22.5 26 L30.5 30', bw=3.2, mouth='frown'),
}


def rr(x, y, w, h, r):
    return (f'M{x + r} {y}H{x + w - r}A{r} {r} 0 0 1 {x + w} {y + r}V{y + h - r}A{r} {r} 0 0 1 {x + w - r} {y + h}'
            f'H{x + r}A{r} {r} 0 0 1 {x} {y + h - r}V{y + r}A{r} {r} 0 0 1 {x + r} {y}Z')


def mir(path):
    count = [0]

    def f(m):
        n = float(m.group())
        i = count[0]
        count[0] += 1
        return f'{84 - n:g}' if i % 2 == 0 else m.group()
    return re.sub(r'-?\d+\.?\d*', f, path)


def stroke(f, w):
    return f'stroke="{f}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round" fill="none"'


def brows(c, left, right=None, dy=0.0):
    f, w = c['f'], c.get('bw', 2.6)
    g = f'<path d="{left}" {stroke(f, w)}/><path d="{right or mir(left)}" {stroke(f, w)}/>'
    return f'<g transform="translate(0 {dy})">{g}</g>' if dy else g


def dot(f, x, y, r=2.8):
    return f'<circle cx="{x}" cy="{y}" r="{r}" fill="{f}"/>'


MOUTH = {
    'omega': lambda f: f'<path d="M36.5 44.5 Q39.2 49.5 42 45 Q44.8 49.5 47.5 44.5" {stroke(f, 2.4)}/>',
    'smile': lambda f: f'<path d="M38 45.5 Q42 49.5 46 45.5" {stroke(f, 2.4)}/>',
    'smirk': lambda f: f'<path d="M38 46.5 Q42 47.5 47 43.5" {stroke(f, 2.4)}/>',
    'wide': lambda f: f'<path d="M36.5 44 Q42 51.5 47.5 44" {stroke(f, 2.4)}/>',
    'flat': lambda f: f'<path d="M37.5 46 H46.5" {stroke(f, 2.4)}/>',
    'o': lambda f: f'<circle cx="42" cy="46.5" r="2.4" {stroke(f, 2.2)}/>',
    'frown': lambda f: f'<path d="M37 48 Q42 44.5 47 48" {stroke(f, 2.4)}/>',
}


def idle_face(c):
    return brows(c, c['brow'], c.get('browR')) + MOUTH[c['mouth']](c['f'])


def idle_eyes(c):
    return dot(c['f'], 27, 35.5) + dot(c['f'], 57, 35.5)


def happy_face(c):
    f = c['f']
    return (brows(c, 'M23 26.5 Q27 23.5 30.5 26', 'M61 26.5 Q57 23.5 53.5 26') +
            f'<path d="M23.5 38 Q27 31.5 30.5 38" {stroke(f, 2.8)}/><path d="M53.5 38 Q57 31.5 60.5 38" {stroke(f, 2.8)}/>'
            '<circle cx="19" cy="42.5" r="4" fill="#FF6F8F" opacity=".32"/><circle cx="65" cy="42.5" r="4" fill="#FF6F8F" opacity=".32"/>'
            f'<path d="M36 43.2 Q42 55 48 43.2Z" fill="{f}"/><path d="M39.2 49.6 Q42 46.8 44.8 49.6 Q42 52.6 39.2 49.6Z" fill="#FF8FA8"/>')


def scared_face(c):
    f = c['f']
    return (brows(c, 'M22.5 31 L30.5 27.5') + dot(f, 27, 35.5, 3.4) + dot(f, 57, 35.5, 3.4) + MOUTH_O(f) +
            '<path d="M69 13 Q74 21 69 25 Q64 21 69 13Z" fill="#9AD8FF" stroke="#4C9FD6" stroke-width="1.2"/>')


def MOUTH_O(f):
    return f'<circle cx="42" cy="46.5" r="2.4" {stroke(f, 2.2)}/>'


def dmg_face(c, clip):
    f = c['f']
    return (brows(c, 'M22.5 25.5 L30.5 31') +
            f'<path d="M24 36 H30.5" {stroke(f, 2.7)}/><path d="M53.5 36 H60" {stroke(f, 2.7)}/>'
            f'<path d="M36.5 48 q2.5 -3 5.5 0 t5.5 0" {stroke(f, 2.4)}/>'
            f'<g clip-path="url(#{clip})"><path d="M54 0 L49 14 L56 24 L49 37" {stroke(f, 2)} opacity=".5"/>'
            f'<path d="M49 14 L40 17.5 M56 24 L65 28" {stroke(f, 1.5)} opacity=".4"/></g>')


def mix(h, t, w):
    a = [int(h[i:i + 2], 16) for i in (1, 3, 5)]
    b = [int(t[i:i + 2], 16) for i in (1, 3, 5)]
    return '#' + ''.join(f'{round(x + (y - x) * w):02X}' for x, y in zip(a, b))


def svg(inner, defs=''):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="88" height="88" viewBox="{VB}">'
            f'<defs>{defs}</defs>{inner}</svg>\n')


def body(c, clip, damaged=False):
    b, l = c['b'], c['l']
    if damaged:
        b, l = mix(b, '#A98E8E', 0.28), mix(l, '#7A6262', 0.25)
    shape = rr(5, 0, 74, BH, 19)
    return (f'<path d="{rr(5, 12, 74, BH, 19)}" fill="{l}"/><path d="{shape}" fill="{b}"/>'
            f'<g clip-path="url(#{clip})"><path d="{shape + rr(5, -4, 74, BH, 19)}" fill-rule="evenodd" fill="{l}" fill-opacity=".3"/>'
            f'<path d="{shape + rr(5, 3, 74, BH, 19)}" fill-rule="evenodd" fill="#FFFFFF" fill-opacity=".5"/></g>')


def write(name, text):
    with open(os.path.join(OUT, name), 'w') as fh:
        fh.write(text)


def main():
    for code, c in COLORS.items():
        clip = f'c{code}'
        defs = f'<clipPath id="{clip}"><path d="{rr(5, 0, 74, BH, 19)}"/></clipPath>'
        write(f'block_{code}.svg', svg(body(c, clip) + idle_face(c) + idle_eyes(c), defs))
        write(f'block_{code}_dmg.svg', svg(body(c, clip, True) + dmg_face(c, clip), defs))
        write(f'block_{code}_body.svg', svg(body(c, clip), defs))
        write(f'block_{code}_face.svg', svg(idle_face(c)))
        write(f'block_{code}_eyes.svg', svg(idle_eyes(c)))
        write(f'block_{code}_face_happy.svg', svg(happy_face(c)))
        write(f'block_{code}_face_scared.svg', svg(scared_face(c)))
        for old in (f'block_{code}_eyes_happy.svg', f'block_{code}_eyes_scared.svg'):
            path = os.path.join(OUT, old)
            if os.path.exists(path):
                os.remove(path)


if __name__ == '__main__':
    main()
