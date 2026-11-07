import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import 'providers.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});
  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _endpoint = TextEditingController();
  final _apiKey = TextEditingController();
  final _model = TextEditingController();
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final repo = ref.read(repoProvider);
    final c = await repo.getApiConfig();
    if (!mounted) return;
    setState(() {
      _endpoint.text = c.endpoint;
      _apiKey.text = c.apiKey;
      _model.text = c.model;
      _loaded = true;
    });
  }

  Future<void> _save() async {
    final repo = ref.read(repoProvider);
    await repo.saveApiConfig(ApiConfig(
      endpoint: _endpoint.text.trim(),
      apiKey: _apiKey.text.trim(),
      model: _model.text.trim(),
    ));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('已保存')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        TextField(controller: _endpoint, decoration: const InputDecoration(labelText: 'Endpoint（OpenAI 兼容）')),
        TextField(controller: _apiKey, decoration: const InputDecoration(labelText: 'API Key'), obscureText: true),
        TextField(controller: _model, decoration: const InputDecoration(labelText: 'Model')),
        const SizedBox(height: 16),
        FilledButton(onPressed: _save, child: const Text('保存')),
      ]),
    );
  }
}
