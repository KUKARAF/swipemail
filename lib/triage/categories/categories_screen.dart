import 'package:flutter/material.dart';

import '../../core/db/app_database.dart';
import '../../core/secure_storage/secrets_store.dart';
import 'categories_repository.dart';

/// Shown the first time a visibility selector (category or favorite
/// contact) is set to "important" while no priority-notify API token is
/// configured yet. Returns `true` if the user saved a token and the caller
/// should apply the pending visibility change, or `false` if the change
/// should be reverted.
Future<bool> promptToConnectPriorityNotify(BuildContext context) async {
  final tokenController = TextEditingController();

  final saved = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Connect priority-notify'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Important categories send a push notification via '
              'priority-notify. Paste your API token from the '
              'priority-notify web UI to enable this.',
            ),
            const SizedBox(height: 12),
            TextField(
              controller: tokenController,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'API token'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final token = tokenController.text.trim();
              if (token.isEmpty) {
                Navigator.of(dialogContext).pop(false);
                return;
              }
              await SecretsStore().saveNotifyApiToken(token);
              if (!dialogContext.mounted) return;
              Navigator.of(dialogContext).pop(true);
            },
            child: const Text('Save & Enable'),
          ),
        ],
      );
    },
  );

  return saved ?? false;
}

/// List + 3-way visibility selector (Hidden / Visible / Important) for
/// every category name known to the app (fixed + learned). Selecting
/// "important" for the first time without a priority-notify API token
/// configured shows [promptToConnectPriorityNotify] before applying.
class CategoriesScreen extends StatefulWidget {
  final AppDatabase db;

  const CategoriesScreen({super.key, required this.db});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final _repository = CategoriesRepository();

  bool _loading = true;
  List<String> _categoryNames = const [];
  Map<String, String> _visibilityByName = const {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final names = await _repository.getAllKnownCategoryNames(widget.db);
    final visibilities = <String, String>{};
    for (final name in names) {
      visibilities[name] = await _repository.getVisibility(widget.db, name);
    }
    if (!mounted) return;
    setState(() {
      _categoryNames = names;
      _visibilityByName = visibilities;
      _loading = false;
    });
  }

  Future<void> _onVisibilitySelected(String categoryName, String newVisibility) async {
    final previous = _visibilityByName[categoryName] ?? CategoriesRepository.defaultVisibility;
    if (newVisibility == previous) return;

    if (newVisibility == 'important') {
      final token = await SecretsStore().readNotifyApiToken();
      if (token == null || token.isEmpty) {
        if (!mounted) return;
        final connected = await promptToConnectPriorityNotify(context);
        if (!connected) {
          return; // Reverted: leave selection at its previous value.
        }
      }
    }

    await _repository.setVisibility(widget.db, categoryName, newVisibility);
    if (!mounted) return;
    setState(() {
      _visibilityByName = {..._visibilityByName, categoryName: newVisibility};
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Categories')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _categoryNames.length,
              itemBuilder: (context, index) {
                final name = _categoryNames[index];
                final visibility =
                    _visibilityByName[name] ?? CategoriesRepository.defaultVisibility;
                return ListTile(
                  title: Text(name),
                  trailing: SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'hidden', label: Text('Hidden')),
                      ButtonSegment(value: 'visible', label: Text('Visible')),
                      ButtonSegment(value: 'important', label: Text('Important')),
                    ],
                    selected: {visibility},
                    onSelectionChanged: (selection) {
                      _onVisibilitySelected(name, selection.first);
                    },
                  ),
                );
              },
            ),
    );
  }
}
