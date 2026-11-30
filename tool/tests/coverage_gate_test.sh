#!/usr/bin/env bash
# Test cho tool/coverage_gate.sh: dòng MỚI thêm trong app/lib/data/** và app/lib/core/utils/** phải được phủ >= 90%
# (chỉ tính dòng thực thi có trong lcov, bỏ chú thích và dòng trống; file sinh tự động bị bỏ qua).
source "$(dirname "$0")/lib.sh"
GATE="$TOOL_DIR/coverage_gate.sh"

# write_lines <file> <số dòng>: ghi file có N dòng mã
write_lines() { mkdir -p "$(dirname "$1")"; : > "$1"; local i; for i in $(seq 1 "$2"); do echo "var v$i = $i;" >> "$1"; done; }

# lcov <file-sf> "<dòng:hits> ..." : ghi lcov.info
lcov() {
  local sf="$1"; shift
  { echo "SF:$sf"; local p; for p in $1; do echo "DA:${p%%:*},${p##*:}"; done; echo "end_of_record"; } > lcov.info
}

new_repo; write_lines app/lib/data/repo.dart 10; git add -A; git commit -q -m "feat repo"
lcov app/lib/data/repo.dart "1:1 2:1 3:1 4:1 5:1 6:1 7:1 8:1 9:1 10:1"
expect_exit 0 "100% dòng mới được phủ: qua" bash "$GATE" lcov.info main

new_repo; write_lines app/lib/data/repo.dart 10; git add -A; git commit -q -m "feat repo"
lcov app/lib/data/repo.dart "1:1 2:1 3:1 4:1 5:1 6:1 7:1 8:1 9:1 10:0"
expect_exit 0 "đúng 90% (9/10): qua" bash "$GATE" lcov.info main

new_repo; write_lines app/lib/data/repo.dart 10; git add -A; git commit -q -m "feat repo"
lcov app/lib/data/repo.dart "1:1 2:1 3:1 4:1 5:1 6:1 7:1 8:1 9:0 10:0"
expect_exit 1 "80% (8/10): fail" bash "$GATE" lcov.info main

new_repo; write_lines app/lib/core/utils/fold.dart 4; git add -A; git commit -q -m "feat util"
lcov app/lib/core/utils/fold.dart "1:1 2:0 3:0 4:0"
expect_exit 1 "core/utils cũng bị kiểm: fail" bash "$GATE" lcov.info main

new_repo; write_lines app/lib/features/page.dart 10; git add -A; git commit -q -m "feat ui"
lcov app/lib/features/page.dart "1:0 2:0 3:0 4:0 5:0 6:0 7:0 8:0 9:0 10:0"
expect_exit 0 "thư mục ngoài data và core/utils không bị kiểm: qua" bash "$GATE" lcov.info main

new_repo; write_lines app/lib/data/db.g.dart 10; git add -A; git commit -q -m "gen"
lcov app/lib/data/db.g.dart "1:0 2:0 3:0 4:0 5:0 6:0 7:0 8:0 9:0 10:0"
expect_exit 0 "file sinh tự động bị bỏ qua: qua" bash "$GATE" lcov.info main

new_repo; write_lines app/lib/data/db/app_database.steps.dart 10; git add -A; git commit -q -m "steps"
lcov app/lib/data/db/app_database.steps.dart "1:0 2:0 3:0 4:0 5:0 6:0 7:0 8:0 9:0 10:0"
expect_exit 0 "file steps do drift_dev sinh bị bỏ qua: qua" bash "$GATE" lcov.info main

new_repo; mkdir -p app/lib/data; { echo "// coverage:ignore-file"; echo "var a = 1;"; echo "var b = 2;"; } > app/lib/data/schema.dart; git add -A; git commit -q -m "schema"
echo "SF:app/lib/other.dart" > lcov.info; echo "DA:1,1" >> lcov.info; echo "end_of_record" >> lcov.info
expect_exit 0 "file có '// coverage:ignore-file' (vắng trong lcov vì bị loại khi thu): qua" bash "$GATE" lcov.info main

