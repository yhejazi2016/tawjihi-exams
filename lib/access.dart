import 'dart:math';

/// The Access lab without its screens: tables, the query design grid as Access
/// reads it, and which data type fits a field.

/// A message for the student about something typed in the grid.
class AccessError implements Exception {
  final String message;
  const AccessError(this.message);
}

/// A value as a table shows it.
String cellText(Object? v) => switch (v) {
  null => '',
  num n when n == n.roundToDouble() => n.toStringAsFixed(0),
  num n => n.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), ''),
  _ => '$v',
};

/// Rows hold numbers, text or null. The first field is the primary key.
class AccessTable {
  final String name;
  final List<String> fields;
  final List<List<Object?>> rows;
  const AccessTable(this.name, this.fields, this.rows);

  bool isText(int field) => !rows.any((r) => r[field] is num);

  int field(String name) {
    final i = fields.indexOf(name);
    if (i < 0) throw FormatException('no field $name');
    return i;
  }
}

/// `>= 20`
class Comparison {
  final String op;
  final Object value;
  const Comparison(this.op, this.value);

  bool test(Object? v) {
    if (v == null) return false; // An empty value meets no comparison.
    final c = compareValues(v, value);
    return switch (op) {
      '=' => c == 0,
      '<>' => c != 0,
      '>' => c > 0,
      '>=' => c >= 0,
      '<' => c < 0,
      _ => c <= 0,
    };
  }

  String sql(String field) => '$field $op ${literal(value)}';
}

String literal(Object v) => v is num ? cellText(v) : '"$v"';

/// Empty first, numbers by size, text regardless of case and hamza.
int compareValues(Object? a, Object? b) {
  if (a == null || b == null) return (a == null ? 0 : 1) - (b == null ? 0 : 1);
  if (a is num && b is num) return a.compareTo(b);
  String plain(Object v) => cellText(v).toLowerCase().replaceAll(RegExp('[أإآ]'), 'ا');
  return plain(a).compareTo(plain(b));
}

/// Arabic digits and curly quotes, as phone keyboards type them.
String _clean(String s) => s
    .replaceAllMapped(RegExp('[٠-٩]'), (m) => '${m[0]!.codeUnitAt(0) - 0x660}')
    .replaceAll('٫', '.')
    .replaceAll(RegExp('[“”„«»]'), '"')
    .replaceAll(RegExp('[‘’]'), "'")
    .replaceAll(RegExp('[\u200e\u200f\u202a-\u202e]'), '')
    .trim();

final _criterionToken = RegExp(r'''"[^"]*"|'[^']*'|<>|<=|>=|=>|=<|!=|[<>=≤≥]|[^\s"'<>=!≤≥]+|.''');
const _operators = {'=', '<>', '>', '>=', '<', '<='};

/// One cell of the criteria rows: `>=20`, `"رفح"`, `>=10 And <20`. Any of the
/// lists is enough, and all of a list must hold. Null when the cell is empty.
List<List<Comparison>>? parseCriterion(String input, AccessTable table, int field) {
  final text = _clean(input);
  if (text.isEmpty) return null;
  final name = table.fields[field], isText = table.isText(field);
  if (text.contains('[')) {
    throw const AccessError('المعيار الذي يسأل المستخدم عن القيمة، مثل [أدخل الرقم]، غير متاح في المختبر. اكتب القيمة نفسها.');
  }
  final any = [<Comparison>[]];
  var part = <String>[];

  void close() {
    var op = '=';
    if (part.isNotEmpty) {
      final first = part.first.toLowerCase();
      if (table.fields.any((f) => f.toLowerCase() == first) && part.length > 1 && RegExp('^[<>=!≤≥]').hasMatch(part[1])) {
        throw const AccessError('لا تكتب اسم الحقل في خانة المعايير، لأن العمود يحدده. اكتب العلامة والقيمة فقط.');
      }
      if (const {'like', 'between', 'not', 'in', 'is'}.contains(first) && part.length > 1) {
        throw const AccessError('استعمل في المختبر علامات المقارنة مع And و Or فقط.');
      }
      final fixed = switch (part.first) { '=>' || '≥' => '>=', '=<' || '≤' => '<=', '!=' => '<>', _ => null };
      if (fixed != null) throw AccessError('اكتب العلامة هكذا: $fixed');
      if (_operators.contains(part.first)) op = part.removeAt(0);
    }
    if (part.isEmpty) throw const AccessError('المعيار ناقص. اكتب القيمة بعد العلامة.');
    if (part.any((t) => _operators.contains(t))) {
      throw const AccessError('اكتب And أو Or بين الشرطين.');
    }
    final raw = part.join(' ');
    final quoted = part.length == 1 && raw.length > 1 && (raw[0] == '"' || raw[0] == "'");
    if (!quoted && RegExp('["\']').hasMatch(raw)) throw const AccessError('علامة التنصيص غير مغلقة.');
    final value = quoted ? raw.substring(1, raw.length - 1) : raw;
    if (isText) {
      any.last.add(Comparison(op, value));
    } else {
      final n = num.tryParse(value);
      if (n == null) throw AccessError('الحقل $name رقمي، فقارنه برقم.');
      if (quoted) throw AccessError('الحقل $name رقمي، فاكتب الرقم دون علامتي تنصيص.');
      any.last.add(Comparison(op, n));
    }
    part = [];
  }

  for (final m in _criterionToken.allMatches(text)) {
    final t = m[0]!;
    if (t.trim().isEmpty) continue;
    final word = t.toLowerCase();
    if (word == 'and' || word == 'or') {
      close();
      if (word == 'or') any.add([]);
    } else {
      part.add(t);
    }
  }
  close();
  return any;
}

