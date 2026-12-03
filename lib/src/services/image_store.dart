import 'dart:io';
import 'dart:typed_data';
import 'dart:math';

import 'package:path_provider/path_provider.dart';

/// 题目图片存储：复制进 App 数据目录的 images/ 下，DB 只存相对文件名。
/// 读取时用 [resolve] 拼成绝对路径；兼容旧数据里的绝对路径。
class ImageStore {
  static Directory? _dir;

  static Future<void> init() async {
    final support = await getApplicationSupportDirectory();
    final dir = Directory('${support.path}${Platform.pathSeparator}images');
    if (!await dir.exists()) await dir.create(recursive: true);
    _dir = dir;
  }

  static String get _sep => Platform.pathSeparator;

  /// 复制 src 到图片目录，返回相对文件名。
  static Future<void> remove(String name) async {
    final file = File(resolve(name));
    if (await file.exists()) await file.delete();
  }

  static Future<String> save(String src) async {
    if (_dir == null) await init();
    final base = src.split(RegExp(r'[/\\]')).last;
    final name = '${DateTime.now().microsecondsSinceEpoch}_$base';
    await File(src).copy('${_dir!.path}$_sep$name');
    return name;
  }

  static Future<String> saveBytes(Uint8List bytes) async {
    if (_dir == null) await init();
    final name =
        '${DateTime.now().microsecondsSinceEpoch}_${Random.secure().nextInt(1 << 30)}.png';
    await File('${_dir!.path}$_sep$name').writeAsBytes(bytes, flush: true);
    return name;
  }

  /// 相对文件名 → 绝对路径；已含路径分隔/盘符的（旧绝对路径）原样返回。
  static String resolve(String name) {
    if (name.contains('\\') || name.contains('/') || name.contains(':')) {
      return name;
    }
    return '${_dir!.path}$_sep$name';
  }

  /// 是否为「已存进图片目录的相对文件名」（不含路径分隔/盘符）。
  static bool isSaved(String name) =>
      !name.contains('\\') && !name.contains('/') && !name.contains(':');
}
