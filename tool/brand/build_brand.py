"""포마토 브랜드 지오메트리 — 단일 소스.

모든 글자는 '같은 두께 + 둥근 끝'의 모노라인으로 직접 설계한다(폰트 아님).
실행하면 assets/brand/*.svg 와 lib/design/brand/brand_paths.g.dart 를 만든다.

    python3 tool/brand/build_brand.py
"""
import json, os, pathlib

ROOT = pathlib.Path(__file__).resolve().parents[2]
ORANGE, ORANGE_SHADE, LEAF, LEAF_SHADE, INK, CREAM = '#FF5F02', '#E04F00', '#2DB864', '#1F8F4C', '#2A1810', '#FFF4EA'

# ── 심볼: 포마토 머리 (몸통 + 잎 2장 + 꼭지 + 얼굴) ──────────────────────────
# 100 x 100 박스. 몸통은 살짝 눌린 원(감자처럼 넓적), 오른쪽 아래 단색 그늘이 '엣지'.
BODY = 'M50 22C76 22 93 39 93 61C93 82 75 96 50 96C25 96 7 82 7 61C7 39 24 22 50 22Z'
SHADE = 'M93 61C93 82 75 96 50 96C38 96 27 93 19 86C26 89 34 90 42 90C67 90 86 77 88 56C88 49 86 42 83 37C89 43 93 51 93 61Z'
LEAF_L = 'M50 25C44 14 33 11 24 15C30 24 40 28 50 25Z'
LEAF_R = 'M50 25C57 13 69 10 78 15C71 25 60 28 50 25Z'
STEM = 'M47.5 25C47 17 49 11 54 7'
EYE_L = 'M33 58Q38 52 43 58'
EYE_R = 'M57 58Q62 52 67 58'
SMILE = 'M45 67Q50 72 55 67'

def symbol(face=True):
    s = [
        dict(d=BODY, fill='body'),
        dict(d=SHADE, fill='shade'),
        dict(d=LEAF_L, fill='leafShade'),
        dict(d=LEAF_R, fill='leaf'),
        dict(d=STEM, stroke='leafShade', w=4.5),
    ]
    if face:
        s += [dict(d=EYE_L, stroke='ink', w=4.2), dict(d=EYE_R, stroke='ink', w=4.2), dict(d=SMILE, stroke='ink', w=4.2)]
    return s

# ── 라틴 워드마크 'pomato' : x-height 100, 획 22, 둥근 끝 ───────────────────
SW = 22
def lat_p(x): return [f'M{x+11} 11V150', f'M{x+11} 50A39 39 0 1 1 {x+11} 50.01'.replace(f'M{x+11} 50A', f'M{x+11} 50A')], 100
def circle(cx, cy, r):
    return f'M{cx-r} {cy}A{r} {r} 0 1 0 {cx+r} {cy}A{r} {r} 0 1 0 {cx-r} {cy}Z'

def latin():
    out, x, gap = [], 0, 15
    # p
    out += [dict(d=f'M{x+11} 11V150', stroke='ink', w=SW), dict(d=circle(x+50, 50, 39), stroke='ink', w=SW)]
    x += 100 + gap
    # o → 포마토 (심볼을 x-height 원 크기로)
    # 몸통 높이(74)가 x-height(100)와 같아지도록 135%. 잎은 어센더처럼 위로 솟는다.
    out.append(dict(symbol=True, x=x - 9.5, y=-29.7, size=135))
    x += 116 + gap - 8
    # m
    out.append(dict(d=f'M{x+11} 89V38A26 26 0 0 1 {x+63} 38V89M{x+63} 38A26 26 0 0 1 {x+115} 38V89', stroke='ink', w=SW))
    x += 126 + gap
    # a (한 층)
    out += [dict(d=circle(x+50, 50, 39), stroke='ink', w=SW), dict(d=f'M{x+89} 11V89', stroke='ink', w=SW)]
    x += 100 + gap
    # t
    out += [dict(d=f'M{x+24} -26V62A27 27 0 0 0 {x+51} 89H{x+60}', stroke='ink', w=SW), dict(d=f'M{x+11} 14H{x+58}', stroke='ink', w=SW)]
    x += 71 + gap
    # o
    out.append(dict(d=circle(x+50, 50, 39), stroke='ink', w=SW))
    x += 100
    return out, (0, -37, x, 161)  # minX, minY, maxX, maxY

# ── 한글 워드마크 '포마토' : 글자 박스 100 x 128, 획 17 ──────────────────────
KW = 17
def hangul():
    out, x, gap = [], 0, 16
    def o_vowel(x):  # ㅗ
        return [f'M{x+50} 92V118', f'M{x+5} 118H{x+95}']
    # 포
    for d in [f'M{x+9} 9H{x+91}', f'M{x+33} 9V63', f'M{x+67} 9V63', f'M{x+9} 63H{x+91}', *o_vowel(x)]:
        out.append(dict(d=d, stroke='ink', w=KW))
    x += 100 + gap
    # 마
    for d in [f'M{x+9} 20H{x+55}V108H{x+9}Z', f'M{x+79} 4V124', f'M{x+79} 62H{x+95}']:
        out.append(dict(d=d, stroke='ink', w=KW))
    x += 100 + gap
    # 토
    for d in [f'M{x+90} 9H{x+11}V63H{x+90}', f'M{x+11} 36H{x+82}', *o_vowel(x)]:
        out.append(dict(d=d, stroke='ink', w=KW))
    x += 100
    return out, (-8.5, -4.5, x + 8.5, 126.5)

