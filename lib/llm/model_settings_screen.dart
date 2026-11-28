import 'package:flutter/material.dart';

import '../core/db/app_database.dart';
import '../core/secure_storage/secrets_store.dart';
import 'model_registry.dart';

/// Minimal settings screen: lists featured + custom LLM models (highlighting
/// the current default), lets the user add a custom model id, and lets the
/// user paste/save the LiteLLM API key.
class ModelSettingsScreen extends StatefulWidget {
  const ModelSettingsScreen({super.key, required this.database});

  final AppDatabase database;

  @override
  State<ModelSettingsScreen> createState() => _ModelSettingsScreenState();
}

class _ModelSettingsScreenState extends State<ModelSettingsScreen> {
  late final ModelRegistryRepository _registry = ModelRegistryRepository(widget.database);
  final _secretsStore = SecretsStore();

  final _customModelController = TextEditingController();
  final _apiKeyController = TextEditingController();

  List<LlmModel> _models = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  @override
  void dispose() {
    _customModelController.dispose();
    _apiKeyController.dispose();
    super.dispose();
  }

  Future<void> _bootstrap() async {
    await _registry.seedFeaturedModels();
    final savedKey = await _secretsStore.readLiteLlmApiKey();
    if (savedKey != null) {
      _apiKeyController.text = savedKey;
    }
    await _refreshModels();
  }

  Future<void> _refreshModels() async {
    final models = await _registry.getAllModels();
    if (!mounted) return;
    setState(() {
      _models = models;
      _loading = false;
    });
  }

  Future<void> _onSetDefault(String modelId) async {
    await _registry.setDefaultModel(modelId);
    await _refreshModels();
  }

  Future<void> _onSetOversightDefault(String modelId) async {
    await _registry.setOversightDefaultModel(modelId);
    await _refreshModels();
  }

  Future<void> _onAddCustomModel() async {
    final modelId = _customModelController.text.trim();
    if (modelId.isEmpty) return;

    await _registry.addCustomModel(modelId: modelId, displayName: modelId);
    _customModelController.clear();
    await _refreshModels();
  }

  Future<void> _onSaveApiKey() async {
    final apiKey = _apiKeyController.text.trim();
    await _secretsStore.saveLiteLlmApiKey(apiKey);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('LiteLLM API key saved')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Model Settings')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'LiteLLM API Key',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _apiKeyController,
                  decoration: const InputDecoration(
                    labelText: 'API Key',
                    border: OutlineInputBorder(),
                  ),
                  obscureText: true,
                ),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: _onSaveApiKey,
                  child: const Text('Save API Key'),
                ),
                const Divider(height: 32),
                const Text(
                  'Models',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                for (final model in _models)
                  ListTile(
                    title: Text(model.displayName),
                    subtitle: Text(model.modelId),
                    leading: Icon(
                      model.isFeatured ? Icons.star : Icons.person_outline,
                    ),
                    trailing: model.isDefault
                        ? const Chip(label: Text('Default'))
                        : TextButton(
                            onPressed: () => _onSetDefault(model.modelId),
                            child: const Text('Set default'),
                          ),
                  ),
                const Divider(height: 32),
                const Text(
                  'Oversight model (prompt-correction agent)',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Used when you swipe left and correct a category: this '
                  'model reasons about your correction and decides what to '
                  'learn, independently of the decision model above.',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 8),
                for (final model in _models)
                  ListTile(
                    title: Text(model.displayName),
                    subtitle: Text(model.modelId),
                    leading: Icon(
                      model.isFeatured ? Icons.star : Icons.person_outline,
                    ),
                    trailing: model.isOversightDefault
                        ? const Chip(label: Text('Default'))
                        : TextButton(
                            onPressed: () => _onSetOversightDefault(model.modelId),
                            child: const Text('Set default'),
                          ),
                  ),
                const Divider(height: 32),
                const Text(
                  'Add custom model',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _customModelController,
                  decoration: const InputDecoration(
                    labelText: 'Model id',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: _onAddCustomModel,
                  child: const Text('Add custom model'),
                ),
              ],
            ),
    );
  }
}
