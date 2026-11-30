import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/education.dart';

class EducationDetailScreen extends StatelessWidget {
  const EducationDetailScreen({required this.education, super.key});

  final Education education;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(education.institutionName)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              education.institutionName,
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Degree: ${education.degree.isEmpty ? '—' : education.degree}',
            ),
            Text('Started at: ${education.startedAt}'),
            Text('Ended at: ${education.endedAt}'),
            const SizedBox(height: 16),
            Text('Description', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(education.description.isEmpty ? '—' : education.description),
            const SizedBox(height: 16),
            Text('Stars: ${education.starCount}'),
            Text(
              'Starred by: ${education.starredByNames.isEmpty ? '—' : education.starredByNames}',
            ),
            Text('Starred in this view: ${education.isStarred ? 'Yes' : 'No'}'),
            const SizedBox(height: 16),
            SelectableText('ID: ${education.id ?? '—'}'),
          ],
        ),
      ),
    );
  }
}
