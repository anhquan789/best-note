#!/usr/bin/env python3
"""Quét screens/**/*.html, sinh assets/js/manifest.js và COVERAGE.md (độ phủ user story).
Chạy: python3 tools/build_manifest.py   (từ thư mục design/prototype hoặc bất kỳ đâu)"""
import re, json, sys, pathlib, html
ROOT = pathlib.Path(__file__).resolve().parent.parent
REPO = ROOT.parent.parent
META = re.compile(r'<meta\s+name="(scr-[a-z]+)"\s+content="([^"]*)"', re.I)
screens, errors = {}, []
for p in sorted((ROOT/'screens').glob('*/*.html')):
    if p.name.startswith('_'): continue
    t = p.read_text(encoding='utf-8')
    m = {k.lower(): html.unescape(v) for k, v in META.findall(t)}
    rel = p.relative_to(ROOT).as_posix()
    sid = m.get('scr-id')
    if not sid: errors.append(f'{rel}: thiếu <meta name="scr-id">'); continue
    if sid in screens: errors.append(f'{rel}: trùng scr-id {sid} với {screens[sid]["path"]}'); continue
    if p.parent.name != m.get('scr-area',''): errors.append(f'{rel}: scr-area "{m.get("scr-area")}" khác tên thư mục')
    us = [x.strip() for x in m.get('scr-us','').split(',') if x.strip()]
    if not us: errors.append(f'{rel}: thiếu scr-us')
    screens[sid] = dict(path=rel, title=m.get('scr-title', sid), area=p.parent.name, us=us,
                        priority=m.get('scr-priority', ''), states=[s for s in m.get('scr-states', 'default').split(',') if s],
                        kind=m.get('scr-kind', 'screen'), roles=m.get('scr-roles', ''), flows=[s for s in m.get('scr-flows','').split(',') if s])
(ROOT/'assets/js/manifest.js').write_text('window.TCN_MANIFEST=' + json.dumps(screens, ensure_ascii=False, indent=1) + ';\n', encoding='utf-8')

# link kiểm tra: data-go tới id không tồn tại
bad = []
for p in sorted((ROOT/'screens').glob('*/*.html')):
    t = p.read_text(encoding='utf-8')
    for g in set(re.findall(r'data-go="(SCR-[A-Z0-9-]+)"', t)) | set(re.findall(r"TCN\.go\('(SCR-[A-Z0-9-]+)'", t)):
        if g not in screens: bad.append(f'{p.relative_to(ROOT).as_posix()} → {g}')

# độ phủ story
stories = {}
sd = REPO/'docs/product/stories'
if sd.exists():
    for f in sorted(sd.glob('E*.md')):
        txt = f.read_text(encoding='utf-8')
        for m in re.finditer(r'^###\s+(US-\d{4})\s+—\s+(.+?)\s*$', txt, re.M):
            sid = m.group(1)
            seg = txt[m.end():m.end()+700]
            pr = re.search(r'Ưu tiên[^\n]*?(Must|Should|Could|Won\'t)', seg)
            stories[sid] = (m.group(2), f.stem, pr.group(1) if pr else '?')
cov = {u: [] for u in stories}
unknown = set()
proposals = {}
for sid, s in screens.items():
    for u in s['us']:
        if u in cov: cov[u].append(sid)
        elif re.match(r'^(LS|CS|NS)-\d+$', u): proposals.setdefault(u, []).append(sid)
        else: unknown.add((sid, u))
missing = [u for u, v in cov.items() if not v]
lines = ['# COVERAGE — độ phủ user story của prototype', '',
 f'> Sinh tự động bởi `tools/build_manifest.py`. {len(screens)} màn hình · {len(stories)-len(missing)}/{len(stories)} story có màn hình.', '']
lines += ['## Story chưa có màn hình', ''] + ([f'- {u} — {stories[u][0]} ({stories[u][1]}, {stories[u][2]})' for u in missing] or ['- (không có)']) + ['']
lines += ['## Mã US không tồn tại', ''] + ([f'- {a}: {b}' for a, b in sorted(unknown)] or ['- (không có)']) + ['']
lines += ['## Đề xuất mới (mã LS-xx, CS-xx, NS-xx, chưa nằm trong PRD/story)', ''] + ([f'- {u}: {", ".join(v)}' for u, v in sorted(proposals.items())] or ['- (không có)']) + ['']
lines += ['## Link `data-go` hỏng', ''] + ([f'- {b}' for b in bad] or ['- (không có)']) + ['']
lines += ['## Bảng story → màn hình', '', '| Story | Tên | Epic | Màn hình |', '|---|---|---|---|']
for u in sorted(cov): lines.append(f'| {u} | {stories[u][0]} | {stories[u][1]} | {", ".join(cov[u]) or "—"} |')
(ROOT/'assets/js/stories.js').write_text('window.TCN_STORIES=' + json.dumps([dict(id=u, title=stories[u][0], epic=stories[u][1], pri=stories[u][2], screens=cov[u]) for u in sorted(stories)], ensure_ascii=False) + ';\n', encoding='utf-8')
(ROOT/'COVERAGE.md').write_text('\n'.join(lines) + '\n', encoding='utf-8')
print(f'{len(screens)} màn hình; story thiếu: {len(missing)}; link hỏng: {len(bad)}; lỗi meta: {len(errors)}')
for e in errors + bad: print('  !', e)
if missing: print('  Thiếu:', ', '.join(missing))
sys.exit(1 if (errors or bad or unknown) else 0)
