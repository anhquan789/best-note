#!/usr/bin/env bash
# Prototype: các màn mới (ghi chú N1–N15, ghi chú họp trên Lịch) phải dùng token bo góc `var(--r-*)`,
# không được `border-radius:<số>px` (CLAUDE.md: không hardcode bo góc; tokens.css là gốc).
source "$(dirname "$0")/lib.sh"
ROOT="$(cd "$TOOL_DIR/.." && pwd)/design/prototype/screens"

FILES="
03-notes/note-backlink.html 03-notes/note-checkdue.html 03-notes/note-collapse.html 03-notes/note-export.html
03-notes/note-find.html 03-notes/note-gallery.html 03-notes/note-ideas.html 03-notes/note-lock.html
03-notes/note-outline.html 03-notes/note-pinned.html 03-notes/note-smart.html 03-notes/note-style.html
03-notes/note-table.html 03-notes/note-textstyle.html 03-notes/note-toevent.html 03-notes/note-voice.html
06-calendar-notes/meet-find.html 06-calendar-notes/meet-ideas.html 06-calendar-notes/meet-marks.html
06-calendar-notes/meet-series.html 06-calendar-notes/meet-todo.html
"

no_px_radius() { ! grep -nE 'border-radius:[[:space:]]*[0-9.]+px' "$ROOT/$1"; }

for f in $FILES; do
  expect_exit 0 "$f: không còn border-radius px cứng" no_px_radius "$f"
done

finish