/// What «تحديث إلى» holds: a value, or arithmetic on the record's own fields.
class UpdateExpression {
  final Object? Function(List<Object?> row) of;
  final String sql;

  /// Whether the new value depends on the old ones.
  final bool computed;
  const UpdateExpression(this.of, this.sql, this.computed);
}

UpdateExpression? parseUpdate(String input, AccessTable table, int field) {
  var text = _clean(input);
  if (text.startsWith('=')) text = text.substring(1).trim();
  if (text.isEmpty) return null;
  if (table.isText(field)) {
    final quoted = RegExp('^(["\'])(.*)\\1\$').firstMatch(text);
    final value = quoted?[2] ?? text;
    if (value.contains('"')) throw const AccessError('علامة التنصيص غير مغلقة.');
    return UpdateExpression((_) => value, '"$value"', false);
  }
  return _Arithmetic(text, table, field).parse();
}

typedef _Value = num? Function(List<Object?> row);

class _Arithmetic {
  final AccessTable table;
  final int field;
  final List<String> tokens;
  int _at = 0;
  bool _computed = false;
  final _sql = StringBuffer();

  _Arithmetic(String text, this.table, this.field)
    : tokens = [for (final m in _token.allMatches(text)) if (m[0]!.trim().isNotEmpty) m[0]!] {
    if (text.contains('%')) {
      throw const AccessError('لا تكتب علامة % هنا. الزيادة بنسبة 10% تعني الضرب في 1.1، والخصم 10% يعني الضرب في 0.9');
    }
  }

  static final _token = RegExp(r'\[[^\]]*\]|\d+(\.\d+)?|\.\d+|[-+*/()×÷]|[^\s\[\]\-+*/()×÷]+|.');

  String? get _next => _at < tokens.length ? tokens[_at] : null;
  String _take() {
    final t = tokens[_at++];
    _sql.write(t);
    return t;
  }

  UpdateExpression parse() {
    final v = _sum();
    if (_next != null) throw AccessError('لم نفهم «$_next» في خانة تحديث إلى.');
    return UpdateExpression((row) {
      final n = v(row);
      if (n == null) return null;
      if (!n.isFinite) throw const AccessError('لا تجوز القسمة على صفر.');
      return double.parse(n.toStringAsFixed(8));
    }, _sql.toString(), _computed);
  }

  _Value _sum() {
    var a = _product();
    while (_next == '+' || _next == '-') {
      final plus = _take() == '+', l = a, r = _product();
      a = (row) {
        final x = l(row), y = r(row);
        return x == null || y == null ? null : plus ? x + y : x - y;
      };
    }
    return a;
  }

  _Value _product() {
    var a = _factor();
    while (const {'*', '/', '×', '÷'}.contains(_next)) {
      if (_next == '×') throw const AccessError('علامة الضرب في Access هي *');
      if (_next == '÷') throw const AccessError('علامة القسمة في Access هي /');
      final times = _take() == '*', l = a, r = _factor();
      a = (row) {
        final x = l(row), y = r(row);
        return x == null || y == null ? null : times ? x * y : x / y;
      };
    }
    return a;
  }

