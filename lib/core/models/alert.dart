enum AlertDirection { above, below }

class RateAlert {
  const RateAlert({
    required this.id,
    required this.from,
    required this.to,
    required this.target,
    required this.dir,
    required this.ts,
    required this.done,
  });

  final String id;
  final String from;
  final String to;
  final double target;
  final AlertDirection dir;
  final int ts;
  final bool done;

  RateAlert copyWith({String? from, String? to, double? target, AlertDirection? dir, int? ts, bool? done}) => RateAlert(
        id: id,
        from: from ?? this.from,
        to: to ?? this.to,
        target: target ?? this.target,
        dir: dir ?? this.dir,
        ts: ts ?? this.ts,
        done: done ?? this.done,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'from': from,
        'to': to,
        'target': target,
        'dir': dir.name,
        'ts': ts,
        'done': done,
      };

  static RateAlert? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final m = Map<String, dynamic>.from(raw);
    final id = m['id'];
    final from = m['from'];
    final to = m['to'];
    final target = m['target'];
    final dir = m['dir'];
    final ts = m['ts'];
    final done = m['done'];
    if (id is! String || from is! String || to is! String) return null;
    if (target is! num || !target.toDouble().isFinite) return null;
    if (dir != 'above' && dir != 'below') return null;
    return RateAlert(
      id: id,
      from: from,
      to: to,
      target: target.toDouble(),
      dir: dir == 'above' ? AlertDirection.above : AlertDirection.below,
      ts: ts is num ? ts.toInt() : DateTime.now().millisecondsSinceEpoch,
      done: done == true,
    );
  }
}
