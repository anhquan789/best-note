import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Thông báo "tính năng tạm thời tắt" (công tắc từ xa). Dùng thay nội dung của màn thuộc tính năng đó.
class FeatureOffNotice extends ConsumerWidget {
  const FeatureOffNotice({super.key, required this.featureName});
  final String featureName;
  @override
  Widget build(BuildContext context, WidgetRef ref) => const SizedBox();
}