# ── 출력 ────────────────────────────────────────────────────────────────────
PALETTE = {'body': ORANGE, 'shade': ORANGE_SHADE, 'leaf': LEAF, 'leafShade': LEAF_SHADE, 'ink': INK, 'white': '#FFFFFF'}
# 브랜드 컬러 배경 위 반전 버전: 흰 몸통, 크림 그늘, 오렌지 얼굴
REVERSED = {'body': '#FFFFFF', 'shade': '#FFE0CC', 'leaf': LEAF, 'leafShade': LEAF_SHADE, 'ink': ORANGE, 'white': '#FFFFFF'}
PEACH = '#FFE8D6'

def svg_elems(items, ink=INK, mono=None, reversed_=False):
    pal = dict(REVERSED if reversed_ else PALETTE)
    if not reversed_:
        pal['ink'] = ink
    out = []
    for it in items:
        if it.get('symbol'):
            s = it['size'] / 100
            out.append(f'<g transform="translate({it["x"]} {it["y"]}) scale({s})">' + ''.join(svg_elems(symbol(), reversed_=reversed_)) + '</g>')
        elif 'fill' in it:
            out.append(f'<path d="{it["d"]}" fill="{pal[it["fill"]]}"/>')
        else:
            out.append(f'<path d="{it["d"]}" fill="none" stroke="{pal[it["stroke"]]}" stroke-width="{it["w"]}" stroke-linecap="round" stroke-linejoin="round"/>')
    return out

def write_svg(name, items, box, ink=INK, bg=None, mono=None, pad=0, reversed_=False):
    x0, y0, x1, y1 = box
    x0, y0, x1, y1 = x0 - pad, y0 - pad, x1 + pad, y1 + pad
    w, h = x1 - x0, y1 - y0
    body = ''.join(svg_elems(items, ink=ink, mono=mono, reversed_=reversed_))
    if reversed_:
        # 반전 버전의 글자 획은 흰색
        body = body.replace(f'stroke="{ORANGE}" stroke-width="{SW}"', f'stroke="#FFFFFF" stroke-width="{SW}"').replace(f'stroke="{ORANGE}" stroke-width="{KW}"', f'stroke="#FFFFFF" stroke-width="{KW}"')
    bgr = f'<rect x="{x0}" y="{y0}" width="{w}" height="{h}" fill="{bg}"/>' if bg else ''
    (ROOT / 'assets/brand').mkdir(parents=True, exist_ok=True)
    (ROOT / f'assets/brand/{name}.svg').write_text(
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{x0} {y0} {w} {h}" width="{w:.0f}" height="{h:.0f}">{bgr}{body}</svg>\n')

def dart_list(items):
    rows = []
    for it in items:
        if it.get('symbol'):
            rows.append(f"  BrandStroke.symbol(x: {it['x']}, y: {it['y']}, size: {it['size']}),")
        elif 'fill' in it:
            rows.append(f"  BrandStroke.fill('{it['d']}', BrandInk.{it['fill']}),")
        else:
            rows.append(f"  BrandStroke.stroke('{it['d']}', BrandInk.{it['stroke']}, {it['w']}),")
    return '\n'.join(rows)

if __name__ == '__main__':
    sym = symbol()
    lat, lat_box = latin()
    han, han_box = hangul()
    write_svg('symbol', sym, (5, 4, 95, 98))
    write_svg('symbol_reversed', sym, (5, 4, 95, 98), reversed_=True)
    write_svg('wordmark_latin', lat, lat_box)
    write_svg('wordmark_latin_reversed', lat, lat_box, reversed_=True)
    write_svg('wordmark_hangul', han, han_box)
    write_svg('wordmark_hangul_reversed', han, han_box, reversed_=True)
    # 앱 아이콘 (1024, 피치 배경 + 심볼) / 스플래시용 오렌지 배경 버전
    for name, bg, rev in [('app_icon', PEACH, False), ('app_icon_orange', ORANGE, True)]:
        (ROOT / f'assets/brand/{name}.svg').write_text(
            '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100" width="1024" height="1024">'
            f'<rect width="100" height="100" fill="{bg}"/>'
            '<g transform="translate(15 13) scale(0.70)">' + ''.join(svg_elems(sym, reversed_=rev)) + '</g></svg>\n')
    gen = ROOT / 'lib/design/brand/brand_paths.g.dart'
    gen.parent.mkdir(parents=True, exist_ok=True)
    gen.write_text(f'''// GENERATED by tool/brand/build_brand.py — 직접 수정하지 마세요.
part of 'brand.dart';

const kSymbolBox = Rect.fromLTRB(5, 4, 95, 98);
const kLatinBox = Rect.fromLTRB({lat_box[0]}, {lat_box[1]}, {lat_box[2]}, {lat_box[3]});
const kHangulBox = Rect.fromLTRB({han_box[0]}, {han_box[1]}, {han_box[2]}, {han_box[3]});

const kSymbol = <BrandStroke>[
{dart_list(sym)}
];

const kSymbolNoFace = <BrandStroke>[
{dart_list(symbol(face=False))}
];

const kLatin = <BrandStroke>[
{dart_list(lat)}
];

const kHangul = <BrandStroke>[
{dart_list(han)}
];
''')
    print('ok')