new_repo; mkdir -p app/lib/data; { echo "// ghi chú coverage:ignore-file nằm trong câu, không phải dấu hiệu"; echo "var a = 1;"; } > app/lib/data/fake_ignore.dart; git add -A; git commit -q -m "fake"
echo "SF:app/lib/other.dart" > lcov.info; echo "DA:1,1" >> lcov.info; echo "end_of_record" >> lcov.info
expect_exit 1 "chữ coverage:ignore-file lẫn trong câu không được tính là dấu hiệu bỏ qua: fail" bash "$GATE" lcov.info main

# Diff rất lớn (hàng trăm nghìn dòng, ví dụ file sinh tự động) không được làm script chết vì "Argument list too long".
new_repo; mkdir -p app/lib/data; seq 1 80000 | awk '{print "var v" $1 " = " $1 ";"}' > app/lib/data/big.dart; git add -A; git commit -q -m "big"
{ echo "SF:app/lib/data/big.dart"; seq 1 80000 | awk '{print "DA:" $1 ",1"}'; echo "end_of_record"; } > lcov.info
expect_exit 0 "diff 80000 dòng được phủ hết: qua (không chết vì danh sách đối số quá dài)" bash "$GATE" lcov.info main

new_repo; mkdir -p app/lib/data; seq 1 80000 | awk '{print "var g" $1 " = " $1 ";"}' > app/lib/data/db.g.dart; write_lines app/lib/data/small.dart 4; git add -A; git commit -q -m "gen big + small"
lcov app/lib/data/small.dart "1:1 2:1 3:1 4:1"
expect_exit 0 "file sinh khổng lồ + file nhỏ đã phủ: qua" bash "$GATE" lcov.info main

# Dòng cũ chưa phủ không bị tính, chỉ tính dòng mới thêm.
new_repo; write_lines app/lib/data/old.dart 10; git add -A; git commit -q -m "old" ; git checkout -q main; git merge -q feature; git checkout -q -b feature2
echo "var added1 = 1;" >> app/lib/data/old.dart; echo "var added2 = 2;" >> app/lib/data/old.dart; git commit -qam "add 2 lines"
lcov app/lib/data/old.dart "1:0 2:0 3:0 4:0 5:0 6:0 7:0 8:0 9:0 10:0 11:1 12:1"
expect_exit 0 "10 dòng cũ chưa phủ, 2 dòng mới đã phủ: qua (chỉ tính dòng mới)" bash "$GATE" lcov.info main

new_repo; write_lines app/lib/data/old.dart 10; git add -A; git commit -q -m "old"; git checkout -q main; git merge -q feature; git checkout -q -b feature2
echo "var added1 = 1;" >> app/lib/data/old.dart; echo "var added2 = 2;" >> app/lib/data/old.dart; git commit -qam "add 2 lines"
lcov app/lib/data/old.dart "1:1 2:1 3:1 4:1 5:1 6:1 7:1 8:1 9:1 10:1 11:0 12:0"
expect_exit 1 "dòng cũ phủ hết nhưng 2 dòng mới không phủ: fail" bash "$GATE" lcov.info main

# Dòng mới không thực thi (chú thích, trống) không có trong lcov nên không tính.
new_repo; mkdir -p app/lib/data; printf '// chú thích\n\nvar a = 1;\n' > app/lib/data/c.dart; git add -A; git commit -q -m "feat"
lcov app/lib/data/c.dart "3:1"
expect_exit 0 "chỉ tính dòng thực thi (có trong lcov): qua" bash "$GATE" lcov.info main

new_repo; write_lines app/lib/data/repo.dart 3; git add -A; git commit -q -m "feat"
echo "SF:app/lib/other.dart" > lcov.info; echo "DA:1,1" >> lcov.info; echo "end_of_record" >> lcov.info
expect_exit 1 "file mới thuộc diện kiểm nhưng vắng trong lcov (chưa có test nào nạp): fail" bash "$GATE" lcov.info main

new_repo; : > lcov.info
expect_exit 0 "không đổi file nào thuộc diện kiểm: qua" bash "$GATE" lcov.info main

new_repo; write_lines app/lib/data/repo.dart 3; git add -A; git commit -q -m "feat"
expect_exit 2 "không có file lcov: lỗi cấu hình (exit 2)" bash "$GATE" khong-co.info main

finish
