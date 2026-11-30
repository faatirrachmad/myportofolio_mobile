import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/widgets/date_text.dart';

class ExperienceDetailScreen extends StatelessWidget {
  const ExperienceDetailScreen({super.key, required this.experience});

  final Experience experience;

  @override
  Widget build(BuildContext context) {
    final thumbnail = experience.thumbnail ?? '';
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Pengalaman')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (thumbnail.isNotEmpty) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                thumbnail,
                height: 200,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
            const SizedBox(height: 16),
          ],
          Text(experience.title, style: textTheme.headlineSmall),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(label: Text(experience.categoryLabel)),
              Chip(
                label: Text(
                  experience.isOngoing ? 'Masih berjalan' : 'Selesai',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _DetailRow(
            label: 'Mulai',
            value: experience.startedAt == null
                ? '-'
                : formatDate(experience.startedAt!),
          ),
          _DetailRow(
            label: 'Selesai',
            value: experience.endedAt == null
                ? 'Sekarang'
                : formatDate(experience.endedAt!),
          ),
          if (thumbnail.isNotEmpty)
            _DetailRow(label: 'Thumbnail', value: thumbnail, selectable: true),
          const Divider(height: 32),
          Text('Deskripsi', style: textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(experience.description),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.selectable = false,
  });

  final String label;
  final String value;
  final bool selectable;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 90,
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(child: selectable ? SelectableText(value) : Text(value)),
      ],
    ),
  );
}
