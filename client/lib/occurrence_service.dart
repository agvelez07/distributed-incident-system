import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'occurrence.dart';

class HttpStatusException implements Exception {
  final int statusCode;
  final String message;

  HttpStatusException(this.statusCode, this.message);

  @override
  String toString() => message;
}

class OccurrenceService {
  static const String baseUrl = 'http://127.0.0.1:5000';
  static const Duration timeout = Duration(seconds: 5);
  static const Map<String, String> jsonHeaders = {
    'Content-Type': 'application/json',
  };

  HttpStatusException _error(http.Response response) {
    String message = 'HTTP error ${response.statusCode}';
    try {
      final data = jsonDecode(response.body);
      if (data is Map<String, dynamic> && data['error'] is String) {
        message = data['error'] as String;
      }
    } catch (_) {}
    return HttpStatusException(response.statusCode, message);
  }

  Future<List<Occurrence>> getOccurrences({
    String? status,
    String? priority,
    String? category,
  }) async {
    final query = <String, String>{};
    if (status != null) query['status'] = status;
    if (priority != null) query['priority'] = priority;
    if (category != null) query['category'] = category;

    final uri = Uri.parse('$baseUrl/occurrences')
        .replace(queryParameters: query.isEmpty ? null : query);
    final response = await http.get(uri).timeout(timeout);

    if (response.statusCode != 200) {
      throw _error(response);
    }

    final data = jsonDecode(response.body);
    if (data is! List) {
      throw const FormatException('A list of occurrences was expected.');
    }

    return data.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Invalid occurrence format.');
      }
      try {
        return Occurrence.fromJson(item);
      } on TypeError {
        throw const FormatException('Invalid occurrence fields.');
      }
    }).toList();
  }

  Future<Summary> getSummary() async {
    final response = await http
        .get(Uri.parse('$baseUrl/occurrences/summary'))
        .timeout(timeout);

    if (response.statusCode != 200) {
      throw _error(response);
    }

    final data = jsonDecode(response.body);
    if (data is! Map<String, dynamic>) {
      throw const FormatException('A summary was expected.');
    }

    try {
      return Summary.fromJson(data);
    } on TypeError {
      throw const FormatException('Invalid summary fields.');
    }
  }

  Future<void> createOccurrence(
    String title,
    String description,
    String category,
    String priority,
  ) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl/occurrences'),
          headers: jsonHeaders,
          body: jsonEncode({
            'title': title,
            'description': description,
            'category': category,
            'priority': priority,
          }),
        )
        .timeout(timeout);

    if (response.statusCode != 201) {
      throw _error(response);
    }
  }

  Future<void> updateOccurrence(
    int id,
    String title,
    String description,
    String category,
    String priority,
  ) async {
    final response = await http
        .put(
          Uri.parse('$baseUrl/occurrences/$id'),
          headers: jsonHeaders,
          body: jsonEncode({
            'title': title,
            'description': description,
            'category': category,
            'priority': priority,
          }),
        )
        .timeout(timeout);

    if (response.statusCode != 200) {
      throw _error(response);
    }
  }

  Future<void> changeStatus(int id, String status) async {
    final response = await http
        .patch(
          Uri.parse('$baseUrl/occurrences/$id/status'),
          headers: jsonHeaders,
          body: jsonEncode({'status': status}),
        )
        .timeout(timeout);

    if (response.statusCode != 200) {
      throw _error(response);
    }
  }

  Future<void> assignResponsible(int id, String name) async {
    final response = await http
        .patch(
          Uri.parse('$baseUrl/occurrences/$id/responsible'),
          headers: jsonHeaders,
          body: jsonEncode({'responsible': name}),
        )
        .timeout(timeout);

    if (response.statusCode != 200) {
      throw _error(response);
    }
  }

  Future<void> deleteOccurrence(int id) async {
    final response = await http
        .delete(Uri.parse('$baseUrl/occurrences/$id'))
        .timeout(timeout);

    if (response.statusCode != 204) {
      throw _error(response);
    }
  }
}
