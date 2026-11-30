class ExpenseFolder {
  const ExpenseFolder({
    required this.id,
    required this.name,
    required this.currency,
    required this.budget,
    required this.entryIds,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String currency;
  final double budget;
  final List<String> entryIds;
  final int createdAt;

  ExpenseFolder copyWith({
    String? name,
    String? currency,
    double? budget,
    List<String>? entryIds,
  }) {
    return ExpenseFolder(
      id: id,
      name: name ?? this.name,
      currency: currency ?? this.currency,
      budget: budget ?? this.budget,
      entryIds: entryIds ?? this.entryIds,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'currency': currency,
        'budget': budget,
        'entryIds': entryIds,
        'createdAt': createdAt,
      };

  static ExpenseFolder? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final m = Map<String, dynamic>.from(raw);
    final id = m['id'];
    final name = m['name'];
    final currency = m['currency'];
    final budget = m['budget'];
    final entryIds = m['entryIds'];
    final createdAt = m['createdAt'];
    if (id is! String || name is! String || currency is! String) return null;
    if (budget is! num || !budget.toDouble().isFinite) return null;
    if (entryIds is! List) return null;
    if (createdAt is! num) return null;
    return ExpenseFolder(
      id: id,
      name: name,
      currency: currency,
      budget: budget.toDouble(),
      entryIds: entryIds.whereType<String>().toList(),
      createdAt: createdAt.toInt(),
    );
  }
}
