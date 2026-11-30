import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/screens/education_detail_screen.dart';
import 'package:myportofolio_mobile/screens/education_form.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:myportofolio_mobile/widgets/portfolio_entry_list.dart';
import 'package:provider/provider.dart';

class EducationListScreen extends StatefulWidget {
  const EducationListScreen({super.key});

  @override
  State<EducationListScreen> createState() => _EducationListScreenState();
}

class _EducationListScreenState extends State<EducationListScreen> {
  late Future<List<Education>> _educationsFuture;

  @override
  void initState() {
    super.initState();
    _educationsFuture = context.read<ApiClient>().getEducations();
  }

  Future<void> _reload() async {
    if (!mounted) return;
    final future = context.read<ApiClient>().getEducations();
    setState(() {
      _educationsFuture = future;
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
      appBar: AppBar(title: const Text('Education')),
      drawer: LeftDrawer(onEducationCreated: _reload),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add Education',
        onPressed: () async {
          if (await openEducationForm(context)) await _reload();
        },
        child: const Icon(Icons.add),
      ),
      body: PortfolioEntryList<Education>(
        future: _educationsFuture,
        onRefresh: _reload,
        errorMessage: 'Failed to load education entries. Check your connection and try again.',
        emptyMessage: 'No education entries found.',
        itemBuilder: (context, education) {
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              title: Text(
                education.institutionName,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${education.startedAt} - ${education.endedAt}'),
                    if (education.degree.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        education.degree,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => EducationDetailScreen(education: education),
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
