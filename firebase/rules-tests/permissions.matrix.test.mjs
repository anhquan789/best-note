// Ma trận vai trò × thao tác × bộ sưu tập, sinh từ ../permissions.json (nguồn quyền DUY NHẤT, cùng file test Dart đọc:
// app/test/core/permissions_matrix_test.dart). Thêm hoặc đổi quyền ở một phía mà không đổi phía kia thì CI đỏ.
import { assertFails, assertSucceeds, initializeTestEnvironment } from '@firebase/rules-unit-testing';
import { collection, deleteDoc, doc, getDoc, getDocs, serverTimestamp, setDoc, updateDoc } from 'firebase/firestore';
import { readFileSync } from 'node:fs';
import assert from 'node:assert/strict';
import { after, before, beforeEach, describe, test } from 'node:test';

const WID = 'w1';
const matrix = JSON.parse(readFileSync(new URL('../permissions.json', import.meta.url), 'utf8'));
const { roles, capabilities, collections } = matrix;
const MEMBER_ROLES = capabilities.member;
const OPS = ['get', 'list', 'create', 'update', 'delete'];

/** Ghi chú có Rules CAS nên cần thân hợp lệ (permissions.json → noteSync.matrixBodies); mọi bộ sưu tập khác dùng {x:..}. */
const bodies = { notes: matrix.noteSync.matrixBodies, ...matrix.docSync.matrixBodies, ...matrix.noteChildren.matrixBodies };
const fill = (b, uid) => Object.fromEntries(Object.entries(b).map(([k, v]) => [k, v === '$ts' ? serverTimestamp() : v === '$uid' ? uid : v]));
const bodyOf = (name, kind, uid, fallback) => (bodies[name] ? fill(bodies[name][kind], uid) : fallback);

const uidOf = (role) => (role === 'anonymous' ? null : `${role}1`); // stranger1 không phải thành viên

let env;
before(async () => {
  env = await initializeTestEnvironment({ projectId: 'demo-best-note-matrix', firestore: { rules: readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8') } });
});
after(async () => env.cleanup());

const pathOf = (spec, id) => spec.path.replace('{w}', WID).replace('{id}', id);
const parentOf = (spec) => spec.path.replace('{w}', WID).split('/').slice(0, -1).join('/');

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, `workspaces/${WID}`), { name: 'Studio' });
    for (const role of MEMBER_ROLES) await setDoc(doc(db, `workspaces/${WID}/members/${role}1`), { role });
    await setDoc(doc(db, `workspaces/${WID}/notes/n1`), { title: 'Gốc' });
    for (const [name, spec] of Object.entries(collections)) await setDoc(doc(db, pathOf(spec, 'd1')), bodyOf(name, 'seed', 'seed', { x: 1 }));
  });
});

const dbOf = (role) => (role === 'anonymous' ? env.unauthenticatedContext().firestore() : env.authenticatedContext(uidOf(role)).firestore());

const run = {
  get: (db, spec) => getDoc(doc(db, pathOf(spec, 'd1'))),
  list: (db, spec) => getDocs(collection(db, parentOf(spec))),
  create: (db, spec, name, uid) => setDoc(doc(db, pathOf(spec, 'moi')), bodyOf(name, 'create', uid, { x: 1 })),
  update: (db, spec, name, uid) => updateDoc(doc(db, pathOf(spec, 'd1')), bodyOf(name, 'update', uid, { x: 2 })),
  delete: (db, spec) => deleteDoc(doc(db, pathOf(spec, 'd1'))),
};

describe('ma trận quyền (sinh từ permissions.json)', () => {
  for (const [name, spec] of Object.entries(collections)) {
    for (const op of OPS) {
      if (!(op in spec)) continue;
      const allowed = new Set(capabilities[spec[op]]);
      describe(`${name}.${op} (khả năng "${spec[op]}")`, () => {
        for (const role of roles) {
          const yes = allowed.has(role);
          test(`${role} ${yes ? 'được phép' : 'bị từ chối'}`, async () => {
            const p = run[op](dbOf(role), spec, name, uidOf(role));
            await (yes ? assertSucceeds(p) : assertFails(p));
          });
        }
      });
    }
  }
});

describe('đồng bộ ma trận ↔ rules', () => {
  test('mọi vai trò dùng trong ma trận đều được khai báo; chỉ có 5 vai trò thành viên cộng người ngoài và khách', () => {
    assert.deepEqual(roles, ['owner', 'admin', 'editor', 'commenter', 'viewer', 'stranger', 'anonymous']);
    for (const [cap, list] of Object.entries(capabilities)) {
      if (cap.startsWith('$')) continue;
      for (const r of list) assert.ok(roles.includes(r), `${cap} có vai trò lạ: ${r}`);
    }
  });

  test('mọi thao tác trong ma trận trỏ tới khả năng có thật và là thao tác hợp lệ', () => {
    for (const [name, spec] of Object.entries(collections)) {
      for (const [k, v] of Object.entries(spec)) {
        if (k === 'path') continue;
        assert.ok(OPS.includes(k), `${name}.${k} không phải thao tác hợp lệ`);
        assert.ok(v in capabilities, `${name}.${k} trỏ tới khả năng không tồn tại: ${v}`);
      }
    }
  });

  test('mọi bộ sưu tập mà firestore.rules nhắc tới đều có trong ma trận (không có đường quyền ngoài ma trận)', () => {
    const rules = readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8');
    const named = new Set();
    for (const m of rules.matchAll(/(?:coll|sub) in \[([^\]]+)\]/g)) for (const s of m[1].matchAll(/'([A-Za-z]+)'/g)) named.add(s[1]);
    for (const m of rules.matchAll(/match \/([A-Za-z]+)\/\{/g)) named.add(m[1]);
    for (const skip of ['users', 'workspaces', 'databases', 'memberships', 'limits']) named.delete(skip); // users và hai bộ con của nó (memberships, limits) có test riêng: rules-r3.test.mjs; workspaces = "workspace"
    const inMatrix = new Set(Object.keys(collections));
    const missing = [...named].filter((n) => !inMatrix.has(n));
    assert.deepEqual(missing, [], `bộ sưu tập có trong rules nhưng thiếu trong permissions.json: ${missing.join(', ')}`);
  });
});
