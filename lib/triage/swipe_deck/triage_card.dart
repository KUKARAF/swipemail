import 'package:flutter/material.dart';

import '../../core/db/app_database.dart';

/// A single card in the triage swipe deck, showing just enough of a
/// message to decide whether to trust its category, correct it, or
/// promote it to a favorite contact / important topic.
class TriageCard extends StatelessWidget {
  final Message message;

  const TriageCard({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Align(
              alignment: Alignment.topRight,
              child: Chip(
                label: Text(message.category ?? 'Uncategorized'),
                backgroundColor: message.category == null
                    ? theme.colorScheme.surfaceContainerHighest
                    : theme.colorScheme.secondaryContainer,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              message.fromName ?? message.fromAddress,
              style: theme.textTheme.titleMedium,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (message.fromName != null)
              Text(
                message.fromAddress,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.outline),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            const SizedBox(height: 16),
            Text(
              message.subject,
              style: theme.textTheme.headlineSmall,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),
            if (message.snippet != null)
              Expanded(
                child: Text(
                  message.snippet!,
                  style: theme.textTheme.bodyMedium,
                  overflow: TextOverflow.fade,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