  _Value _factor() {
    final t = _next;
    if (t == null) throw const AccessError('العبارة في خانة تحديث إلى ناقصة.');
    if (t == '-') {
      _take();
      final v = _factor();
      return (row) => switch (v(row)) { null => null, final n => -n };
    }
    if (t == '(') {
      _take();
      final v = _sum();
      if (_next != ')') throw const AccessError('أغلق القوس في خانة تحديث إلى.');
      _take();
      return v;
    }
    final n = num.tryParse(t);
    if (n != null) {
      _take();
      return (_) => n;
    }
    final name = t.startsWith('[') ? t.substring(1, t.length - (t.endsWith(']') ? 1 : 0)).trim() : t;
    final i = table.fields.indexWhere((f) => f.toLowerCase() == name.toLowerCase());
    if (i < 0) {
      throw AccessError(
        t.startsWith('[') ? 'لا يوجد حقل باسم $name في الجدول.' : 'الحقل ${table.fields[field]} رقمي. اكتب رقماً، أو عبارة مثل [${table.fields[field]}]*1.1',
      );
    }
    if (table.isText(i)) throw AccessError('الحقل $name نصي، فلا يدخل في الحساب.');
    _at++;
    _sql.write('[${table.fields[i]}]');
    _computed = true;
    return (row) => row[i] as num?;
  }
}

enum SortOrder { ascending, descending }

/// The design grid, one column for each field of one table.
class GridQuery {
  final AccessTable table;
  final bool update;
  final List<bool> show;
  final List<SortOrder?> sort;

  /// The rows «المعايير», «أو» and «تحديث إلى», as typed.
  final List<String> criteria, or, to;

  GridQuery(this.table, {this.update = false, List<String>? show, Map<String, SortOrder> sort = const {},
      Map<String, String> criteria = const {}, Map<String, String> or = const {}, Map<String, String> to = const {}})
    : show = [for (final f in table.fields) show?.contains(f) ?? true],
      sort = [for (final f in table.fields) sort[f]],
      criteria = [for (final f in table.fields) criteria[f] ?? ''],
      or = [for (final f in table.fields) or[f] ?? ''],
      to = [for (final f in table.fields) to[f] ?? ''] {
    for (final f in [...?show, ...sort.keys, ...criteria.keys, ...or.keys, ...to.keys]) {
      table.field(f);
    }
  }

  GridQuery copy() => GridQuery(table, update: update)..fill(this);

  void fill(GridQuery q) {
    show.setAll(0, q.show);
    sort.setAll(0, q.sort);
    criteria.setAll(0, q.criteria);
    or.setAll(0, q.or);
    to.setAll(0, q.to);
  }

  /// The `lab` field of a question (see README).
  factory GridQuery.fromJson(Map<String, dynamic> j) {
    final t = j['table'] as Map<String, dynamic>;
    final fields = List<String>.from(t['fields']);
    final rows = [for (final r in t['rows'] as List) List<Object?>.from(r)];
    if (rows.isEmpty || rows.any((r) => r.length != fields.length)) throw const FormatException('bad table');
    final q = GridQuery(
      AccessTable(t['name'], fields, rows),
      update: j['kind'] == 'access-update',
      show: j['show'] == null ? null : List<String>.from(j['show']),
      sort: {
        for (final e in (j['sort'] as Map? ?? const {}).entries)
          e.key as String: e.value == 'desc' ? SortOrder.descending : SortOrder.ascending,
      },
      criteria: Map<String, String>.from(j['criteria'] ?? const {}),
      or: Map<String, String>.from(j['or'] ?? const {}),
      to: Map<String, String>.from(j['to'] ?? const {}),
    );
    q.run(); // Throws when it cannot run.
    return q;
  }

  /// The two criteria rows, each as (field, what its cell asks for).
  List<List<(int, List<List<Comparison>>)>> get conditions => [
    for (final row in [criteria, or])
      [
        for (var f = 0; f < table.fields.length; f++)
          if (parseCriterion(row[f], table, f) case final c?) (f, c),
      ],
  ];

