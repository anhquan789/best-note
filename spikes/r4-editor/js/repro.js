// Cùng bốn ca của dart/test/minimal_repro_test.dart, chạy bằng Yjs JavaScript để đối chiếu.
import * as Y from 'yjs';

function run(edit) {
  const a = new Y.Doc(), b = new Y.Doc();
  a.clientID = 1;
  b.clientID = 2;
  const sync = () => {
    const ab = Y.encodeStateAsUpdate(a, Y.encodeStateVector(b));
    const ba = Y.encodeStateAsUpdate(b, Y.encodeStateVector(a));
    Y.applyUpdate(b, ab);
    Y.applyUpdate(a, ba);
  };
  a.getText('t').insert(0, 'xin chao ban');
  sync();
  edit(a.getText('t'), b.getText('t'));
  sync();
  return `${a.getText('t')}|${b.getText('t')}`;
}
const cases = {
  'chèn đồng thời hai chỗ': (a, b) => { a.insert(0, 'A '); b.insert(b.length, ' B'); },
  'chèn đồng thời cùng chỗ': (a, b) => { a.insert(3, 'AA'); b.insert(3, 'BB'); },
  'xóa và chèn chồng nhau': (a, b) => { a.delete(2, 5); b.insert(4, 'BB'); },
  'xóa chồng nhau': (a, b) => { a.delete(2, 5); b.delete(4, 5); },
};
for (const [name, edit] of Object.entries(cases)) console.log(`${name} => ${run(edit)}`);
