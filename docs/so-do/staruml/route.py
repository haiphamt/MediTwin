# Đi lại đường nối trong file .mdj để hạn chế chồng hình, rồi báo cáo chỗ còn chồng.
# Dùng: python route.py <file.mdj>           (đi lại đường, ghi đè file, in báo cáo)
#       python route.py <file.mdj> --check   (chỉ in báo cáo)
import heapq, json, math, sys
from bisect import bisect_left, bisect_right

STEP, CLEAR, STUB = 10, 7, 16
CONTAINERS = {"UMLSwimlaneView", "UMLPackageView", "UMLNodeView", "UMLUseCaseSubjectView", "UMLFrameView"}
ONLY_MIDPOINTS = {"UMLControlNodeView", "UMLPseudostateView", "UMLFinalStateView"}
DIRS = [(1, 0), (0, 1), (-1, 0), (0, -1)]  # phải, xuống, trái, lên


def walk(o):
    if isinstance(o, dict):
        yield o
        for v in o.values():
            yield from walk(v)
    elif isinstance(o, list):
        for v in o:
            yield from walk(v)


def box(v):
    return (v.get("left", 0), v.get("top", 0), v.get("left", 0) + v.get("width", 0), v.get("top", 0) + v.get("height", 0))


def read_points(v):
    return [tuple(int(float(c)) for c in p.split(":")) for p in v["points"].split(";")]


def label_of(e):
    for s in e.get("subViews", [])[:1]:
        if (s.get("text") or "").strip() and s.get("visible", True):
            return s
    return None


def overlap_area(a, b):
    w = min(a[2], b[2]) - max(a[0], b[0])
    h = min(a[3], b[3]) - max(a[1], b[1])
    return w * h if w > 0 and h > 0 else 0


def seg_hits(p, q, r):
    """Đoạn thẳng pq có đi vào trong hộp r không (Liang-Barsky)."""
    x0, y0, x1, y1 = *p, *q
    dx, dy, t0, t1 = x1 - x0, y1 - y0, 0.0, 1.0
    for k, d in ((-dx, x0 - r[0]), (dx, r[2] - x0), (-dy, y0 - r[1]), (dy, r[3] - y0)):
        if k == 0:
            if d <= 0:
                return False
        else:
            t = d / k
            if k < 0:
                t0 = max(t0, t)
            else:
                t1 = min(t1, t)
            if t0 >= t1:
                return False
    return True


def split_diagram(d):
    nodes, edges, boxes = {}, [], []
    for v in d["ownedViews"]:
        if "points" in v and "head" in v and "tail" in v:
            edges.append(v)
        elif v["_type"] in CONTAINERS:
            boxes.append(v)
        elif v.get("width"):
            nodes[v["_id"]] = v
    return nodes, edges, boxes