  QueryResult run() {
    if (!update && !show.contains(true)) {
      throw const AccessError('ضع علامة الإظهار على حقل واحد على الأقل.');
    }
    final rows = conditions.where((r) => r.isNotEmpty).toList();
    final updates = [
      if (update)
        for (var f = 0; f < table.fields.length; f++)
          if (parseUpdate(to[f], table, f) case final u?) (f, u),
    ];
    if (update && updates.isEmpty) throw const AccessError('اكتب القيمة الجديدة في خانة «تحديث إلى» تحت الحقل الذي تريد تغييره.');
    for (final (_, u) in updates) {
      table.rows.forEach(u.of); // Finds a division by zero before the run.
    }
    return QueryResult._(this, rows, updates);
  }

  String? get error {
    try {
      run();
      return null;
    } on AccessError catch (e) {
      return e.message;
    }
  }

  /// Text compared with a value that no record has, usually a typing slip.
  String? get unknownValue {
    for (final row in conditions) {
      for (final (f, any) in row) {
        if (!table.isText(f)) continue;
        for (final c in any.expand((g) => g)) {
          if ((c.op == '=' || c.op == '<>') && !table.rows.any((r) => compareValues(r[f], c.value) == 0)) {
            return 'لا توجد القيمة «${c.value}» في الحقل ${table.fields[f]}. اكتبها كما تظهر في الجدول.';
          }
        }
      }
    }
    return null;
  }
}

class QueryResult {
  final GridQuery query;
  final List<List<(int, List<List<Comparison>>)>> conditions;
  final List<(int, UpdateExpression)> updates;

  /// Copied, because the grid goes on changing.
  final List<int> shown;
  final List<(int, SortOrder)> _sort;
  final String sql;

  QueryResult._(this.query, this.conditions, this.updates)
    : shown = [for (final (i, s) in query.show.indexed) if (s) i],
      _sort = [for (final (i, s) in query.sort.indexed) if (s != null) (i, s)],
      sql = _write(query, conditions, updates);

  AccessTable get table => query.table;

  bool matches(List<Object?> row) =>
      conditions.isEmpty ||
      conditions.any((r) => r.every((c) => c.$2.any((all) => all.every((x) => x.test(row[c.$1])))));

  /// The matching records, by index, in the order they are shown. Without a
  /// sort they come in the order of the primary key.
  List<int> get records {
    final found = [for (var i = 0; i < table.rows.length; i++) if (matches(table.rows[i])) i];
    return found..sort((a, b) {
      for (final (f, order) in _sort) {
        final c = compareValues(table.rows[a][f], table.rows[b][f]);
        if (c != 0) return order == SortOrder.ascending ? c : -c;
      }
      return a - b;
    });
  }

  /// The record after the update; every new value comes from the old ones.
  List<Object?> updated(List<Object?> row) {
    if (!matches(row)) return row;
    final next = [...row];
    for (final (f, u) in updates) {
      next[f] = u.of(row);
    }
    return next;
  }

  static String _name(String f) =>
      RegExp(r'^[A-Za-z_]\w*$').hasMatch(f) && f.toLowerCase() != 'count' ? f : '[$f]';

  static String _write(
    GridQuery q, List<List<(int, List<List<Comparison>>)>> conditions, List<(int, UpdateExpression)> updates,
  ) {
    final fields = q.table.fields, table = _name(q.table.name);
    final rows = [
      for (final row in conditions)
        [
          for (final (f, any) in row)
            () {
              final s = any.map((all) => all.map((c) => c.sql(_name(fields[f]))).join(' AND ')).join(' OR ');
              return any.length > 1 && row.length > 1 ? '($s)' : s;
            }(),
        ].join(' AND '),
    ];
    final where = rows.isEmpty
        ? ''
        : '\nWHERE ${rows.length == 1 ? rows.single : rows.map((r) => r.contains(' AND ') ? '($r)' : r).join(' OR ')}';
    if (q.update) {
      return 'UPDATE $table\nSET ${updates.map((u) => '${_name(fields[u.$1])} = ${u.$2.sql}').join(', ')}$where;';
    }
    final shown = [for (final (i, f) in fields.indexed) if (q.show[i]) _name(f)];
    final sorts = [
      for (final (i, f) in fields.indexed)
        if (q.sort[i] case final s?) '${_name(f)} ${s == SortOrder.ascending ? 'ASC' : 'DESC'}',
    ];
    return 'SELECT ${shown.length == fields.length ? '*' : shown.join(', ')}\nFROM $table$where'
        '${sorts.isEmpty ? '' : '\nORDER BY ${sorts.join(', ')}'};';
  }
}

