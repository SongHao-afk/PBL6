import 'package:flutter/material.dart';

class EmptyHistoryView extends StatelessWidget {
  const EmptyHistoryView({
    super.key,
    required this.onScan,
    this.filtered = false,
  });
  final VoidCallback onScan;
  final bool filtered;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 56, horizontal: 20),
    child: Column(
      children: [
        Icon(
          filtered ? Icons.search_off_rounded : Icons.travel_explore_rounded,
          size: 60,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(height: 24),
        Text(
          filtered ? 'No matching scans' : 'Your scans start here',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 10),
        Text(
          filtered
              ? 'Try another URL or change the filter.'
              : 'Completed scans are saved on this device.\nYour history is empty until your first result.',
          textAlign: TextAlign.center,
          style: const TextStyle(height: 1.6),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: onScan,
          icon: const Icon(Icons.radar),
          label: const Text('Go to Scanner'),
        ),
      ],
    ),
  );
}

Future<bool> confirmClearHistory(BuildContext context) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear all scan history?'),
        content: const Text(
          'This removes saved URLs and results from this device. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep history'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear all'),
          ),
        ],
      ),
    ) ??
    false;
