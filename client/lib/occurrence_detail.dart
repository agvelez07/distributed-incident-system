import 'package:material_ui/material_ui.dart';

import 'main.dart';
import 'new_occurrence.dart';
import 'occurrence.dart';
import 'occurrence_service.dart';

const nextStatus = {
  'open': 'processing',
  'processing': 'completed',
  'completed': 'open',
};

class OccurrenceDetailPage extends StatefulWidget {
  final Occurrence occurrence;

  const OccurrenceDetailPage({super.key, required this.occurrence});

  @override
  State<OccurrenceDetailPage> createState() => _OccurrenceDetailPageState();
}

class _OccurrenceDetailPageState extends State<OccurrenceDetailPage> {
  final service = OccurrenceService();
  bool busy = false;

  Occurrence get o => widget.occurrence;

  Future<void> run(Future<void> Function() action, String message) async {
    setState(() => busy = true);
    try {
      await action();
      if (!mounted) return;
      Navigator.pop(context, message);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(errorMessage(e))));
      setState(() => busy = false);
    }
  }

  Future<void> edit() async {
    final message = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => NewOccurrencePage(occurrence: o)),
    );
    if (message != null && mounted) {
      Navigator.pop(context, message);
    }
  }

  Future<void> askResponsible() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Responsible'),
        content: TextField(controller: controller),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('OK'),
          ),
        ],
      ),
    );
    if (name != null) {
      run(() => service.assignResponsible(o.id, name), 'Responsible assigned');
    }
  }

  Future<void> confirmDelete() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this occurrence?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (yes == true) {
      run(() => service.deleteOccurrence(o.id), 'Occurrence deleted');
    }
  }

  @override
  Widget build(BuildContext context) {
    final next = nextStatus[o.status]!;
    return Scaffold(
      appBar: AppBar(title: Text('Occurrence #${o.id}')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(o.title, style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 8),
            Text(o.description),
            const SizedBox(height: 16),
            Text('Category: ${o.category}'),
            Text('Priority: ${o.priority}'),
            Text('Status: ${o.status}'),
            Text('Responsible: ${o.responsible ?? '-'}'),
            Text('Created: ${o.addedAt}'),
            const SizedBox(height: 20),
            if (busy)
              const CircularProgressIndicator()
            else
              Wrap(
                spacing: 8,
                children: [
                  ElevatedButton(
                    onPressed: () => run(
                      () => service.changeStatus(o.id, next),
                      'Status changed to $next',
                    ),
                    child: Text('Move to $next'),
                  ),
                  ElevatedButton(onPressed: edit, child: const Text('Edit')),
                  ElevatedButton(
                    onPressed: askResponsible,
                    child: const Text('Assign responsible'),
                  ),
                  ElevatedButton(
                    onPressed: confirmDelete,
                    child: const Text('Delete'),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