/// A query the student writes from a sentence.
class QueryTask {
  final String text;
  final GridQuery solution;
  const QueryTask(this.text, this.solution);

  /// What is wrong with [query], or null when it does what was asked. It is
  /// also tried on records around the limits, so that `>` for `>=` is caught
  /// even when the table on the screen does not show it.
  String? check(GridQuery query) {
    final error = query.error;
    if (error != null) return error;
    final mine = query.run(), right = solution.run();
    final rows = query.table.rows;
    bool same(List<Object?> row) {
      if (mine.matches(row) != right.matches(row)) return false;
      if (!query.update) return true;
      final a = mine.updated(row), b = right.updated(row);
      return [for (var i = 0; i < a.length; i++) compareValues(a[i], b[i]) == 0].every((x) => x);
    }

    final picked = rows.where(mine.matches).length, wanted = rows.where(right.matches).length;
    if (rows.any((r) => mine.matches(r) != right.matches(r))) {
      return query.unknownValue ??
          'المعيار غير صحيح: ${query.update ? 'سيتغيّر' : 'ظهر'} ${recordsCount(picked)}، والمطلوب ${recordsCount(wanted)}.';
    }
    if (!rows.every(same)) return 'المعيار صحيح، لكن القيمة الجديدة في خانة «تحديث إلى» ليست المطلوبة.';
    if (!_probes(mine, right).every(same)) {
      return 'النتيجة صحيحة في هذا الجدول، لكنها قد تخطئ إذا أُضيفت سجلات أخرى. راجع العلامات والقيم.';
    }
    if (query.update) return null;
    if (mine.shown.join() != right.shown.join()) return 'السجلات صحيحة. راجع الحقول التي طُلب إظهارها.';
    if (right._sort.isNotEmpty && mine._sort.join() != right._sort.join()) return 'السجلات صحيحة. راجع الترتيب المطلوب.';
    return null;
  }

  static Iterable<List<Object?>> _probes(QueryResult a, QueryResult b) sync* {
    final table = a.table;
    final values = [
      for (var f = 0; f < table.fields.length; f++)
        () {
          final used = {
            for (final q in [a, b])
              for (final row in q.conditions)
                for (final c in row)
                  if (c.$1 == f)
                    for (final x in c.$2.expand((g) => g)) x.value,
          };
          if (used.isEmpty) return [table.rows.first[f]];
          return {
            for (final v in {...used, ...table.rows.map((r) => r[f])})
              if (v is num) ...[v - 1, v, v + 1] else v,
            if (table.isText(f)) 'غير ذلك',
          }.toList();
        }(),
    ];
    Iterable<List<Object?>> from(int f) sync* {
      if (f == values.length) {
        yield [];
        return;
      }
      for (final v in values[f]) {
        for (final rest in from(f + 1)) {
          yield [v, ...rest];
        }
      }
    }

    yield* from(0);
  }
}

String recordsCount(int n) => switch (n) {
  0 => 'لا سجل',
  1 => 'سجل واحد',
  2 => 'سجلان',
  < 11 => '$n سجلات',
  _ => '$n سجلاً',
};

// Our own example tables. The limits of the tasks appear in them on purpose.

const studentTable = AccessTable('Student_tbl', ['st_no', 'st_name', 'city', 'average'], [
  [1, 'ياسر', 'غزة', 90],
  [2, 'هبة', 'رفح', 72],
  [3, 'كريم', 'غزة', 50],
  [4, 'دانا', 'جباليا', 95],
  [5, 'سامر', 'رفح', 90],
  [6, 'ليان', 'غزة', 41],
  [7, 'نور', 'خانيونس', 50],
  [8, 'باسل', 'رفح', 38],
]);

const workerTable = AccessTable('Worker_tbl', ['w_no', 'w_name', 'job', 'salary'], [
  [1, 'جميل', 'نجار', 1800],
  [2, 'رنا', 'محاسب', 2500],
  [3, 'فادي', 'سائق', 1500],
  [4, 'منى', 'محاسب', 2000],
  [5, 'وائل', 'نجار', 2000],
  [6, 'سعاد', 'مصمم', 3000],
  [7, 'عمر', 'سائق', 1700],
  [8, 'رامي', 'نجار', 2500],
]);

