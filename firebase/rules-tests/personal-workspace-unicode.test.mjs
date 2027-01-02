// Q167: giới hạn tên không gian cá nhân (≤ 80 "ký tự") với chuỗi không phải ASCII.
// Đo trên Emulator: `size()` của Rules đếm theo ĐƠN VỊ UTF-16 (BMP = 1, emoji/chữ Hán ngoài BMP = 2), không phải code point.
// Định nghĩa chung (permissions.json `nameMaxLength`, đơn vị UTF-16): app phải cắt theo đơn vị UTF-16, không chẻ cặp thay thế.
import { assertFails, assertSucceeds, initializeTestEnvironment } from '@firebase/rules-unit-testing';
import { doc, serverTimestamp, writeBatch } from 'firebase/firestore';
import { readFileSync } from 'node:fs';
import assert from 'node:assert/strict';
import { after, before, beforeEach, describe, test } from 'node:test';

const matrix = JSON.parse(readFileSync(new URL('../permissions.json', import.meta.url), 'utf8'));
const MAX = matrix.personalWorkspace.nameMaxLength;
assert.equal(matrix.personalWorkspace.nameLengthUnit, 'utf16', 'permissions.json phải ghi đơn vị đếm của nameMaxLength');

let env;
before(async () => {
  env = await initializeTestEnvironment({ projectId: 'demo-best-note-unicode', firestore: { rules: readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8') } });
});
after(async () => env.cleanup());
beforeEach(async () => env.clearFirestore());

const codePoints = (s) => [...s].length;
const create = (name) => {
  const db = env.authenticatedContext('a').firestore();
  const b = writeBatch(db);
  b.set(doc(db, 'workspaces/p_a'), { name, ownerUid: 'a', plan: 'free', kind: 'personal', createdAt: serverTimestamp() });
  b.set(doc(db, 'workspaces/p_a/members/a'), { role: 'owner', joinedAt: serverTimestamp() });
  return b.commit();
};

const utf16 = (s) => s.length; // JS cũng đếm theo đơn vị UTF-16
// Bốn loại chuỗi: [nhãn, đơn vị lặp, số đơn vị UTF-16 của một đơn vị lặp].
const kinds = [
  ['tiếng Việt có dấu (dựng sẵn)', 'ệ', 1],
  ['tiếng Nhật (kana)', 'あ', 1],
  ['emoji ngoài BMP (cặp thay thế)', '😀', 2],
  ['chữ Hán ngoài BMP (cặp thay thế)', '𠮷', 2],
];

describe('tên không gian cá nhân: biên 80/81 theo đơn vị UTF-16', () => {
  for (const [label, unit, w] of kinds) {
    test(`${label}: đúng ${MAX} đơn vị UTF-16 được tạo`, async () => {
      const name = unit.repeat(MAX / w);
      assert.equal(utf16(name), MAX);
      await assertSucceeds(create(name));
    });
    test(`${label}: ${MAX + 1} đơn vị UTF-16 bị chặn`, async () => {
      const name = unit.repeat(MAX / w) + 'a';
      assert.equal(utf16(name), MAX + 1);
      await assertFails(create(name));
    });
  }
  test('80 emoji (80 code point nhưng 160 đơn vị UTF-16) bị chặn: app không được cắt theo code point', async () => {
    const name = '😀'.repeat(MAX);
    assert.equal(codePoints(name), MAX);
    await assertFails(create(name));
  });
});
