import 'package:best_note/data/fake/fake_folders_repository.dart';
import 'package:best_note/data/fake/fake_tags_repository.dart';

import 'folders_contract.dart';
import 'tags_contract.dart';

void main() {
  foldersContract('bản giả', () => FakeFoldersRepository(FakeFoldersScenario.empty));
  tagsContract('bản giả', () => FakeTagsRepository(FakeTagsScenario.empty));
}
