#!/usr/bin/env bash
# Chạy mọi test của tool/*.sh. Dùng trong CI (job tdd-guard) và khi làm việc cục bộ.
cd "$(dirname "$0")" || exit 2
rc=0
for t in tdd_guard_test.sh coverage_gate_test.sh feature_docs_guard_test.sh prototype_radius_test.sh; do
  echo "== $t"
  bash "$t" || rc=1
done
echo "== old_app_name_test.py (tên cũ Team Calendar Notes/Team Notes không quay lại)"
python3 old_app_name_test.py || rc=1
echo "== web_delete_honest_test.py (trang xóa tài khoản trên web không giả vờ nhận yêu cầu)"
python3 web_delete_honest_test.py || rc=1
echo "== sample_addresses_test.py (địa chỉ mẫu .example đều có trong docs/OWNER-DECISIONS.md)"
python3 sample_addresses_test.py || rc=1
echo "== prototype_token_test.py (prototype không hardcode màu ngoài token)"
python3 prototype_token_test.py || rc=1
echo "== golden_legacy_guard_test.py (bánh cóc danh sách golden cũ)"
python3 golden_legacy_guard_test.py || rc=1
echo "== backlog_lint_test.py (docs/BACKLOG.md đúng khuôn)"
python3 backlog_lint_test.py || rc=1
echo "== i18n_review_sheet_test.py"
python3 i18n_review_sheet_test.py || rc=1
echo "== i18n_review_sheet_fresh_test.py (bảng duyệt đã commit khớp ARB)"
python3 i18n_review_sheet_fresh_test.py || rc=1
echo "== features_index_test.py (mục lục docs/features khớp các README)"
python3 features_index_test.py || rc=1
echo "== functions_region_test.py (vùng Functions = Firestore; hướng dẫn Blaze)"
python3 functions_region_test.py || rc=1
echo "== release_readiness_test.py (công cụ liệt kê blocker của PR release)"
python3 release_readiness_test.py || rc=1
echo "== regen_generated_test.py (tool/regen_generated.sh và mục Tệp sinh ra trong playbook)"
python3 regen_generated_test.py || rc=1
echo "== release_notes_draft_fresh_test.py (bản nháp Có gì mới khớp docs/features)"
python3 release_notes_draft_fresh_test.py || rc=1
echo "== release_notes_draft_test.py"
python3 release_notes_draft_test.py || rc=1
echo "== firebase_config_test.py (.firebaserc trỏ best-note-cfce7, README chạy Rules bằng Emulator, không có tệp bí mật)"
python3 firebase_config_test.py || rc=1
echo "== dead_code_scan_test.py"
python3 dead_code_scan_test.py || rc=1
echo "== dead_code_allow_guard_test.py (danh sách ngoại lệ không thừa, đủ lý do và gói WP)"
python3 dead_code_allow_guard_test.py || rc=1
echo "== dead_code_scan --check (mã chết thật trong app/lib)"
python3 ../dead_code_scan.py --check --require-wp > /dev/null || { python3 ../dead_code_scan.py --check --require-wp | head -40; rc=1; }
exit $rc
