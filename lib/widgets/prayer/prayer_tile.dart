import 'package:flutter/material.dart';

import '../../data/database/app_database.dart';
import '../../models/enums.dart';
import '../../utils/formatters.dart';
import '../../utils/markdown_utils.dart';

/// Petición en la lista: título, vista previa y tiempo de espera.
class PrayerTile extends StatelessWidget {
  const PrayerTile({super.key, required this.prayer, required this.onTap});

  final PrayerRequest prayer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final preview = markdownToPlainText(prayer.descriptionMarkdown);
    final answeredAt = prayer.answeredAt;

    final dateLine = prayer.status == PrayerStatus.answered && answeredAt != null
        ? 'Respondida el ${formatDate(answeredAt)} · '
            '${daysLabel(daysBetween(prayer.createdAt, answeredAt))} después'
        : 'Desde ${formatDate(prayer.createdAt)} · '
            '${daysLabel(daysBetween(prayer.createdAt, DateTime.now()))}';

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              prayer.title.isEmpty ? 'Sin título' : prayer.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium,
            ),
            if (preview.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                preview,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
            const SizedBox(height: 4),
            Text(
              dateLine,
              style: theme.textTheme.labelSmall
                  ?.copyWith(color: theme.colorScheme.outline),
            ),
          ],
        ),
      ),
    );
  }
}
