import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/project.dart';

class ProjectDetailScreen extends StatelessWidget {
  const ProjectDetailScreen({super.key, required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Detail Proyek')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (project.projectImageUrl.isNotEmpty)
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              project.projectImageUrl,
              height: 220,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
        Text(project.title, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 12),
        Text(project.description),
        const SizedBox(height: 12),
        Text('Teknologi: ${project.techStack}'),
        const SizedBox(height: 8),
        SelectableText('Tautan: ${project.projectUrl}'),
      ],
    ),
  );
}
