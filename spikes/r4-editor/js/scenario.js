// Kịch bản gõ cố định (giống dart/lib/scenario.dart): 2000 ký tự, mỗi ký tự một thao tác, rồi 200 lần xóa.
export function scenario() {
  const source = 'Hôm nay họp nhóm thiết kế, chốt màu và lịch phát hành. ';
  let seed = 7;
  const rnd = (n) => { seed = (seed * 48271) % 2147483647; return seed % n; };
  const ops = [];
  let len = 0;
  for (let i = 0; i < 2000; i++) {
    ops.push({ t: 'ins', b: 0, at: len, s: source[i % source.length] });
    len += 1;
  }
  for (let i = 0; i < 200; i++) {
    ops.push({ t: 'del', b: 0, at: rnd(len), n: 1 });
    len -= 1;
  }
  return ops;
}
