import 'package:best_note/data/fake/fake_event_notes_repository.dart';

import 'event_notes_contract.dart';

void main() {
  eventNotesContract('bản giả', FakeEventNotesRepository.new);
}
