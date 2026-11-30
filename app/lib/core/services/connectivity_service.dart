import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Khung khai báo (bước ĐỎ): cài đặt thật ở bước XANH.

bool isOnlineFrom(List<ConnectivityResult> results) => throw UnimplementedError('isOnlineFrom');

abstract class ConnectivityService {
  Future<bool> isOnline();
  Stream<bool> get onChanged;
}

class ConnectivityPlusService implements ConnectivityService {
  ConnectivityPlusService({Future<List<ConnectivityResult>> Function()? check, Stream<List<ConnectivityResult>>? changes});

  @override
  Future<bool> isOnline() => throw UnimplementedError('isOnline');

  @override
  Stream<bool> get onChanged => throw UnimplementedError('onChanged');
}

final connectivityServiceProvider = Provider<ConnectivityService>((ref) => throw UnimplementedError('connectivityServiceProvider'));