const itemTable = AccessTable('Item_tbl', ['item_no', 'item_name', 'price', 'qty'], [
  [1, 'دفتر', 5, 40],
  [2, 'قلم', 2, 120],
  [3, 'حقيبة', 60, 8],
  [4, 'مسطرة', 3, 75],
  [5, 'حاسبة', 45, 10],
  [6, 'ممحاة', 1, 200],
  [7, 'ألوان', 10, 30],
  [8, 'مقلمة', 20, 20],
]);

/// Where each exercise starts, a query for each table it offers.
List<GridQuery> startQueries({required bool update}) => update
    ? [
        GridQuery(itemTable, update: true, criteria: {'price': '<=10'}, to: {'price': '[price]*1.1'}),
        GridQuery(workerTable, update: true, criteria: {'job': '"نجار"'}, to: {'salary': '[salary]+200'}),
      ]
    : [
        GridQuery(studentTable, criteria: {'average': '>50'}),
        GridQuery(workerTable, criteria: {'job': '"نجار"'}, or: {'salary': '>=2500'}),
      ];

final selectTasks = [
  QueryTask(
    'اعرض أسماء الطلاب (st_name) ومعدلاتهم (average) لمن معدله 90 فأكثر.',
    GridQuery(studentTable, show: ['st_name', 'average'], criteria: {'average': '>=90'}),
  ),
  QueryTask(
    'اعرض أسماء الطلاب (st_name) فقط، لمن يسكن غزة أو رفح.',
    GridQuery(studentTable, show: ['st_name'], criteria: {'city': '"غزة"'}, or: {'city': '"رفح"'}),
  ),
  QueryTask(
    'اعرض جميع الحقول للطلاب من مدينة غزة الذين تقل معدلاتهم عن 50.',
    GridQuery(studentTable, criteria: {'city': '"غزة"', 'average': '<50'}),
  ),
  QueryTask(
    'اعرض أسماء العمال (w_name) ورواتبهم (salary)، مرتبة تنازلياً حسب الراتب.',
    GridQuery(workerTable, show: ['w_name', 'salary'], sort: {'salary': SortOrder.descending}),
  ),
  QueryTask(
    'اعرض أسماء العمال (w_name) ومهنهم (job) لكل من مهنته ليست «نجار».',
    GridQuery(workerTable, show: ['w_name', 'job'], criteria: {'job': '<>"نجار"'}),
  ),
  QueryTask(
    'اعرض جميع الحقول للعمال الذين تزيد رواتبهم عن 2000 أو مهنتهم «سائق».',
    GridQuery(workerTable, criteria: {'salary': '>2000'}, or: {'job': '"سائق"'}),
  ),
  QueryTask(
    'اعرض أسماء العمال (w_name) ورواتبهم (salary) لمن راتبه من 1700 إلى 2500، بما في ذلك 1700 و2500.',
    GridQuery(workerTable, show: ['w_name', 'salary'], criteria: {'salary': '>=1700 And <=2500'}),
  ),
];

final updateTasks = [
  QueryTask(
    'زد سعر (price) جميع الأصناف بنسبة 10%.',
    GridQuery(itemTable, update: true, to: {'price': '[price]*1.1'}),
  ),
  QueryTask(
    'خفّض بنسبة 20% سعر (price) الأصناف التي سعرها 45 فأكثر.',
    GridQuery(itemTable, update: true, criteria: {'price': '>=45'}, to: {'price': '[price]*0.8'}),
  ),
  QueryTask(
    'زد راتب (salary) كل سائق 150.',
    GridQuery(workerTable, update: true, criteria: {'job': '"سائق"'}, to: {'salary': '[salary]+150'}),
  ),
  QueryTask(
    'اجعل الكمية (qty) 50 للأصناف التي تقل كميتها عن 20.',
    GridQuery(itemTable, update: true, criteria: {'qty': '<20'}, to: {'qty': '50'}),
  ),
  QueryTask(
    'غيّر مهنة (job) العامل الذي رقمه (w_no) 3 إلى «نجار».',
    GridQuery(workerTable, update: true, criteria: {'w_no': '3'}, to: {'job': '"نجار"'}),
  ),
  QueryTask(
    'زد بنسبة 10% راتب (salary) كل نجار راتبه 2000 أو أقل.',
    GridQuery(workerTable, update: true, criteria: {'job': '"نجار"', 'salary': '<=2000'}, to: {'salary': '[salary]*1.1'}),
  ),
];

