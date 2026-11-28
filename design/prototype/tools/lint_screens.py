#!/usr/bin/env python3
"""Kiểm tra nhanh các màn hình: meta, script bắt buộc, i18n đủ vi/en/ja, cú pháp JS inline, id trùng, vùng chạm tĩnh.
Chạy: python3 tools/lint_screens.py [thư-mục-hoặc-file ...]   (mặc định: tất cả)"""
import re, sys, subprocess, tempfile, pathlib, json
ROOT = pathlib.Path(__file__).resolve().parent.parent
args = sys.argv[1:]
files = []
if args:
    for a in args:
        p = pathlib.Path(a)
        p = p if p.is_absolute() else pathlib.Path.cwd()/p
        files += sorted(p.glob('*.html')) if p.is_dir() else [p]
else:
    files = sorted((ROOT/'screens').glob('*/*.html'))
files = [f for f in files if not f.name.startswith('_')]
manifest = {}
mf = ROOT/'assets/js/manifest.js'
if mf.exists():
    try: manifest = json.loads(mf.read_text(encoding='utf-8').split('=',1)[1].rstrip().rstrip(';'))
    except Exception: pass
REQ = ['tokens.css', 'base.css', 'components.css', 'icons.js', 'data.js', 'manifest.js', 'core.js']
ICONS = set(re.findall(r'(\w+):\'', (ROOT/'assets/js/icons.js').read_text(encoding='utf-8')))
bad = 0
for f in files:
    t = f.read_text(encoding='utf-8'); rel = f.relative_to(ROOT).as_posix(); errs = []; warns = []
    for r in REQ:
        if r not in t: errs.append(f'thiếu {r}')
    for k in ['scr-id', 'scr-title', 'scr-area', 'scr-us', 'scr-priority', 'scr-states']:
        if f'name="{k}"' not in t: errs.append(f'thiếu meta {k}')
    if f.stem and (m := re.search(r'name="scr-id"\s+content="SCR-([A-Z0-9-]+)"', t)):
        if m.group(1).lower() != f.stem: errs.append(f'tên file "{f.stem}" ≠ scr-id ({m.group(1).lower()})')
    if f.parent.name not in t.split('name="scr-area"')[1][:60] if 'name="scr-area"' in t else False: errs.append('scr-area khác tên thư mục')
    # i18n đủ ba ngôn ngữ
    for tag in re.findall(r'<[a-zA-Z][^>]*>', t):
        for pre in ['data-', 'data-ph-', 'data-al-', 'data-ti-']:
            has = {l: f'{pre}{l}="' in tag for l in ['vi', 'en', 'ja']}
            if any(has.values()) and not all(has.values()):
                errs.append(f'i18n thiếu {[l for l in has if not has[l]]} ở: {tag[:80]}'); break
    # icon tồn tại
    for ic in set(re.findall(r'data-icon="([a-z_0-9]+)"', t)) | set(re.findall(r"TCN\.icon\('([a-z_0-9]+)'", t)):
        if ic not in ICONS: errs.append(f'icon không có: {ic}')
    # id trùng
    ids = re.findall(r'\sid="([^"]+)"', t); dup = {i for i in ids if ids.count(i) > 1}
    if dup: errs.append(f'id trùng: {sorted(dup)}')
    # data-go đích
    for g in set(re.findall(r'data-go="(SCR-[A-Z0-9-]+)"', t)) | set(re.findall(r"TCN\.go\('(SCR-[A-Z0-9-]+)'", t)) | set(re.findall(r'data-back="(SCR-[A-Z0-9-]+)"', t)):
        if manifest and g not in manifest: warns.append(f'đích chưa có (có thể đang được viết): {g}')
    # JS inline
    for i, s in enumerate(re.findall(r'<script>(.*?)</script>', t, re.S)):
        if not s.strip(): continue
        with tempfile.NamedTemporaryFile('w', suffix='.js', delete=False) as tf: tf.write(s); n = tf.name
        r = subprocess.run(['node', '--check', n], capture_output=True, text=True)
        if r.returncode: errs.append(f'JS inline #{i+1} lỗi cú pháp: {r.stderr.strip().splitlines()[0:3]}')
    # kích thước cố định nhỏ cho nút
    for m in re.finditer(r'(?:width|height)\s*:\s*(\d+)px', ' '.join(re.findall(r'<(?:button|a)[^>]*style="([^"]*)"', t))):
        if int(m.group(1)) < 44: warns.append(f'nút có width/height {m.group(1)}px < 44'); break
    if len(t) < 1500: errs.append('quá ngắn, có vẻ chưa hoàn chỉnh')
    status = 'LỖI' if errs else ('cảnh báo' if warns else 'ok')
    if errs: bad += 1
    if errs or warns: print(f'[{status}] {rel}'); [print('   -', e) for e in errs]; [print('   ~', w) for w in warns]
print(f'{len(files)} file, {bad} file lỗi')
sys.exit(1 if bad else 0)
