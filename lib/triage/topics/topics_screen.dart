import 'package:flutter/material.dart';

import '../../core/db/app_database.dart';
import 'topics_repository.dart';

/// List + CRUD for user-created "important topics": active topics (eligible
/// for `CategorizationAgent` short-circuit matching) in the main section,
/// archived topics in a collapsible second section, plus a dialog to create
/// new ones.
class TopicsScreen extends StatefulWidget {
  final AppDatabase db;

  const TopicsScreen({super.key, required this.db});

  @override
  State<TopicsScreen> createState() => _TopicsScreenState();
}

class _TopicsScreenState extends State<TopicsScreen> {
  final _repository = TopicsRepository();

  bool _loading = true;
  List<Topic> _active = const [];
  List<Topic> _archived = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final active = await _repository.getActiveTopics(widget.db);
    final archived = await _repository.getArchivedTopics(widget.db);
    if (!mounted) return;
    setState(() {
      _active = active;
      _archived = archived;
      _loading = false;
    });
  }

  Future<void> _archive(Topic topic) async {
    await _repository.archiveTopic(widget.db, topic.id);
    await _load();
  }

  Future<void> _showNewTopicDialog() async {
    final nameController = TextEditingController();
    final triggerController = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('New important topic'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              TextField(
                controller: triggerController,
                decoration: const InputDecoration(
                  labelText: 'Trigger description',
                  hintText: 'What should match this topic?',
                ),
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
                final name = nameController.text.trim();
                final trigger = triggerController.text.trim();
                Navigator.of(dialogContext).pop();
                if (name.isEmpty || trigger.isEmpty) return;
                await _repository.createTopic(
                  widget.db,
                  name: name,
                  triggerDescription: trigger,
                );
                await _load();
              },
              child: const Text('Create'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Important topics')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showNewTopicDialog,
        icon: const Icon(Icons.add),
        label: const Text('New topic'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              children: [
                if (_active.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No active topics yet.'),
                  )
                else
                  ..._active.map(
                    (topic) => ListTile(
                      title: Text(topic.name),
                      subtitle: Text(topic.triggerDescription),
                      trailing: TextButton(
                        onPressed: () => _archive(topic),
                        child: const Text('Archive'),
                      ),
                    ),
                  ),
                if (_archived.isNotEmpty)
                  ExpansionTile(
                    title: Text('Archived (${_archived.length})'),
                    children: _archived
                        .map(
                          (topic) => ListTile(
                            title: Text(topic.name),
                            subtitle: Text(topic.triggerDescription),
                            trailing: const Icon(Icons.archive_outlined),
                          ),
                        )
                        .toList(),
                  ),
              ],
            ),
    );
  }
}