// Designing a table.

/// The data types of the textbook. Sizes in bytes; text takes what it holds.
enum DataType {
  text('Text', 'نص'),
  memo('Memo', 'مذكرة'),
  date('Date/Time', 'تاريخ/وقت'),
  autoNumber('AutoNumber', 'ترقيم تلقائي', 4),
  byte('Byte', 'رقم: بايت', 1, 255),
  integer('Integer', 'رقم: عدد صحيح', 2, 32767),
  long('Long Integer', 'رقم: عدد صحيح مطوّل', 4, 2147483647),
  single('Single', 'رقم: كسري مفرد', 4),
  double('Double', 'رقم: كسري مزدوج', 8);

  final String english, arabic;
  final int? bytes, top;
  const DataType(this.english, this.arabic, [this.bytes, this.top]);

  bool get isNumber => bytes != null && this != autoNumber;
  bool get isWhole => top != null;
}

/// A field of a table to design. [type] is the smallest that fits, except that
/// fractions take Double, as our exam answers do for the average (المعدل).
class DesignField {
  final String name, about;
  final DataType type;

  /// The largest number, or the longest text, that it holds.
  final int size;

  /// Why it cannot be the primary key; null for the key itself.
  final String? notKey;

  /// Digits that start with a zero, such as a phone number.
  final bool leadingZero;
  const DesignField(this.name, this.about, this.type, {this.size = 0, this.notKey, this.leadingZero = false});

  /// What is wrong with the student's choice, or null when it is the best.
  String? wrong(DataType chosen) {
    if (chosen == type) return null;
    if (chosen == DataType.autoNumber) return 'الترقيم التلقائي يولّد الرقم بنفسه، وهنا ندخل القيمة نحن.';
    switch (type) {
      case DataType.text:
        if (chosen == DataType.memo) return 'يصلح، لكنه مخصص للنصوص الطويلة. القيم هنا لا تتجاوز 255 رمزاً، فيكفي Text.';
        if (chosen.isNumber && leadingZero) return 'الحقل الرقمي يحذف الصفر من أول الرقم، ولا نجري عليه عمليات حسابية.';
        return 'القيم هنا نصية، فلا يقبلها هذا النوع.';
      case DataType.memo:
        if (chosen == DataType.text) return 'لا يتسع Text لأكثر من 255 رمزاً، والقيم هنا أطول.';
        return 'القيم هنا نصية، فلا يقبلها هذا النوع.';
      case DataType.date:
        return chosen == DataType.text || chosen == DataType.memo
            ? 'إذا خُزّن التاريخ نصاً فلن يُرتَّب ولن يُقارن ترتيباً زمنياً صحيحاً.'
            : 'هذا النوع للأرقام، والقيمة هنا تاريخ.';
      case DataType.autoNumber:
        return chosen.isWhole
            ? 'هذا النوع رقمي، لكنه لا يزداد وحده. المطلوب رقم يولّده Access مع كل سجل جديد.'
            : 'المطلوب رقم فريد يولّده Access مع كل سجل جديد.';
      default:
        if (chosen == DataType.text || chosen == DataType.memo) return 'القيم هنا أرقام، والأنسب لها نوع رقمي.';
        if (chosen == DataType.date) return 'هذا النوع للتواريخ والأوقات، والقيمة هنا رقم.';
        if (!type.isWhole) {
          if (chosen.isWhole) return 'الأعداد الصحيحة تحذف الكسر، والقيم هنا فيها كسور.';
          return 'يقبل Single الكسور ومساحته أقل (4 بايت)، لكن دقته نحو 7 خانات فقط. نعتمد Double للحقول الكسرية، مثل المعدل.';
        }
        if (!chosen.isWhole) return 'هذا النوع للأعداد الكسرية، والقيم هنا أعداد صحيحة.';
        return chosen.top! < size
            ? 'أكبر قيمة يخزنها ${chosen.english} هي ${chosen.top}، والقيم هنا قد تصل إلى $size'
            : 'يصلح، لكنه يأخذ ${chosen.bytes} بايت، ويكفي ${type.english} ومساحته ${type.bytes} بايت.';
    }
  }
}

class TableDesign {
  final String id, title, table;
  final List<DesignField> fields;

