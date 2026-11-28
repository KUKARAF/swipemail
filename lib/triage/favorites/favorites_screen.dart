import 'package:flutter/material.dart';

import '../../core/db/app_database.dart';
import '../../core/secure_storage/secrets_store.dart';
import '../categories/categories_screen.dart' show promptToConnectPriorityNotify;
import 'favorites_repository.dart';

/// List + CRUD for favorite contacts, each biasing `CategorizationAgent`
/// toward a chosen category, plus a dialog to add new ones.
class FavoritesScreen extends StatefulWidget {
  final AppDatabase db;

  const FavoritesScreen({super.key, required this.db});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final _repository = FavoritesRepository();

  bool _loading = true;
  List<FavoriteContact> _favorites = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final favorites = await _repository.getFavorites(widget.db);
    if (!mounted) return;
    setState(() {
      _favorites = favorites;
      _loading = false;
    });
  }

  Future<void> _remove(FavoriteContact contact) async {
    await _repository.removeFavorite(widget.db, contact.id);
    await _load();
  }

  Future<void> _onVisibilitySelected(
    FavoriteContact contact,
    String newVisibility,
  ) async {
    if (newVisibility == contact.visibility) return;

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

    await _repository.setContactVisibility(widget.db, contact.id, newVisibility);
    await _load();
  }

  Future<void> _showNewFavoriteDialog() async {
    final emailController = TextEditingController();
    final nameController = TextEditingController();
    var biasCategory = 'friends';

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: const Text('New favorite contact'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: emailController,
                    autofocus: true,
                    decoration: const InputDecoration(labelText: 'Email address'),
                  ),
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Display name'),
                  ),
                  DropdownButtonFormField<String>(
                    initialValue: biasCategory,
                    decoration: const InputDecoration(labelText: 'Bias category'),
                    items: const [
                      DropdownMenuItem(value: 'friends', child: Text('friends')),
                      DropdownMenuItem(value: 'event', child: Text('event')),
                      DropdownMenuItem(
                          value: 'billing_info', child: Text('billing_info')),
                      DropdownMenuItem(
                          value: 'account_info', child: Text('account_info')),
                    ],
                    onChanged: (value) {
                      if (value == null) return;
                      setDialogState(() => biasCategory = value);
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () async {
                    final email = emailController.text.trim();
                    final name = nameController.text.trim();
                    Navigator.of(dialogContext).pop();
                    if (email.isEmpty) return;
                    await _repository.addFavorite(
                      widget.db,
                      emailAddress: email,
                      displayName: name.isEmpty ? null : name,
                      biasCategory: biasCategory,
                    );
                    await _load();
                  },
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favorite contacts')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showNewFavoriteDialog,
        icon: const Icon(Icons.add),
        label: const Text('New favorite'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _favorites.isEmpty
              ? const Center(child: Text('No favorite contacts yet.'))
              : ListView.builder(
                  itemCount: _favorites.length,
                  itemBuilder: (context, index) {
                    final contact = _favorites[index];
                    return ListTile(
                      title: Text(contact.displayName ?? contact.emailAddress),
                      subtitle: Text(contact.emailAddress),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Chip(label: Text(contact.biasCategory)),
                          const SizedBox(width: 8),
                          SegmentedButton<String>(
                            segments: const [
                              ButtonSegment(value: 'hidden', label: Text('Hidden')),
                              ButtonSegment(value: 'visible', label: Text('Visible')),
                              ButtonSegment(
                                  value: 'important', label: Text('Important')),
                            ],
                            selected: {contact.visibility},
                            onSelectionChanged: (selection) {
                              _onVisibilitySelected(contact, selection.first);
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => _remove(contact),
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}
