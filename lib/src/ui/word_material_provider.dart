import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/word_material_import.dart';

final wordMaterialPickerProvider = Provider<Future<WordMaterial?> Function()>(
  (ref) => pickWordMaterial,
);
