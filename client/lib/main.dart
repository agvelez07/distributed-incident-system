import 'dart:async';

import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import 'new_occurrence.dart';
import 'occurrence.dart';
import 'occurrence_detail.dart';
import 'occurrence_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Occurrences',
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      home: const OccurrenceListPage(),
    );
  }
}

String errorMessage(Object error) {
  if (error is TimeoutException) {
    return 'The server took too long to respond.';
  }
  if (error is http.ClientException) {
    return 'Could not reach the server. Is it running?';
  }
  if (error is FormatException) {
    return 'The server sent an unexpected response.';
  }
  if (error is HttpStatusException) {
    return error.message;
  }
  return 'Something went wrong.';
}

class OccurrenceListPage extends StatefulWidget {
  const OccurrenceListPage({super.key});

  @override
  State<OccurrenceListPage> createState() => _OccurrenceListPageState();
}

class _OccurrenceListPageState extends State<OccurrenceListPage> {
  final service = OccurrenceService();
  late Future<List<Object>> future;

  @override
  void initState() {
    super.initState();
    load();
  }

  void load() {
    setState(() {
      future = Future.wait<Object>([
        service.getSummary(),
        service.getOccurrences(),
      ]);
    });
  }

  Future<void> open(Widget page) async {
    final message = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
    if (message != null) {
      load();
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Occurrences'),
        actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: load)],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => open(const NewOccurrencePage()),
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<Object>>(
        future: future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(errorMessage(snapshot.error!)),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: load,
                    child: const Text('Try again'),
                  ),
                ],
              ),
            );
          }

          final summary = snapshot.data![0] as Summary;
          final occurrences = snapshot.data![1] as List<Occurrence>;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  'Total: ${summary.total}   Open: ${summary.open}   '
                  'Processing: ${summary.processing}   Completed: ${summary.completed}',
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: occurrences.length,
                  itemBuilder: (context, index) {
                    final o = occurrences[index];
                    return ListTile(
                      title: Text(o.title),
                      subtitle: Text(
                        '${o.category} · ${o.priority} · ${o.status}',
                      ),
                      onTap: () => open(OccurrenceDetailPage(occurrence: o)),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
