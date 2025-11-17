class Puzzle {
  List<List<int>> grid;
  Puzzle(this.grid);

  factory Puzzle.fromJson(Map<String, dynamic> json) {
    List<dynamic> rows = json['grid'] as List<dynamic>;
    List<List<int>> g = rows.map((r) => (r as List).map((e) => e as int).toList()).toList();
    return Puzzle(g);
  }
}
