import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../export/note_file_sink.dart';
import '../fake/fake_note_file_sink.dart';
import 'reminder_providers.dart' show releaseModeProvider;

/// Nơi chia sẻ tệp xuất. Bản release chưa có bản thật (TODO `share_plus`) nên null: giao diện báo "chưa khả dụng" thay vì dùng bản giả.
final noteFileSinkProvider = Provider<NoteFileSink?>((ref) => ref.watch(releaseModeProvider) ? null : FakeNoteFileSink());
