import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';

import '../../core/db/app_database.dart';
import '../../llm/prompt_tweak_agent.dart';
import '../favorites/favorites_repository.dart';
import '../topics/topics_repository.dart';
import 'triage_card.dart';

/// Tinder-style swipe triage deck for a single account's uncategorized
/// inbox backlog.
///
/// - Swipe right: trust the assigned category, archive the message.
/// - Swipe left: opens a correction prompt (future: prompt-tweak agent).
/// - Swipe up: opens a promote-to-favorite/topic prompt (future: real
///   Topic/FavoriteContact creation).
class TriageDeckScreen extends StatefulWidget {
  final AppDatabase db;
  final int accountId;

  const TriageDeckScreen({
    super.key,
    required this.db,
    required this.accountId,
  });

  @override
  State<TriageDeckScreen> createState() => _TriageDeckScreenState();
}

class _TriageDeckScreenState extends State<TriageDeckScreen> {
  final _controller = CardSwiperController();

  bool _loading = true;
  List<Message> _messages = const [];

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadMessages() async {
    final messages = await (widget.db.select(widget.db.messages)
          ..where((tbl) =>
              tbl.accountId.equals(widget.accountId) &
              tbl.isArchived.equals(false))
          ..orderBy([(tbl) => OrderingTerm.desc(tbl.receivedAt)]))
        .get();
    if (!mounted) return;
    setState(() {
      _messages = messages;
      _loading = false;
    });
  }

  Future<void> _archiveMessage(Message message) async {
    await (widget.db.update(widget.db.messages)
          ..where((tbl) => tbl.id.equals(message.id)))
        .write(const MessagesCompanion(isArchived: Value(true)));
  }

  /// Swipe-left hook: ask the user what category this email should
  /// actually be, as a stand-in for the real prompt-tweak agent flow.
  Future<void> _showCorrectionDialog(Message message) async {
    final controller = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('What should this email be instead?'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'e.g. "friends", "billing_info", or a topic name',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                final correctedCategory = controller.text.trim();
                Navigator.of(dialogContext).pop();
                if (correctedCategory.isEmpty) return;
                await PromptTweakAgent(widget.db).applyCorrectionAndRecategorize(
                  db: widget.db,
                  messageId: message.id,
                  correctedCategory: correctedCategory,
                );
              },
              child: const Text('Submit'),
            ),
          ],
        );
      },
    );
  }

  /// Swipe-up hook: ask the user whether to promote the sender to a
  /// favorite contact, or the message into an important topic.
  Future<void> _showPromoteDialog(Message message) async {
    final topicNameController = TextEditingController(text: message.subject);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Promote this email'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Add the sender as a favorite contact, or create an '
                'important topic from this email?',
              ),
              const SizedBox(height: 12),
              TextField(
                controller: topicNameController,
                decoration: const InputDecoration(
                  labelText: 'Topic name (used if creating a topic)',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(dialogContext).pop();
                await addFavorite(
                  widget.db,
                  emailAddress: message.fromAddress,
                  displayName: message.fromName,
                  biasCategory: 'friends',
                );
              },
              child: const Text('Add as favorite contact'),
            ),
            FilledButton(
              onPressed: () async {
                final topicName = topicNameController.text.trim();
                Navigator.of(dialogContext).pop();
                if (topicName.isEmpty) return;
                await createTopic(
                  widget.db,
                  name: topicName,
                  triggerDescription: message.subject,
                );
              },
              child: const Text('Create important topic'),
            ),
          ],
        );
      },
    );
  }

  Future<bool> _onSwipe(
    int previousIndex,
    int? currentIndex,
    CardSwiperDirection direction,
  ) async {
    final message = _messages[previousIndex];

    if (direction == CardSwiperDirection.right) {
      await _archiveMessage(message);
    } else if (direction == CardSwiperDirection.left) {
      await _showCorrectionDialog(message);
    } else if (direction == CardSwiperDirection.top) {
      await _showPromoteDialog(message);
    }

    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Triage')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _messages.isEmpty
              ? const Center(
                  child: Text(
                    'All caught up!',
                    style: TextStyle(fontSize: 20),
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: CardSwiper(
                    controller: _controller,
                    cardsCount: _messages.length,
                    isLoop: false,
                    numberOfCardsDisplayed:
                        _messages.length < 2 ? 1 : 2,
                    onSwipe: _onSwipe,
                    onEnd: () {
                      setState(() {
                        _messages = const [];
                      });
                    },
                    cardBuilder: (
                      context,
                      index,
                      horizontalOffsetPercentage,
                      verticalOffsetPercentage,
                    ) {
                      return TriageCard(message: _messages[index]);
                    },
                  ),
                ),
    );
  }
}
