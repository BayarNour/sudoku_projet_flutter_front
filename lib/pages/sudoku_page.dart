import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/puzzle.dart';

class SudokuPage extends StatefulWidget {
  const SudokuPage({super.key});

  @override
  State<SudokuPage> createState() => _SudokuPageState();
}

class _SudokuPageState extends State<SudokuPage> {
  final ApiService api = ApiService();
  List<List<int>> grid = List.generate(9, (_) => List.filled(9, 0));
  List<List<bool>> fixed = List.generate(9, (_) => List.filled(9, false));
  String difficulty = 'easy';
  bool loading = false;

  @override
  void initState() {
    super.initState();
    fetchNew();
  }

  Future<void> fetchNew() async {
    setState(() { loading = true; });
    try {
      Puzzle p = await api.getPuzzle(difficulty);
      setState(() {
        grid = p.grid.map((r) => List<int>.from(r)).toList();
        fixed = List.generate(9, (i) => List.generate(9, (j) => grid[i][j] != 0));
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur: $e')));
    } finally {
      setState(() { loading = false; });
    }
  }

  Future<void> solve() async {
    setState(() { loading = true; });
    try {
      final p = await api.solve(grid);
      setState(() {
        grid = p.grid.map((r) => List<int>.from(r)).toList();
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Impossible de résoudre')));
    } finally {
      setState(() { loading = false; });
    }
  }

  Future<void> check() async {
    setState(() { loading = true; });
    try {
      bool ok = await api.check(grid);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? 'Solution correcte 🎉' : 'Solution incorrecte')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur de vérification')));
    } finally {
      setState(() { loading = false; });
    }
  }

  Widget buildCell(int i, int j) {
    final value = grid[i][j];
    final isFixed = fixed[i][j];
    return GestureDetector(
      onTap: () async {
        if (isFixed) return;
        final valStr = await showDialog<String>(
            context: context,
            builder: (_) => NumberDialog(initial: value)
        );
        if (valStr != null) {
          setState(() {
            int v = int.tryParse(valStr) ?? 0;
            grid[i][j] = v;
          });
        }
      },
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(width: i % 3 == 0 ? 2 : 0.5),
            left: BorderSide(width: j % 3 == 0 ? 2 : 0.5),
            right: BorderSide(width: j == 8 ? 2 : 0.5),
            bottom: BorderSide(width: i == 8 ? 2 : 0.5),
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          value == 0 ? '' : value.toString(),
          style: TextStyle(
            fontSize: 20,
            fontWeight: isFixed ? FontWeight.bold : FontWeight.normal,
            color: isFixed ? Colors.black : Colors.blue,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sudoku'),
        actions: [
          DropdownButton<String>(
            value: difficulty,
            underline: const SizedBox(),
            onChanged: (v) {
              if (v != null) setState(() => difficulty = v);
            },
            items: ['easy','medium','hard'].map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
          ),
          IconButton(icon: const Icon(Icons.refresh), onPressed: fetchNew),
        ],
      ),
      body: loading ? const Center(child: CircularProgressIndicator()) : Column(
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: GridView.builder(
                itemCount: 81,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 9),
                itemBuilder: (ctx, idx) {
                  final i = idx ~/ 9;
                  final j = idx % 9;
                  return buildCell(i, j);
                },
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(onPressed: fetchNew, child: const Text('Nouvelle')),
              ElevatedButton(onPressed: check, child: const Text('Valider')),
              ElevatedButton(onPressed: solve, child: const Text('Résoudre')),
            ],
          ),
          const SizedBox(height: 12)
        ],
      ),
    );
  }
}

class NumberDialog extends StatefulWidget {
  final int initial;
  const NumberDialog({super.key, required this.initial});

  @override
  State<NumberDialog> createState() => _NumberDialogState();
}

class _NumberDialogState extends State<NumberDialog> {
  String? selected;
  @override
  void initState() {
    super.initState();
    selected = widget.initial == 0 ? null : widget.initial.toString();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Choisir un nombre (0 pour effacer)'),
      content: SizedBox(
        width: double.minPositive,
        child: Wrap(
          spacing: 8,
          children: List.generate(10, (i) {
            return ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(i.toString());
              },
              child: Text(i.toString()),
            );
          }),
        ),
      ),
    );
  }
}
