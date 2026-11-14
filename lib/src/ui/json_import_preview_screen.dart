import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../services/image_store.dart';
import 'providers.dart';

class JsonImportPreviewScreen extends ConsumerStatefulWidget {
  final List<QuestionData> questions;
  const JsonImportPreviewScreen({super.key, required this.questions});
  @override
  ConsumerState<JsonImportPreviewScreen> createState() =>
      _JsonImportPreviewScreenState();
}

class _JsonImportPreviewScreenState extends ConsumerState<JsonImportPreviewScreen> {
  late final List<QuestionData> _questions = List.of(widget.questions);
  bool _importing = false;

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _addImage(int i) async {
    final picker = ImagePicker();
    List<XFile> files;
    try {
      files = await picker.pickMultiImage();
    } catch (_) {
      final f = await picker.pickImage(source: ImageSource.gallery);
      files = f == null ? [] : [f];
    }
    final paths = files.map((f) => f.path).toList();
    if (paths.isEmpty) return;
    final saved = <String>[];
    for (final p in paths) {
      saved.add(await ImageStore.save(p));
    }
    if (!mounted) return;
    setState(() {
      final q = _questions[i];
      _questions[i] = q.copyWith(images: [...q.images, ...saved]);
    });
  }

  void _removeImage(int qi, int ii) {
    setState(() {
      final q = _questions[qi];
      final images = List.of(q.images)..removeAt(ii);
      _questions[qi] = q.copyWith(images: images);
    });
  }

  Future<void> _import() async {
    if (_importing) return;
    setState(() => _importing = true);
    try {
      final repo = ref.read(repoProvider);
      final examId = ref.read(currentExamProvider);
      final existing = (await repo.getAllQuestions(examId)).map((q) => q.stem).toSet();

      // 先转换所有图片（任一步失败则整体失败），并按题干去重。
      final prepared = <QuestionData>[];
      for (final q in _questions) {
        if (existing.contains(q.stem)) continue;
        existing.add(q.stem);
        final images = <String>[];
        for (final img in q.images) {
          images.add(ImageStore.isSaved(img) ? img : await ImageStore.save(img));
        }
        prepared.add(q.copyWith(images: images));
      }

      var added = 0;
      for (final q in prepared) {
        await repo.insertQuestion(q);
        added++;
      }
      _toast('导入 $added 道（跳过 ${_questions.length - added} 道重复）');
      if (mounted) Navigator.pop(context);
    } catch (e) {
      _toast('导入失败：$e');
    } finally {
      if (mounted) setState(() => _importing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('导入预览（${_questions.length} 题）')),
      body: ListView.builder(
        itemCount: _questions.length,
        itemBuilder: (_, i) {
          final q = _questions[i];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(
                    child: Text('${i + 1}. ${q.stem}',
                        maxLines: 2, overflow: TextOverflow.ellipsis),
                  ),
                  TextButton.icon(
                    icon: const Icon(Icons.add_photo_alternate, size: 18),
                    label: const Text('加图'),
                    onPressed: () => _addImage(i),
                  ),
                ]),
                Text(q.type, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                if (q.images.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Wrap(spacing: 8, runSpacing: 8, children: [
                      for (var j = 0; j < q.images.length; j++)
                        Stack(children: [
                          Image.file(File(ImageStore.resolve(q.images[j])),
                              width: 72, height: 72, fit: BoxFit.cover),
                          Positioned(
                            top: 0,
                            right: 0,
                            child: GestureDetector(
                              onTap: () => _removeImage(i, j),
                              child: Container(
                                color: Colors.black54,
                                padding: const EdgeInsets.all(2),
                                child: const Icon(Icons.close, size: 14, color: Colors.white),
                              ),
                            ),
                          ),
                        ]),
                    ]),
                  ),
              ]),
            ),
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: _importing ? null : _import,
            child: Text(_importing ? '导入中…' : '导入 ${_questions.length} 题'),
          ),
        ),
      ),
    );
  }
}
