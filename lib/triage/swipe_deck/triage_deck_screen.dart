import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';

import '../../core/db/app_database.dart';
import '../../llm/prompt_tweak_agent.dart';
import '../favorites/favorites_repository.dart';
import '../topics/topics_repository.dart';
import 'triage_card.dart';

/// Tinder-style swipe triage deck for a single account's inbox backlog.
///
/// - Swipe right: trust the assigned category, archive the message.
/// - Swipe left: opens a correction prompt handled by the prompt-tweak agent.
/// - Swipe up: opens a promote-to-favorite/topic prompt.
///
/// Cancelling either dialog keeps the card in the deck, and the undo button
/// at the bottom reverses the last completed swipe (including its database
/// side effects).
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

enum _PromoteChoice { favorite, topic }

class _PromoteResult {
  final _PromoteChoice choice;
  final String topicName;

  const _PromoteResult(this.choice, this.topicName);
}

/// One completed swipe, with everything needed to reverse its side effects.
class _SwipeAction {
  final int messageId;
  final CardSwiperDirection direction;
  final int? favoriteId;
  final int? topicId;
  final CorrectionResult? correction;
  final bool wasLastCard;

  const _SwipeAction({
    required this.messageId,
    required this.direction,
    this.favoriteId,
    this.topicId,
    this.correction,
    this.wasLastCard = false,
  });
}

class _TriageDeckScreenState extends State<TriageDeckScreen> {
  final _controller = CardSwiperController();

  bool _loading = true;
  List<Message> _messages = const [];
  final List<_SwipeAction> _history = [];

  /// Set when the last card is swiped away: the swiper must stay mounted
  /// (with the full card list) so its undo can bring the card back, while
  /// the UI shows the "all caught up" state instead.
  bool _deckFinished = false;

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
  /// actually be. Returns the typed correction, or null if cancelled.
  Future<String?> _showCorrectionDialog(Message message) async {
    final controller = TextEditingController();

    final result = await showDialog<String>(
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
              onPressed: () {
                final userText = controller.text.trim();
                Navigator.of(dialogContext)
                    .pop(userText.isEmpty ? null : userText);
              },
              child: const Text('Submit'),
            ),
          ],
        );
      },
    );
    controller.dispose();
    return result;
  }

  /// Swipe-up hook: ask the user whether to promote the sender to a
  /// favorite contact, or the message into an important topic. Returns
  /// null if cancelled.
  Future<_PromoteResult?> _showPromoteDialog(Message message) async {
    final topicNameController = TextEditingController(text: message.subject);

    final result = await showDialog<_PromoteResult>(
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
              onPressed: () => Navigator.of(dialogContext)
                  .pop(const _PromoteResult(_PromoteChoice.favorite, '')),
              child: const Text('Add as favorite contact'),
            ),
            FilledButton(
              onPressed: () {
                final topicName = topicNameController.text.trim();
                Navigator.of(dialogContext).pop(topicName.isEmpty
                    ? null
                    : _PromoteResult(_PromoteChoice.topic, topicName));
              },
              child: const Text('Create important topic'),
            ),
          ],
        );
      },
    );
    topicNameController.dispose();
    return result;
  }

  Future<bool> _onSwipe(
    int previousIndex,
    int? currentIndex,
    CardSwiperDirection direction,
  ) async {
    final message = _messages[previousIndex];
    final wasLastCard = previousIndex == _messages.length - 1;

    if (direction == CardSwiperDirection.right) {
      await _archiveMessage(message);
      _history.add(_SwipeAction(
        messageId: message.id,
        direction: direction,
        wasLastCard: wasLastCard,
      ));
      return true;
    }

    if (direction == CardSwiperDirection.left) {
      final userText = await _showCorrectionDialog(message);
      // Cancelled (or empty): return false so the swiper keeps the card.
      if (userText == null) return false;
      final correction =
          await PromptTweakAgent(widget.db).applyCorrectionAndRecategorize(
        messageId: message.id,
        userText: userText,
      );
      _history.add(_SwipeAction(
        messageId: message.id,
        direction: direction,
        correction: correction,
        wasLastCard: wasLastCard,
      ));
      return true;
    }

    if (direction == CardSwiperDirection.top) {
      final choice = await _showPromoteDialog(message);
      if (choice == null) return false;
      int? favoriteId;
      int? topicId;
      if (choice.choice == _PromoteChoice.favorite) {
        favoriteId = await addFavorite(
          widget.db,
          emailAddress: message.fromAddress,
          displayName: message.fromName,
          biasCategory: 'friends',
        );
      } else {
        topicId = await createTopic(
          widget.db,
          name: choice.topicName,
          triggerDescription: message.subject,
        );
      }
      _history.add(_SwipeAction(
        messageId: message.id,
        direction: direction,
        favoriteId: favoriteId,
        topicId: topicId,
        wasLastCard: wasLastCard,
      ));
      return true;
    }

    return false;
  }

  bool _onUndo(int? previousIndex, int currentIndex, CardSwiperDirection direction) {
    if (_history.isEmpty) return false;
    final action = _history.removeLast();
    _reverseSideEffects(action);
    if (action.wasLastCard) {
      setState(() => _deckFinished = false);
    }
    return true;
  }

  Future<void> _reverseSideEffects(_SwipeAction action) async {
    final db = widget.db;
    switch (action.direction) {
      case CardSwiperDirection.right:
        await (db.update(db.messages)
              ..where((tbl) => tbl.id.equals(action.messageId)))
            .write(const MessagesCompanion(isArchived: Value(false)));
      case CardSwiperDirection.top:
        if (action.favoriteId != null) {
          await removeFavorite(db, action.favoriteId!);
        }
        if (action.topicId != null) {
          await (db.delete(db.topics)
                ..where((tbl) => tbl.id.equals(action.topicId!)))
              .go();
        }
      case CardSwiperDirection.left:
        final correction = action.correction;
        if (correction != null) {
          await (db.delete(db.promptAdjustments)
                ..where((tbl) => tbl.id.equals(correction.adjustmentId)))
              .go();
          await (db.update(db.messages)
                ..where((tbl) => tbl.id.equals(action.messageId)))
              .write(MessagesCompanion(
            category: Value(correction.previousCategory),
            categoryConfidence: Value(correction.previousConfidence),
            llmModelUsed: Value(correction.previousModelUsed),
          ));
        }
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final canUndo = _history.isNotEmpty;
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
              : Column(
                  children: [
                    Expanded(
                      child: Stack(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(bottom: 24),
                            child: CardSwiper(
                              controller: _controller,
                              cardsCount: _messages.length,
                              isLoop: false,
                              numberOfCardsDisplayed:
                                  _messages.length < 2 ? 1 : 2,
                              onSwipe: _onSwipe,
                              onUndo: _onUndo,
                              onEnd: () {
                                setState(() => _deckFinished = true);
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
                          if (_deckFinished)
                            const Positioned.fill(
                              child: IgnorePointer(
                                child: Center(
                                  child: Text(
                                    'All caught up!',
                                    style: TextStyle(fontSize: 20),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: TextButton.icon(
                        onPressed: canUndo ? () => _controller.undo() : null,
                        icon: const Icon(Icons.undo),
                        label: const Text('Undo'),
                      ),
                    ),
                  ],
                ),
    );
  }
}
