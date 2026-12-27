// QuickJS không có btoa/atob/crypto. Số ngẫu nhiên ở đây CHỈ cho spike; bản thật phải lấy seed an toàn từ Dart.
const A = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';
globalThis.btoa ??= (s) => {
  let out = '';
  for (let i = 0; i < s.length; i += 3) {
    const a = s.charCodeAt(i), b = s.charCodeAt(i + 1), c = s.charCodeAt(i + 2);
    const n = (a << 16) | ((b || 0) << 8) | (c || 0);
    out += A[n >> 18] + A[(n >> 12) & 63] + (i + 1 < s.length ? A[(n >> 6) & 63] : '=') + (i + 2 < s.length ? A[n & 63] : '=');
  }
  return out;
};
globalThis.atob ??= (t) => {
  let out = '', bits = 0, n = 0;
  for (const ch of t) {
    if (ch === '=') break;
    n = (n << 6) | A.indexOf(ch);
    bits += 6;
    if (bits >= 8) { bits -= 8; out += String.fromCharCode((n >> bits) & 255); n &= (1 << bits) - 1; }
  }
  return out;
};
globalThis.crypto ??= { getRandomValues: (a) => { for (let i = 0; i < a.length; i++) a[i] = (Math.random() * 2 ** 32) >>> 0; return a; } };
// QuickJS của flutter_js (bản Linux) không có BigInt; Yjs chỉ cần TÊN này khi phân loại giá trị (ta không dùng BigInt).
globalThis.BigInt ??= function BigInt() { throw new Error('không hỗ trợ BigInt'); };
