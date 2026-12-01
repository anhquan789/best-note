import 'dart:math';

import 'package:best_note/data/fake/fake_share_repository.dart';

import 'share_repository_contract.dart';

void main() {
  shareRepositoryContract('FakeShareRepository (Random.secure)', FakeShareRepository.new);
  shareRepositoryContract('FakeShareRepository (seed)', () => FakeShareRepository(FakeShareScenario.normal, Random(7)));
}
