import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';

import '../core/db/app_database.dart';
import 'thread_screen.dart';

/// Simple local search over cached [Messages] for one account: substring
/// match (case-insensitive) across subject, sender address/name and snippet.
///
/// This intentionally relies on Drift's `LIKE`-based `.contains()` filter
/// rather than any full-text-search infrastructure — the cached message set
/// per account is small enough that this is plenty fast.
class SearchScreen extends StatefulWidget {
  final AppDatabase db;
  final int accountId;

  const SearchScreen({super.key, required this.db, required this.accountId});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();

  bool _loading = false;
  String _query = '';
  List<Message> _results = const [];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _runSearch(String query) async {
    final trimmed = query.trim();
    setState(() => _query = trimmed);

    if (trimmed.isEmpty) {
      setState(() => _results = const []);
      return;
    }

    setState(() => _loading = true);

    final db = widget.db;
    final needle = trimmed.toLowerCase();
    final results = await (db.select(db.messages)
          ..where((tbl) =>
              tbl.accountId.equals(widget.accountId) &
              (tbl.subject.lower().contains(needle) |
                  tbl.fromAddress.lower().contains(needle) |
                  tbl.fromName.lower().contains(needle) |
                  tbl.snippet.lower().contains(needle)))
          ..orderBy([(tbl) => OrderingTerm.desc(tbl.receivedAt)]))
        .get();

    if (!mounted) return;
    setState(() {
      _results = results;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Search mail…',
            border: InputBorder.none,
          ),
          textInputAction: TextInputAction.search,
          onSubmitted: _runSearch,
          onChanged: _runSearch,
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _query.isEmpty
              ? const Center(child: Text('Type to search cached mail'))
              : _results.isEmpty
                  ? const Center(child: Text('No matching messages'))
                  : ListView.builder(
                      itemCount: _results.length,
                      itemBuilder: (context, index) {
                        final message = _results[index];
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
    );
  }
}
