import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter/material.dart';

import '../core/db/app_database.dart';
import '../llm/model_settings_screen.dart';
import '../mail/inbox_sync_service.dart';
import '../triage/categories/categories_repository.dart';
import '../triage/categories/categories_screen.dart';
import '../triage/favorites/favorites_screen.dart';
import '../triage/swipe_deck/triage_deck_screen.dart';
import '../triage/topics/topics_screen.dart';
import 'compose_screen.dart';
import 'folders_screen.dart';
import 'search_screen.dart';
import 'thread_screen.dart';

/// Simple cached-message list for a single account, with pull-to-refresh
/// IMAP sync via [InboxSyncService].
class InboxScreen extends StatefulWidget {
  final AppDatabase db;
  final int accountId;

  const InboxScreen({super.key, required this.db, required this.accountId});

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  final _syncService = InboxSyncService();
  final _categoriesRepository = CategoriesRepository();

  bool _loading = true;
  List<Message> _messages = const [];

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  Future<void> _loadMessages() async {
    final messages = await (widget.db.select(widget.db.messages)
          ..where((tbl) => tbl.accountId.equals(widget.accountId))
          ..orderBy([(tbl) => OrderingTerm.desc(tbl.receivedAt)]))
        .get();

    final categoryVisibility = await _categoriesRepository.getAllVisibilities(widget.db);
    final favorites = await widget.db.select(widget.db.favoriteContacts).get();
    final favoriteVisibilityByEmail = {
      for (final favorite in favorites) favorite.emailAddress: favorite.visibility,
    };

    final visibleMessages = messages.where((message) {
      final effectiveVisibility = favoriteVisibilityByEmail[message.fromAddress] ??
          categoryVisibility[message.category] ??
          CategoriesRepository.defaultVisibility;
      return effectiveVisibility != 'hidden';
    }).toList();

    if (!mounted) return;
    setState(() {
      _messages = visibleMessages;
      _loading = false;
    });
  }

  Future<void> _onRefresh() async {
    await _syncService.syncInbox(widget.db, widget.accountId);
    await _loadMessages();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inbox'),
        actions: [
          IconButton(
            tooltip: 'Search',
            icon: const Icon(Icons.search),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => SearchScreen(
                    db: widget.db,
                    accountId: widget.accountId,
                  ),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Folders',
            icon: const Icon(Icons.folder_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => FoldersScreen(
                    db: widget.db,
                    accountId: widget.accountId,
                  ),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Compose',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ComposeScreen(
                    db: widget.db,
                    accountId: widget.accountId,
                    mode: ComposeMode.new_,
                  ),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Important topics',
            icon: const Icon(Icons.label_outline),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => TopicsScreen(db: widget.db),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Favorite contacts',
            icon: const Icon(Icons.star_outline),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => FavoritesScreen(db: widget.db),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'AI model settings',
            icon: const Icon(Icons.smart_toy_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ModelSettingsScreen(database: widget.db),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Categories',
            icon: const Icon(Icons.category_outlined),
            onPressed: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => CategoriesScreen(db: widget.db),
                ),
              );
              await _loadMessages();
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Triage deck',
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => TriageDeckScreen(
                db: widget.db,
                accountId: widget.accountId,
              ),
            ),
          );
        },
        child: const Icon(Icons.swipe),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _onRefresh,
              child: _messages.isEmpty
                  ? ListView(
                      // ListView so RefreshIndicator's pull gesture works
                      // even with zero items.
                      children: const [
                        SizedBox(height: 200),
                        Center(
                          child: Text('No messages yet — pull to refresh'),
                        ),
                      ],
                    )
                  : ListView.builder(
                      itemCount: _messages.length,
                      itemBuilder: (context, index) {
                        final message = _messages[index];
                        return ListTile(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => ThreadScreen(
                                  db: widget.db,
                                  messageId: message.id,
                                ),
                              ),
                            );
                          },
                          title: Text(
                            message.fromName ?? message.fromAddress,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                message.subject,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                              if (message.snippet != null)
                                Text(
                                  message.snippet!,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                            ],
                          ),
                          trailing: Chip(
                            label: Text(message.category ?? 'Uncategorized'),
                          ),
                          isThreeLine: true,
                        );
                      },
                    ),
            ),
    );
  }
}