# ------------------------------------------------------------------ đi đường
class Router:
    def __init__(self, d):
        self.nodes, self.edges, self.containers = split_diagram(d)
        self.erd = d["_type"] == "ERDDiagram"
        self.stub = 24 if self.erd else STUB
        self.box = {i: box(v) for i, v in self.nodes.items()}
        self.ports = {i: self.make_ports(v) for i, v in self.nodes.items()}
        # ô rộng (vd. trạng thái gốc toả ra nhiều trạng thái): thêm cổng thẳng hàng với từng ô khác
        for i, b in self.box.items():
            if b[2] - b[0] < 400:
                continue
            cx = (b[0] + b[2]) // 2
            for o in self.box.values():
                x = (o[0] + o[2]) // 2
                if o != b and b[0] + 12 < x < b[2] - 12:
                    self.ports[i] += [((x, b[3]), 1, x - cx), ((x, b[1]), 3, x - cx)]
        allb = list(self.box.values()) + [box(c) for c in self.containers]
        self.xs = self.axis([b[0] for b in allb], [b[2] for b in allb], [p[0][0] for ps in self.ports.values() for p in ps])
        self.ys = self.axis([b[1] for b in allb], [b[3] for b in allb], [p[0][1] for ps in self.ports.values() for p in ps])
        self.blocked = set()
        for l, t, r, b in self.box.values():
            for i in range(bisect_right(self.xs, l - CLEAR), bisect_left(self.xs, r + CLEAR)):
                for j in range(bisect_right(self.ys, t - CLEAR), bisect_left(self.ys, b + CLEAR)):
                    self.blocked.add((i, j))
        self.borders, self.headers = [], []
        for c in self.containers:
            l, t, r, b = box(c)
            if c["_type"] == "UMLSwimlaneView":
                self.borders += [l, r]
                self.headers.append((l, t, r, t + 28))
            elif c["_type"] != "UMLFrameView":
                self.borders += [l, r]
                self.headers.append((l + 20, t, r - 20, t + 36))
        self.used = {}      # (i, j, ngang/dọc) -> [số thứ tự đường]
        self.thru = {}      # (i, j) -> {(đường, ngang/dọc)}
        self.paths = {}
        self.port_use = {}  # (nút, cổng) -> {đường: "tail"/"head"}
        self.labels = []    # hộp nhãn đã đặt

    def axis(self, lows, highs, must):
        lo, hi = min(lows) - 40, max(highs) + 40
        must = sorted(set(must))
        grid = [x for x in range(int(lo // STEP * STEP), int(hi) + STEP, STEP) if not any(abs(x - m) < 4 for m in must)]
        return sorted(set(grid) | set(must))

    def make_ports(self, v):
        l, t, r, b = box(v)
        cx, cy = (l + r) // 2, (t + b) // 2
        fx = [0]
        fy = [0]
        if v["_type"] not in ONLY_MIDPOINTS:
            if r - l >= 70:
                fx += [-(r - l) // 4, (r - l) // 4]
            if b - t >= 56:
                fy += [-(b - t) // 4, (b - t) // 4]
        return ([((r, cy + o), 0, o) for o in fy] + [((cx + o, b), 1, o) for o in fx]
                + [((l, cy + o), 2, o) for o in fy] + [((cx + o, t), 3, o) for o in fx])

    def stub_cell(self, port):
        (x, y), d, _ = port
        dx, dy = DIRS[d]
        xs, ys = self.xs, self.ys
        i, j = bisect_left(xs, x), bisect_left(ys, y)
        while 0 <= i + dx < len(xs) and 0 <= j + dy < len(ys):
            i, j = i + dx, j + dy
            if abs(xs[i] - x) + abs(ys[j] - y) >= self.stub and (i, j) not in self.blocked:
                return (i, j)
        return None

    def port_cost(self, node, k, k_edge, role):
        (_, d, off) = self.ports[node][k]
        cost = 6 if off else 0
        e = self.edges[k_edge]
        for other, r in self.port_use.get((node, k), {}).items():
            o = self.edges[other]
            if r != role:
                cost += 500          # vừa vào vừa ra cùng một điểm thì không đọc được
            elif o[role]["$ref"] == e[role]["$ref"] and o["head" if role == "tail" else "tail"] == e["head" if role == "tail" else "tail"]:
                cost += 400
            else:
                cost += 20 if role == "head" else 200
        if role == "tail" and d == 3:
            cost += 50
        if role == "head" and d == 1:
            cost += 50
        return cost

    def step_cost(self, k, i, j, ni, nj):
        horiz = j == nj
        xs, ys = self.xs, self.ys
        length = abs(xs[ni] - xs[i]) + abs(ys[nj] - ys[j])
        cost = length
        e = self.edges[k]
        seg = (min(i, ni), min(j, nj), horiz)
        for other in self.used.get(seg, ()):
            o = self.edges[other]
            # gộp vào chung một đích là cách vẽ bình thường; chung nguồn thì hạn chế
            cost += length * (0 if o["head"] == e["head"] else 0.3 if o["tail"] == e["tail"] else 25)
        # đường song song sát nhau
        if horiz:
            for dj in (-1, 1):
                if 0 <= j + dj < len(ys) and abs(ys[j + dj] - ys[j]) < 9 and (seg[0], j + dj, True) in self.used:
                    cost += length * 2
        else:
            for di in (-1, 1):
                if 0 <= i + di < len(xs) and abs(xs[i + di] - xs[i]) < 9 and (i + di, seg[1], False) in self.used:
                    cost += length * 2
            if any(abs(xs[i] - b) < 9 for b in self.borders):
                cost += length * 12
        for other, oh in self.thru.get((ni, nj), ()):
            if oh != horiz:
                cost += 160
        x, y = xs[ni], ys[nj]
        for l, t, r, b in self.headers:
            if l < x < r and t - 4 < y < b:
                cost += 150
        for l, t, r, b in self.labels:
            if l - 2 < x < r + 2 and t - 2 < y < b + 2:
                cost += 120
        return cost

    def straight(self, k):
        """Hai cổng đối mặt và thẳng hàng, giữa không vướng gì: nối thẳng, khỏi đi vòng."""
        e = self.edges[k]
        a, b = e["tail"]["$ref"], e["head"]["$ref"]
        best = None
        for m, (p, d, off) in enumerate(self.ports[a]):
            for n, (q, d2, off2) in enumerate(self.ports[b]):
                ax = 0 if d in (0, 2) else 1            # trục đi
                if d2 != (d + 2) % 4 or p[1 - ax] != q[1 - ax] or (q[ax] - p[ax]) * DIRS[d][ax] < 12:
                    continue
                if any(seg_hits(p, q, (l - 4, t - 4, r + 4, btm + 4)) for i, (l, t, r, btm) in self.box.items() if i not in (a, b)):
                    continue
                grid, other = (self.xs, self.ys) if ax == 0 else (self.ys, self.xs)
                lo, hi = sorted((p[ax], q[ax]))
                fixed = bisect_left(other, p[1 - ax])
                cells = [(i, fixed) if ax == 0 else (fixed, i) for i in range(bisect_right(grid, lo), bisect_left(grid, hi))]
                if d in (2, 3):
                    cells.reverse()
                if any((min(c1[0], c2[0]), min(c1[1], c2[1]), c1[1] == c2[1]) in self.used for c1, c2 in zip(cells, cells[1:])):
                    continue
                cost = self.port_cost(a, m, k, "tail") + self.port_cost(b, n, k, "head")
                if cost < 100 and (best is None or cost < best[0]):
                    best = (cost, (m, cells, n))
        return best and best[1]

    def search(self, k):
        e = self.edges[k]
        a, b = e["tail"]["$ref"], e["head"]["$ref"]
        if self.straight(k):
            return self.straight(k)
        goals = {}
        for n, port in enumerate(self.ports[b]):
            c = self.stub_cell(port)
            if c:
                goals.setdefault((c, (port[1] + 2) % 4), []).append((self.port_cost(b, n, k, "head"), n))
        goal_xy = [(self.xs[c[0]], self.ys[c[1]]) for c, _ in goals]

        def h(i, j):
            return min(abs(self.xs[i] - x) + abs(self.ys[j] - y) for x, y in goal_xy)

        heap, best, parent = [], {}, {}
        for n, port in enumerate(self.ports[a]):
            c = self.stub_cell(port)
            if c:
                g = self.port_cost(a, n, k, "tail")
                s = (c[0], c[1], port[1])
                if g < best.get(s, 1e18):
                    best[s], parent[s] = g, (None, n)
                    heapq.heappush(heap, (g + h(*c), g, s))
        done = None
        while heap:
            f, g, s = heapq.heappop(heap)
            if done and f >= done[0]:
                break
            if g > best.get(s, 1e18):
                continue
            i, j, d = s
            for nd in range(4):
                if nd == (d + 2) % 4:
                    continue
                for pc, n in goals.get(((i, j), nd), ()):
                    total = g + pc + (30 if nd != d else 0)
                    if not done or total < done[0]:
                        done = (total, s, n)
                ni, nj = i + DIRS[nd][0], j + DIRS[nd][1]
                if not (0 <= ni < len(self.xs) and 0 <= nj < len(self.ys)) or (ni, nj) in self.blocked:
                    continue
                ng = g + self.step_cost(k, i, j, ni, nj) + (30 if nd != d else 0)
                ns = (ni, nj, nd)
                if ng < best.get(ns, 1e18):
                    best[ns], parent[ns] = ng, (s, None)
                    heapq.heappush(heap, (ng + h(ni, nj), ng, ns))
        if not done:
            return None
        _, s, head_port = done
        cells = []
        while True:
            cells.append((s[0], s[1]))
            prev, tail_port = parent[s]
            if prev is None:
                break
            s = prev
        cells.reverse()
        return tail_port, cells, head_port

    def mark(self, k, add):
        if k not in self.paths:
            return
        tail_port, cells, head_port = self.paths[k]
        e = self.edges[k]
        for (i, j), (ni, nj) in zip(cells, cells[1:]):
            horiz = j == nj
            seg = (min(i, ni), min(j, nj), horiz)
            if add:
                self.used.setdefault(seg, []).append(k)
                for c in ((i, j), (ni, nj)):
                    self.thru.setdefault(c, set()).add((k, horiz))
            else:
                self.used[seg].remove(k)
                if not self.used[seg]:
                    del self.used[seg]
                for c in ((i, j), (ni, nj)):
                    self.thru.get(c, set()).discard((k, horiz))
        for role, port in (("tail", tail_port), ("head", head_port)):
            use = self.port_use.setdefault((e[role]["$ref"], port), {})
            if add:
                use[k] = role
            else:
                use.pop(k, None)

    def polyline(self, k):
        tail_port, cells, head_port = self.paths[k]
        e = self.edges[k]
        pts = [self.ports[e["tail"]["$ref"]][tail_port][0]]
        pts += [(self.xs[i], self.ys[j]) for i, j in cells]
        pts.append(self.ports[e["head"]["$ref"]][head_port][0])
        out = []
        for p in pts:
            if out and p == out[-1]:
                continue
            if len(out) > 1 and (out[-2][0] == out[-1][0] == p[0] or out[-2][1] == out[-1][1] == p[1]):
                out[-1] = p
            else:
                out.append(p)
        return out

    def place_labels(self):
        self.labels, self.label_pos = [], {}
        lines = {k: self.polyline(k) for k in self.paths}
        segs = [(k, p, q) for k, pts in lines.items() for p, q in zip(pts, pts[1:])]
        for k, pts in lines.items():
            lab = label_of(self.edges[k])
            if not lab:
                continue
            w, h = lab.get("width", 60), lab.get("height", 13)
            best, run = None, 0
            for p, q in zip(pts, pts[1:]):
                length = abs(q[0] - p[0]) + abs(q[1] - p[1])
                for t in range(6, max(7, length - 4), 6):
                    x = p[0] + (q[0] - p[0]) * t / length
                    y = p[1] + (q[1] - p[1]) * t / length
                    sides = [(x, y - h / 2 - 3), (x, y + h / 2 + 3)] if p[1] == q[1] else [(x + w / 2 + 5, y), (x - w / 2 - 5, y)]
                    for cx, cy in sides:
                        r = (cx - w / 2, cy - h / 2, cx + w / 2, cy + h / 2)
                        cost = (run + t) * 0.3
                        cost += sum(overlap_area(r, b) for b in self.box.values()) * 20
                        cost += sum(overlap_area(r, b) for b in self.labels) * 20
                        cost += sum(overlap_area(r, b) for b in self.headers) * 20
                        cost += sum(400 if j != k else 250 for j, a, b in segs if seg_hits(a, b, r))
                        cost += sum(120 for b in self.borders if r[0] < b < r[2])
                        if best is None or cost < best[0]:
                            best = (cost, (cx, cy), r)
                run += length
            self.label_pos[k] = best[1]
            self.labels.append(best[2])

    def run(self):
        def span(k):
            a, b = self.box[self.edges[k]["tail"]["$ref"]], self.box[self.edges[k]["head"]["$ref"]]
            return abs(a[0] - b[0]) + abs(a[1] - b[1])

        order = sorted((k for k, e in enumerate(self.edges)
                        if e["tail"]["$ref"] in self.box and e["head"]["$ref"] in self.box
                        and e["tail"]["$ref"] != e["head"]["$ref"]), key=span)
        for rnd in range(4):
            if rnd == 2:
                self.place_labels()
            for k in order:
                self.mark(k, False)
                self.paths.pop(k, None)
                r = self.search(k)
                if r:
                    self.paths[k] = r
                    self.mark(k, True)
        self.place_labels()
        for k in self.paths:
            self.write(k, self.polyline(k))

    def write(self, k, pts):
        e = self.edges[k]
        e["points"] = ";".join(f"{x}:{y}" for x, y in pts)
        e["lineStyle"] = 0
        lab = label_of(e)
        if lab and k in self.label_pos:
            move_label(lab, pts, self.label_pos[k])


def move_label(lab, pts, center):
    """StarUML neo nhãn ở giữa đường rồi lệch theo góc alpha và khoảng distance: tính ngược ra hai số đó."""
    n = len(pts)
    m = n // 2 - (1 if n % 2 == 0 else 0)
    p1, p2 = pts[m], pts[m + 1]
    if n % 2 == 0:
        p1 = ((p1[0] + p2[0]) // 2, (p1[1] + p2[1]) // 2)
    cx, cy = center
    base = -math.atan2(p2[1] - p1[1], p2[0] - p1[0])  # góc hướng lên như StarUML
    lab["distance"] = round(math.hypot(cx - p1[0], cy - p1[1]))
    lab["alpha"] = math.atan2(-(cy - p1[1]), cx - p1[0]) - base
    lab["left"] = int(cx - lab.get("width", 60) / 2)
    lab["top"] = int(cy - lab.get("height", 13) / 2)


def side_self_messages(d):
    """Tuần tự: chữ của thông điệp tự gọi đặt bên phải vòng, không nằm đè lên đường sống."""
    for v in d["ownedViews"]:
        for e in walk(v):
            if e.get("_type") != "UMLSeqMessageView" or len(e.get("points", "").split(";")) < 4:
                continue
            pts = read_points(e)
            lab = label_of(e)
            if lab:
                xs, ys = [p[0] for p in pts], [p[1] for p in pts]
                move_label(lab, pts, (max(xs) + 8 + lab.get("width", 60) / 2, (min(ys) + max(ys)) / 2))


# ------------------------------------------------------------------ use case
def core(v, b):
    """Phần lõi của ô: elip bỏ bớt 4 góc."""
    l, t, r, btm = b
    if v["_type"] != "UMLUseCaseView":
        return (l + 1, t + 1, r - 1, btm - 1)
    dx, dy = (r - l) * 0.12, (btm - t) * 0.12
    return (l + dx, t + dy, r - dx, btm - dy)


def bend_usecase(d):
    """Đường use case giữ thẳng; chỉ đường nào đâm qua ô khác mới gấp một khúc để vào ngang hông elip."""
    nodes, edges, _ = split_diagram(d)
    centers = {i: ((box(v)[0] + box(v)[2]) // 2, (box(v)[1] + box(v)[3]) // 2) for i, v in nodes.items()}
    for e in edges:
        a, b = e["tail"]["$ref"], e["head"]["$ref"]
        others = [core(v, box(v)) for i, v in nodes.items() if i not in (a, b)]
        paths = [[centers[a], centers[b]]]
        for end, far in ((b, a), (a, b)):
            l, _, r, _ = box(nodes[end])
            for gap in (20, 45, 80, 130, 200, 280):
                for x in (l - gap, r + gap):
                    bend = (x, centers[end][1])
                    paths.append([centers[a], bend, centers[b]])

        def cost(pts):
            hits = sum(seg_hits(p, q, r) for p, q in zip(pts, pts[1:]) for r in others)
            length = sum(math.dist(p, q) for p, q in zip(pts, pts[1:]))
            return (hits, len(pts), length)

        e["points"] = ";".join(f"{x}:{y}" for x, y in min(paths, key=cost))
        e["lineStyle"] = 1


# ------------------------------------------------------------------ kiểm tra
def check(d):
    nodes, edges, _ = split_diagram(d)
    boxes = {i: box(v) for i, v in nodes.items()}
    found = []
    ids = list(boxes)
    for n, a in enumerate(ids):
        for b in ids[n + 1:]:
            if overlap_area(boxes[a], boxes[b]):
                found.append("ô chồng ô")
    lines, labels = [], []
    for k, e in enumerate(edges):
        pts = read_points(e)
        ends = (e["tail"]["$ref"], e["head"]["$ref"])
        for p, q in zip(pts, pts[1:]):
            lines.append((k, ends, p, q))
            for i, (l, t, r, b) in boxes.items():
                if i in ends:
                    continue
                if seg_hits(p, q, core(nodes[i], (l, t, r, b))):
                    found.append("đường xuyên ô")
        lab = label_of(e)
        if lab:
            labels.append((k, box(lab)))
    crosses = 0
    for n, (k, ea, p, q) in enumerate(lines):
        for j, eb, r, s in lines[n + 1:]:
            if j == k:
                continue
            shared = ea[0] == eb[0] or ea[1] == eb[1]
            for ax in (0, 1):
                o = 1 - ax
                if p[o] == q[o] == r[o] == s[o] and not shared:
                    if min(max(p[ax], q[ax]), max(r[ax], s[ax])) - max(min(p[ax], q[ax]), min(r[ax], s[ax])) > 6:
                        found.append("đường đè đường")
            d1 = (q[0] - p[0]) * (r[1] - p[1]) - (q[1] - p[1]) * (r[0] - p[0])
            d2 = (q[0] - p[0]) * (s[1] - p[1]) - (q[1] - p[1]) * (s[0] - p[0])
            d3 = (s[0] - r[0]) * (p[1] - r[1]) - (s[1] - r[1]) * (p[0] - r[0])
            d4 = (s[0] - r[0]) * (q[1] - r[1]) - (s[1] - r[1]) * (q[0] - r[0])
            if d1 * d2 < 0 and d3 * d4 < 0:
                crosses += 1
    for n, (k, lb) in enumerate(labels):
        if any(overlap_area(lb, b) > 4 for b in boxes.values()):
            found.append("nhãn đè ô")
        if any(overlap_area(lb, o) > 4 for _, o in labels[n + 1:]):
            found.append("nhãn đè nhãn")
        inner = (lb[0] + 2, lb[1] + 2, lb[2] - 2, lb[3] - 2)
        if any(seg_hits(p, q, inner) for _, _, p, q in lines):
            found.append("đường đè nhãn")
    return found, crosses


def main(path, only_check):
    project = json.load(open(path, encoding="utf-8"))
    diagrams = [o for o in walk(project)
                if str(o.get("_type", "")).endswith("Diagram") and o.get("name", "")[:2].isdigit()]
    sequences = [d for d in diagrams if d["_type"] == "UMLSequenceDiagram"]
    diagrams = [d for d in diagrams if d not in sequences]
    if not only_check:
        for d in sequences:
            side_self_messages(d)
        for d in diagrams:
            if d["_type"] == "UMLUseCaseDiagram":
                bend_usecase(d)
            else:
                Router(d).run()
        json.dump(project, open(path, "w", encoding="utf-8"), ensure_ascii=False, indent="\t")
    total, total_cross = {}, 0
    for d in sorted(diagrams, key=lambda d: d["name"]):
        found, crosses = check(d)
        total_cross += crosses
        for f in found:
            total[f] = total.get(f, 0) + 1
        if found or crosses > 2:
            print(d["name"], {f: found.count(f) for f in set(found)}, "giao nhau:", crosses)
    print(len(diagrams), "sơ đồ | lỗi:", total or "không", "| điểm giao:", total_cross)


if __name__ == "__main__":
    main(sys.argv[1], "--check" in sys.argv)
