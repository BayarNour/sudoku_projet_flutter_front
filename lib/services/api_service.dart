import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/puzzle.dart';

class ApiService {
  final String baseUrl;
  ApiService({this.baseUrl = "http://10.0.2.2:8083/api/sudoku"});
  // Note: for Android emulator use 10.0.2.2. For real device, replace with host IP.

  Future<Puzzle> getPuzzle(String difficulty) async {
    final uri = Uri.parse("$baseUrl/puzzle?difficulty=$difficulty");
    final res = await http.get(uri);
    if (res.statusCode == 200) {
      return Puzzle.fromJson(jsonDecode(res.body));
    } else {
      throw Exception('Failed to load puzzle');
    }
  }

  Future<Puzzle> solve(List<List<int>> grid) async {
    final uri = Uri.parse("$baseUrl/solve");
    final res = await http.post(uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'grid': grid}));
    if (res.statusCode == 200) return Puzzle.fromJson(jsonDecode(res.body));
    throw Exception('Cannot solve');
  }

  Future<bool> check(List<List<int>> grid) async {
    final uri = Uri.parse("$baseUrl/check");
    final res = await http.post(uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'grid': grid}));
    if (res.statusCode == 200) {
      final body = jsonDecode(res.body);
      return body['valid'] == true;
    }
    throw Exception('Check failed');
  }
}
