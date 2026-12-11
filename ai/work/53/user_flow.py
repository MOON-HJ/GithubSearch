from pathlib import Path

W, H = 220, 478
CAPTION = 60
GAP = 440
COL = [420 + i * GAP for i in range(7)]
TOP = 140
ROW2 = TOP + H + CAPTION + 120
ROW3 = ROW2 + H + CAPTION + 120
MID = (TOP + ROW2 + H) // 2
TRUNK = 40
RADIUS = 18
LABEL_GAP = 16
COLOR = "#6b4fbb"

SCREENS = {
    "empty": (COL[0], TOP, "01-search-empty", "검색 홈", "최근 검색어 없음"),
    "recent": (COL[0], ROW2, "02-recent", "검색 홈", "최근 검색어 목록"),
    "focused": (COL[1], MID - H // 2, "03-search-focused", "검색창 포커스", "최근 검색어·전체삭제"),
    "auto": (COL[2], TOP, "04-autocomplete", "자동완성", "입력과 일치하는 최근 검색어"),
    "confirm": (COL[2], ROW2, "10-delete-all-confirm", "전체삭제 확인", "삭제 또는 취소"),
    "loading": (COL[3], MID - H // 2, "05-results-loading", "검색 중", "스켈레톤 로딩"),
    "limited": (COL[3], ROW3, "12-rate-limited", "요청 한도 초과", "잠시 후 다시 시도"),
    "results": (COL[4], TOP, "06-results", "검색 결과", "스크롤 끝에서 다음 페이지"),
    "none": (COL[4], ROW2, "09-no-results", "결과 없음", "지우기 버튼으로 검색창 포커스"),
    "error": (COL[4], ROW3, "11-search-error", "연결 오류", "안내와 다시 시도"),
    "web_loading": (COL[5], TOP, "07-webview-loading", "저장소 열기", "로딩 진행 막대"),
    "web": (COL[6], TOP, "08-webview", "저장소 페이지", "WebView"),
}

START = (40, MID - 26, 140, 52)


def mid_y(key):
    _, y, *_ = SCREENS[key]
    return y + H // 2


def left(key):
    x, *_ = SCREENS[key]
    return x, mid_y(key)


def right(key):
    x, *_ = SCREENS[key]
    return x + W, mid_y(key)


def _sign(v):
    return (v > 0) - (v < 0)


def rounded_path(points):
    d = f"M {points[0][0]} {points[0][1]}"
    for i in range(1, len(points) - 1):
        (px, py), (cx, cy), (nx, ny) = points[i - 1], points[i], points[i + 1]
        r = min(RADIUS, (abs(cx - px) + abs(cy - py)) / 2, (abs(nx - cx) + abs(ny - cy)) / 2)
        sx, sy = cx - r * _sign(cx - px), cy - r * _sign(cy - py)
        ex, ey = cx + r * _sign(nx - cx), cy + r * _sign(ny - cy)
        d += f" L {sx} {sy} Q {cx} {cy} {ex} {ey}"
    return d + f" L {points[-1][0]} {points[-1][1]}"


def path(points, head=True, dashed=False):
    cls = "edge dashed" if dashed else "edge"
    marker = ' marker-end="url(#head)"' if head else ""
    return f'<path d="{rounded_path(points)}" class="{cls}"{marker}/>'


def dot(x, y):
    return f'<circle cx="{x}" cy="{y}" r="5" class="dot"/>'


def label(x, y, text, anchor="middle"):
    return f'<text x="{x}" y="{y}" class="label" text-anchor="{anchor}">{text}</text>'


def fan_out(source, targets):
    sx, sy = source
    trunk = sx + TRUNK
    out = [dot(trunk, sy)]
    for key, text in targets:
        ex, ey = left(key)
        out.insert(0, path([(sx, sy), (trunk, sy), (trunk, ey), (ex - 2, ey)]))
        out.append(label((trunk + ex) / 2, ey - LABEL_GAP, text))
    return out


def fan_in(sources, target, text):
    ex, ey = left(target)
    trunk = ex - (GAP - W - TRUNK)
    out = [dot(trunk, ey)]
    for key in sources:
        sx, sy = right(key)
        out.insert(0, path([(sx, sy), (trunk, sy), (trunk, ey), (ex - 2, ey)]))
    out.append(label((trunk + ex) / 2, ey - LABEL_GAP, text))
    return out


def edges():
    out = []
    sx, sy, sw, sh = START
    out += fan_out((sx + sw, MID), [("empty", "기록 없음"), ("recent", "기록 있음")])
    out += fan_in(["empty", "recent"], "focused", "검색창 탭")
    out += fan_out(right("focused"), [("auto", "입력"), ("confirm", "전체삭제 탭")])

    fx, fy = right("focused")
    lx, ly = left("loading")
    out.append(path([(fx + TRUNK, fy), (lx - 2, ly)]))
    out.append(label(COL[2] + W / 2, ly + LABEL_GAP + 18, "최근 검색어 탭"))

    ax, ay = right("auto")
    merge_x = lx - 60
    out.append(path([(ax, ay), (merge_x, ay), (merge_x, ly), (lx - 2, ly)]))
    out.append(label(ax + 24, ay - LABEL_GAP, "검색·제안 탭", "start"))

    out += fan_out(right("loading"), [("results", "결과 있음"), ("none", "결과 없음"), ("error", "연결 실패")])

    x, y, *_ = SCREENS["loading"]
    cx = x + W // 2
    _, limited_y, *_ = SCREENS["limited"]
    top = y + H + CAPTION + 16
    out.append(path([(cx, top), (cx, limited_y - 2)]))
    out.append(label(cx - LABEL_GAP, (top + limited_y) / 2 + 7, "요청 한도 초과", "end"))

    for a, b, text in (("results", "web_loading", "저장소 탭"), ("web_loading", "web", "로드 완료")):
        (ax2, ay2), (bx, by) = right(a), left(b)
        out.append(path([(ax2, ay2), (bx - 2, by)]))
        out.append(label((ax2 + bx) / 2, by - LABEL_GAP, text))

    rx, ry, *_ = SCREENS["results"]
    wx, wy, *_ = SCREENS["web"]
    lane = ry - 56
    out.append(path([(wx + W // 2, wy), (wx + W // 2, lane), (rx + W // 2, lane), (rx + W // 2, ry - 2)], dashed=True))
    out.append(label((rx + wx + W) / 2, lane - LABEL_GAP, "뒤로"))
    return "".join(out)


def screen(key):
    x, y, image, title, note = SCREENS[key]
    return (
        f'<figure style="left:{x}px;top:{y}px">'
        f'<img src="evidence/{image}.png" alt="{title}">'
        f"<figcaption><b>{title}</b><span>{note}</span></figcaption></figure>"
    )


def main():
    width, height = COL[6] + W + 60, ROW3 + H + CAPTION + 40
    figures = "".join(screen(k) for k in SCREENS)
    sx, sy, sw, sh = START
    html = f"""<!doctype html>
<html lang="ko"><head><meta charset="utf-8"><title>GithubSearch User Flow</title>
<style>
body {{ margin: 0; background: #fff; font-family: -apple-system, "Apple SD Gothic Neo", sans-serif; }}
#canvas {{ position: relative; width: {width}px; height: {height}px; }}
svg {{ position: absolute; inset: 0; }}
.edge {{ stroke: {COLOR}; stroke-width: 3; fill: none; stroke-linejoin: round; stroke-linecap: round; }}
.dashed {{ stroke-dasharray: 10 8; }}
.dot {{ fill: {COLOR}; }}
.label {{ font-size: 20px; fill: #333; }}
figure {{ position: absolute; margin: 0; width: {W}px; }}
img {{ width: {W}px; height: {H}px; border-radius: 22px; border: 1px solid #ccc; display: block; }}
figcaption {{ text-align: center; margin-top: 8px; font-size: 18px; }}
figcaption span {{ display: block; color: #666; font-size: 15px; }}
.start {{ position: absolute; left: {sx}px; top: {sy}px; width: {sw}px; height: {sh}px; border-radius: 26px;
  background: {COLOR}; color: #fff; font-size: 20px; display: flex; align-items: center; justify-content: center; }}
</style></head><body><div id="canvas">
<svg width="{width}" height="{height}"><defs>
<marker id="head" markerUnits="userSpaceOnUse" markerWidth="16" markerHeight="16" refX="14" refY="8" orient="auto">
<path d="M2,2 L14,8 L2,14 z" fill="{COLOR}"/></marker></defs>{edges()}</svg>
<div class="start">앱 실행</div>{figures}
</div></body></html>
"""
    out = Path(__file__).with_name("user-flow.html")
    out.write_text(html, encoding="utf-8")
    print(out, width, height)


if __name__ == "__main__":
    main()
