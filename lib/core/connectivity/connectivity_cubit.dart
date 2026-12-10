import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class ConnectivityState {
  const ConnectivityState();
}

class ConnectivityOnline extends ConnectivityState {
  const ConnectivityOnline();
}

class ConnectivityOffline extends ConnectivityState {
  const ConnectivityOffline();
}

class ConnectivityCubit extends Cubit<ConnectivityState> {
  ConnectivityCubit() : super(const ConnectivityOnline());

  static const Duration _interval = Duration(seconds: 20);

  Timer? _timer;

  void start() {
    _timer?.cancel();
    _check();
    _timer = Timer.periodic(_interval, (_) => _check());
  }

  Future<void> retry() => _check();

  Future<void> _check() async {
    if (kIsWeb) return;

    bool online;
    try {
      final List<InternetAddress> result = await InternetAddress.lookup(
        'firestore.googleapis.com',
      ).timeout(const Duration(seconds: 5));
      online = result.isNotEmpty && result.first.rawAddress.isNotEmpty;
    } catch (_) {
      online = false;
    }

    if (isClosed) return;
    if (online && state is! ConnectivityOnline) {
      emit(const ConnectivityOnline());
    } else if (!online && state is! ConnectivityOffline) {
      emit(const ConnectivityOffline());
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