  /// Why one part of a composite key is not enough.
  final String? halfKey;
  const TableDesign(this.id, this.title, this.table, this.fields, {this.halfKey});

  Set<int> get key => {for (final (i, f) in fields.indexed) if (f.notKey == null) i};

  /// What is wrong with [field] being marked, given all [marked] fields.
  String? wrongKey(int field, Set<int> marked) =>
      fields[field].notKey ?? (key.difference(marked).isEmpty ? null : halfKey);
}

const tableDesigns = [
  TableDesign('clinic', 'عيادة', 'Patient_tbl', [
    DesignField('patient_no', 'رقم المريض، يزداد تلقائياً مع كل مريض جديد', DataType.autoNumber),
    DesignField('patient_name', 'اسم المريض الرباعي', DataType.text, size: 80, notKey: 'قد يتشابه اسم مريضين.'),
    DesignField('birth_date', 'تاريخ الميلاد', DataType.date, notKey: 'قد يولد مريضان في اليوم نفسه.'),
    DesignField('phone', 'رقم الجوال، مثل 0590000000', DataType.text,
        size: 10, leadingZero: true, notKey: 'قد يستعمل أفراد الأسرة رقماً واحداً، وقد يبقى فارغاً.'),
    DesignField('weight', 'الوزن بالكيلوغرام، مثل 63.5', DataType.double, notKey: 'قد يتساوى وزن مريضين.'),
    DesignField('history', 'التاريخ المرضي، وقد يبلغ 3000 رمز', DataType.memo,
        size: 3000, notKey: 'نص طويل قد يتكرر أو يبقى فارغاً.'),
  ]),
  TableDesign('library', 'مكتبة', 'Book_tbl', [
    DesignField('book_code', 'رمز فريد مطبوع على الكتاب، مثل B-1042', DataType.text, size: 10),
    DesignField('title', 'عنوان الكتاب', DataType.text, size: 150, notKey: 'قد يحمل كتابان العنوان نفسه.'),
    DesignField('pages', 'عدد الصفحات، حتى 1500', DataType.integer, size: 1500, notKey: 'قد يتساوى عدد صفحات كتابين.'),
    DesignField('copies', 'عدد النسخ، حتى 40', DataType.byte, size: 40, notKey: 'قد يتساوى عدد نسخ كتابين.'),
    DesignField('added_on', 'تاريخ إضافته إلى المكتبة', DataType.date, notKey: 'قد يُضاف كتابان في اليوم نفسه.'),
  ]),
  TableDesign('courses', 'مركز دورات', 'Enroll_tbl', [
    DesignField('st_id', 'رقم هوية الطالب، من 9 خانات', DataType.long, size: 999999999),
    DesignField('course_no', 'رقم الدورة، من 1 إلى 60', DataType.byte, size: 60),
    DesignField('enroll_date', 'تاريخ التسجيل', DataType.date, notKey: 'يسجل طلاب كثيرون في اليوم نفسه.'),
    DesignField('mark', 'العلامة من 100، مثل 87.5', DataType.double, notKey: 'قد يحصل طالبان على العلامة نفسها.'),
  ], halfKey: 'هذا الحقل وحده يتكرر، لأن الطالب يسجل في أكثر من دورة، وفي الدورة أكثر من طالب. أضف إليه حقلاً آخر ليصبح المفتاح مركباً.'),
  TableDesign('weather', 'محطات الطقس', 'Station_tbl', [
    DesignField('station_no', 'رقم فريد لكل محطة، حتى 20000', DataType.integer, size: 20000),
    DesignField('city', 'اسم المدينة', DataType.text, size: 40, notKey: 'قد تكون في المدينة أكثر من محطة.'),
    DesignField('latitude', 'خط العرض بدقة، مثل 31.501694732', DataType.double, notKey: 'قد تقع محطتان على خط العرض نفسه.'),
    DesignField('temperature', 'درجة الحرارة، مثل 24.5', DataType.double, notKey: 'قد تتساوى الحرارة في محطتين.'),
    DesignField('readings', 'عدد القراءات، حتى 5000000', DataType.long, size: 5000000, notKey: 'قد يتساوى عدد القراءات في محطتين.'),
  ]),
];

/// Tasks in a new order each time.
List<QueryTask> shuffledTasks({required bool update, Random? random}) =>
    [...(update ? updateTasks : selectTasks)]..shuffle(random);
