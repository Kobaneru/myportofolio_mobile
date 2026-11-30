import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/screens/experience_detail_screen.dart';
import 'package:myportofolio_mobile/screens/experience_form.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:myportofolio_mobile/widgets/portfolio_entry_list.dart';
import 'package:provider/provider.dart';

class ExperienceListScreen extends StatefulWidget {
  const ExperienceListScreen({super.key});

  @override
  State<ExperienceListScreen> createState() => _ExperienceListScreenState();
}

class _ExperienceListScreenState extends State<ExperienceListScreen> {
  late Future<List<Experience>> _experiencesFuture;

  @override
  void initState() {
    super.initState();
    _experiencesFuture = context.read<ApiClient>().getExperiences();
  }

  Future<void> _reload() async {
    if (!mounted) return;
    final future = context.read<ApiClient>().getExperiences();
    setState(() {
      _experiencesFuture = future;
    });
    try {
      await future;
    } catch (_) {
      // FutureBuilder displays errors from the same future.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Experiences')),
      drawer: LeftDrawer(onExperienceCreated: _reload),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add Experience',
        onPressed: () async {
          if (!await ensureLoggedIn(context) || !context.mounted) return;
          final created = await Navigator.push<bool>(
            context,
            MaterialPageRoute<bool>(builder: (_) => const ExperienceFormPage()),
          );
          if (created == true) await _reload();
        },
        child: const Icon(Icons.add),
      ),
      body: PortfolioEntryList<Experience>(
        future: _experiencesFuture,
        onRefresh: _reload,
        errorMessage:
            'Failed to load experiences. Check your connection and try again.',
        emptyMessage: 'No experiences found.',
        itemBuilder: (context, experience) {
          final period = experience.endedAt.isNotEmpty
              ? '${experience.startedAt} - ${experience.endedAt}'
              : '${experience.startedAt} - Present';

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              title: Text(
                experience.title,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${experience.category} • $period',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      experience.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        ExperienceDetailScreen(experience: experience),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
