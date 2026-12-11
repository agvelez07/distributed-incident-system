import 'package:material_ui/material_ui.dart';

import 'main.dart';
import 'occurrence_service.dart';

class NewOccurrencePage extends StatefulWidget {
  const NewOccurrencePage({super.key});

  @override
  State<NewOccurrencePage> createState() => _NewOccurrencePageState();
}

class _NewOccurrencePageState extends State<NewOccurrencePage> {
  final service = OccurrenceService();
  final title = TextEditingController();
  final description = TextEditingController();
  String category = 'hardware';
  String priority = 'low';
  bool saving = false;

  Future<void> save() async {
    setState(() => saving = true);
    try {
      await service.createOccurrence(
        title.text,
        description.text,
        category,
        priority,
      );
      if (!mounted) return;
      Navigator.pop(context, 'Occurrence created');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(errorMessage(e))));
      setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New occurrence')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: title,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            TextField(
              controller: description,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            DropdownButton<String>(
              value: category,
              items: [
                'hardware',
                'software',
                'network',
                'accesses',
                'others',
              ].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) => setState(() => category = v!),
            ),
            DropdownButton<String>(
              value: priority,
              items: [
                'low',
                'medium',
                'high',
              ].map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
              onChanged: (v) => setState(() => priority = v!),
            ),
            saving
                ? const CircularProgressIndicator()
                : ElevatedButton(onPressed: save, child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}
