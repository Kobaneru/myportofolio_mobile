import 'package:flutter/material.dart';

class PortfolioEntryList<T> extends StatelessWidget {
  const PortfolioEntryList({
    required this.future,
    required this.onRefresh,
    required this.errorMessage,
    required this.emptyMessage,
    required this.itemBuilder,
    super.key,
  });

  final Future<List<T>> future;
  final Future<void> Function() onRefresh;
  final String errorMessage;
  final String emptyMessage;
  final Widget Function(BuildContext, T) itemBuilder;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<T>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(errorMessage, textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: onRefresh,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        final entries = snapshot.data ?? <T>[];
        return RefreshIndicator(
          onRefresh: onRefresh,
          child: entries.isEmpty
              ? LayoutBuilder(
                  builder: (context, constraints) => SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: Center(child: Text(emptyMessage)),
                    ),
                  ),
                )
              : ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
                  itemCount: entries.length,
                  itemBuilder: (context, index) =>
                      itemBuilder(context, entries[index]),
                ),
        );
      },
    );
  }
}
