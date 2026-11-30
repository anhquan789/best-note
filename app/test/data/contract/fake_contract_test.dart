import 'package:best_note/data/fake/fake_folders_repository.dart';
import 'package:best_note/data/fake/fake_tags_repository.dart';
import 'package:best_note/data/fake/fake_templates_repository.dart';

import 'folders_contract.dart';
import 'tags_contract.dart';
import 'templates_contract.dart';

void main() {
  foldersContract('bản giả', () => FakeFoldersRepository(FakeFoldersScenario.empty));
  tagsContract('bản giả', () => FakeTagsRepository(FakeTagsScenario.empty));
  templatesContract('bản giả', () => FakeTemplatesRepository(FakeTemplatesScenario.empty));
}
