import 'dart:async';

typedef GenerationProgress = ({
  int generated,
  int processed,
  int total,
  int paper,
  int papers,
});

class GenerationCancelled implements Exception {
  const GenerationCancelled();
}

class GenerationControl {
  Completer<void>? _resume;
  bool _cancelled = false;

  bool get isPaused => _resume != null;
  bool get isCancelled => _cancelled;

  void pause() {
    if (!_cancelled) _resume ??= Completer<void>();
  }

  void resume() {
    final gate = _resume;
    _resume = null;
    gate?.complete();
  }

  void cancel() {
    _cancelled = true;
    resume();
  }

  Future<void> checkpoint() async {
    while (_resume != null) {
      await _resume!.future;
    }
    if (_cancelled) throw const GenerationCancelled();
  }
}
