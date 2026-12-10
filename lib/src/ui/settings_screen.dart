import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import '../design_system/design_system.dart';
import '../services/app_log.dart';
import 'app_log_screen.dart';
import 'providers.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});
  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _endpoint = TextEditingController(),
      _apiKey = TextEditingController(),
      _model = TextEditingController();
  final _imageEndpoint = TextEditingController(),
      _imageKey = TextEditingController(),
      _imageModel = TextEditingController();
  bool _supportsVision = false;
  bool _loaded = false, _saving = false;
  String? _error;
  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _endpoint.dispose();
    _apiKey.dispose();
    _model.dispose();
    _imageEndpoint.dispose();
    _imageKey.dispose();
    _imageModel.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final c = await ref.read(repoProvider).getApiConfig();
      if (!mounted) return;
      setState(() {
        _endpoint.text = c.endpoint;
        _apiKey.text = c.apiKey;
        _model.text = c.model;
        _supportsVision = c.supportsVision;
        _imageEndpoint.text = c.imageConfig.endpoint;
        _imageKey.text = c.imageConfig.apiKey;
        _imageModel.text = c.imageConfig.model;
        _loaded = true;
        _error = null;
      });
    } catch (error, stack) {
      AppLog.record(
        AppLogEvent.settingsRead,
        level: AppLogLevel.error,
        error: error,
        stack: stack,
      );
      if (mounted) setState(() => _error = '模型设置读取失败，请重试。');
    }
  }

  Future<void> _save() async {
    if (_saving) return;
    final uri = Uri.tryParse(_endpoint.text.trim());
    if (uri == null ||
        !uri.hasAuthority ||
        !['http', 'https'].contains(uri.scheme) ||
        _model.text.trim().isEmpty ||
        _apiKey.text.trim().isEmpty) {
      setState(() => _error = '请填写有效的服务地址、API 密钥和模型名称。');
      return;
    }
    final anyImage = [
      _imageEndpoint.text,
      _imageKey.text,
      _imageModel.text,
    ].any((s) => s.trim().isNotEmpty);
    final imageUri = Uri.tryParse(_imageEndpoint.text.trim());
    if (anyImage &&
        (imageUri == null ||
            !imageUri.hasAuthority ||
            !['http', 'https'].contains(imageUri.scheme) ||
            _imageKey.text.trim().isEmpty ||
            _imageModel.text.trim().isEmpty)) {
      setState(() => _error = '图片生成服务地址、密钥、模型需一起填写，或全部留空');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(repoProvider)
          .saveApiConfig(
            ApiConfig(
              endpoint: _endpoint.text.trim(),
              apiKey: _apiKey.text.trim(),
              model: _model.text.trim(),
              supportsVision: _supportsVision,
              imageConfig: ImageApiConfig(
                endpoint: _imageEndpoint.text.trim(),
                apiKey: _imageKey.text.trim(),
                model: _imageModel.text.trim(),
              ),
            ),
          );
      AppLog.record(AppLogEvent.settingsSaved);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('模型设置已保存')));
        if (ModalRoute.of(context)?.isCurrent == true) Navigator.pop(context);
      }
    } catch (error, stack) {
      AppLog.record(
        AppLogEvent.settingsSaved,
        level: AppLogLevel.error,
        error: error,
        stack: stack,
      );
      if (mounted) setState(() => _error = '保存失败，输入内容已保留，请重试。');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => StudyPage(
    title: '全局设置',
    actions: [
      TextButton(
        onPressed: _saving
            ? null
            : () {
                final log = AppLogStore(ref.read(databaseProvider));
                Navigator.push<void>(
                  context,
                  MaterialPageRoute(builder: (_) => AppLogScreen(store: log)),
                );
              },
        child: const Text('应用日志'),
      ),
    ],
    bottomAction: _loaded
        ? StudyButton(label: '保存模型设置', busy: _saving, onPressed: _save)
        : null,
    children: [
      const StudyHeader(
        eyebrow: '模型服务',
        title: '模型服务',
        description: '这里的设置供所有备考配置使用。支持 OpenAI 兼容接口。',
      ),
      if (_error != null) ...[
        StudyNotice(text: _error!, tone: StudyTone.danger),
        const SizedBox(height: 16),
      ],
      if (!_loaded)
        StudyStateView(
          title: _error == null ? '正在读取设置' : '无法读取设置',
          loading: _error == null,
          action: _error == null
              ? null
              : StudyButton(label: '重新读取', onPressed: _load),
        )
      else ...[
        StudyPanel(
          child: Column(
            children: [
              StudyField(
                controller: _endpoint,
                enabled: !_saving,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  labelText: '服务地址 · Endpoint',
                  helperText: '填写服务商提供的兼容接口地址',
                ),
              ),
              StudyField(
                controller: _apiKey,
                enabled: !_saving,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'API 密钥 · Key'),
              ),
              StudyField(
                controller: _model,
                enabled: !_saving,
                decoration: const InputDecoration(
                  labelText: '模型名称 · Model',
                  helperText: '与服务商的模型标识保持一致',
                ),
              ),
            ],
          ),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('模型支持图片输入'),
          subtitle: const Text('按服务商能力确认，用于带图题的实际图片审核'),
          value: _supportsVision,
          onChanged: _saving
              ? null
              : (value) => setState(() => _supportsVision = value),
        ),
        StudySection(
          title: '图片生成服务',
          child: StudyPanel(
            child: Column(
              children: [
                const Text(
                  '程序无法绘制的图片使用此服务生成。支持 OpenAI 兼容的 /images/generations 接口；留空时仅能程序绘图，复杂图题可能生成失败。',
                ),
                const SizedBox(height: 12),
                StudyField(
                  controller: _imageEndpoint,
                  enabled: !_saving,
                  decoration: const InputDecoration(labelText: '图片生成服务地址'),
                ),
                StudyField(
                  controller: _imageKey,
                  enabled: !_saving,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: '图片生成 API 密钥'),
                ),
                StudyField(
                  controller: _imageModel,
                  enabled: !_saving,
                  decoration: const InputDecoration(labelText: '图片生成模型'),
                ),
              ],
            ),
          ),
        ),
        const StudyNotice(text: '生成和解析所需的资料会发送至你配置的模型服务。题库与练习记录保存在本机。'),
      ],
    ],
  );
}
