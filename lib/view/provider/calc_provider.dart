import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_application_2/view/calc_db.dart';
import 'package:flutter_application_2/view/calc_history_item.dart';

enum MathematicsFunctions {
  add,
  subtract,
  multiply,
  divide,
  mod,
  percent,
  power,
  logBase,
}

enum PendingUnary {
  sin,
  cos,
  tan,
  cot,

  arcsin,
  arccos,
  arctan,
  arccot,

  ln,
  log10,
  exp,
  sqrt,
  cbrt,
  sq,
  cube,
}

enum PendingTwoArg { logBase, nthRoot }

class CalculatorProvider extends ChangeNotifier {
  String _current = "0";
  double? _stored;
  MathematicsFunctions? _operation;

  bool _isTypingSecond = false;
  bool _justCalculated = false;

  double? _lastSecond;
  MathematicsFunctions? _lastOperation;

  String? _secondOperandExprForHistory;

  PendingTwoArg? _pendingTwoArg;
  int _twoArgStage = 0;
  double? _logBase;
  double? _rootDegree;

  PendingUnary? _pendingUnary;

  String? _unaryPreview;
  bool get _isErrorState => _current == "NaN" || _current == "∞";

  // =========================
  // ✅ INV TRIG
  // =========================
  bool _invTrig = false;
  bool get isInvTrig => _invTrig;
  void toggleInvTrig() {
    _invTrig = !_invTrig;
    notifyListeners();
  }

  // =========================
  // ✅ DEG/RAD
  // =========================
  bool _isDeg = true;
  bool get isDeg => _isDeg;
  void toggleDegRad() {
    _isDeg = !_isDeg;
    notifyListeners();
  }

  // ✅ чи зараз вводимо вираз всередині аргументу функції
  bool get isEnteringExpression =>
      _pendingUnary != null || _pendingTwoArg != null;

  // ===== HISTORY =====
  final List<HistoryItem> _history = [];
  List<HistoryItem> get history => List.unmodifiable(_history);

  // ===== DISPLAY =====
  String get display {
    String unaryPart() {
      if (_pendingUnary == null) return _current;

      switch (_pendingUnary!) {
        case PendingUnary.exp:
          return "e${_toSuperscript(_current)}";
        case PendingUnary.sqrt:
          return "√($_current)";
        case PendingUnary.cbrt:
          return "∛($_current)";
        case PendingUnary.sq:
          return "($_current)²";
        case PendingUnary.cube:
          return "($_current)³";
        default:
          final label = _pendingLabel(_pendingUnary!);
          return "$label($_current)";
      }
    }

    String logPart() {
      if (_pendingTwoArg != PendingTwoArg.logBase) return _current;
      if (_twoArgStage == 0) return "log${_toSubscript(_current)}(y)";
      final baseStr = _format(_logBase ?? 0);
      return "log${_toSubscript(baseStr)}($_current)";
    }

    String rootPart() {
      if (_pendingTwoArg != PendingTwoArg.nthRoot) return _current;
      if (_twoArgStage == 0) {
        return "${_toSuperscript(_current)}√(x)";
      } else {
        final nStr = _format(_rootDegree ?? 0);
        return "${_toSuperscript(nStr)}√($_current)";
      }
    }

    if (_pendingTwoArg == PendingTwoArg.logBase &&
        _stored != null &&
        _operation != null) {
      final a = _format(_stored!);
      return "$a ${_symbol(_operation!)} ${logPart()}";
    }

    if (_pendingTwoArg == PendingTwoArg.nthRoot &&
        _stored != null &&
        _operation != null) {
      final a = _format(_stored!);
      return "$a ${_symbol(_operation!)} ${rootPart()}";
    }

    if (_pendingUnary != null && _stored != null && _operation != null) {
      final a = _format(_stored!);
      if (_operation == MathematicsFunctions.power) {
        return "$a${_toSuperscript(_current)}";
      }
      return "$a ${_symbol(_operation!)} ${unaryPart()}";
    }

    if (_pendingTwoArg == PendingTwoArg.logBase) return logPart();
    if (_pendingTwoArg == PendingTwoArg.nthRoot) return rootPart();

    if (_pendingUnary != null) return unaryPart();

    if (_unaryPreview != null) return _unaryPreview!;

    if (_stored != null && _operation != null) {
      final a = _format(_stored!);
      if (_operation == MathematicsFunctions.power) {
        return "$a${_toSuperscript(_current)}";
      }
      return "$a ${_symbol(_operation!)} $_current";
    }

    return _current;
  }

  // ===== HISTORY METHODS =====
  Future<void> loadHistory({int limit = 50}) async {
    final rows = await CalcDb.instance.getHistory(limit: limit);
    _history
      ..clear()
      ..addAll(rows.map(HistoryItem.fromMap));
    notifyListeners();
  }

  Future<void> clearHistory() async {
    await CalcDb.instance.clearHistory();
    _history.clear();
    notifyListeners();
  }

  Future<void> deleteLastHistoryItem() async {
    if (_history.isEmpty) return;
    final last = _history.first;
    await CalcDb.instance.deleteById(last.id);
    _history.removeAt(0);
    notifyListeners();
  }

  Future<void> _saveToHistory({
    required String expression,
    required String result,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final id = await CalcDb.instance.insertHistory(
      expression: expression,
      result: result,
      createdAt: now,
    );

    _history.insert(
      0,
      HistoryItem(
        id: id,
        expression: expression,
        result: result,
        createdAt: now,
      ),
    );

    if (_history.length > 50) _history.removeRange(50, _history.length);
  }

  void applyHistoryItem(HistoryItem item) {
    _unaryPreview = null;
    _pendingUnary = null;

    _pendingTwoArg = null;
    _twoArgStage = 0;
    _logBase = null;
    _rootDegree = null;

    _secondOperandExprForHistory = null;

    _current = item.result;
    _stored = double.tryParse(item.result);

    _operation = null;
    _isTypingSecond = false;
    _justCalculated = true;

    notifyListeners();
  }

  // =========================
  // ✅ EXPRESSION INPUT HELPERS
  // =========================
  void insertExprOperator(String op) {
    if (!isEnteringExpression) return;

    if (_current == "0") {
      if (op == '-') {
        _current = "-";
        notifyListeners();
      }
      return;
    }

    final last = _current[_current.length - 1];
    const ops = ['+', '-', '*', '/'];
    if (ops.contains(last)) {
      _current = _current.substring(0, _current.length - 1) + op;
    } else {
      _current += op;
    }
    _justCalculated = false;
    notifyListeners();
  }

  void insertLParen() {
    if (!isEnteringExpression) {
      notifyListeners();
      return;
    }
    if (_current == "0") _current = "(";
    else {
      final last = _current[_current.length - 1];
      if ("+-*/(".contains(last)) _current += "(";
      else _current += "*(";
    }
    notifyListeners();
  }

  void insertRParen() {
    if (!isEnteringExpression) {
      notifyListeners();
      return;
    }
    if (_current == "0") return;
    _current += ")";
    notifyListeners();
  }

  // =========================
  // ✅ INPUT
  // =========================
  void inputDigit(String digit) {
    if (_isErrorState) _reset();
    _unaryPreview = null;

    if (_justCalculated &&
        _operation == null &&
        _pendingUnary == null &&
        _pendingTwoArg == null) {
      _reset();
    }

    if (_operation != null && !_isTypingSecond) {
      _isTypingSecond = true;
      _current = "0";
    }

    // expression mode: просто додаємо символ
    if (isEnteringExpression) {
      if (_current == "0") _current = digit;
      else _current += digit;
      _justCalculated = false;
      notifyListeners();
      return;
    }

    _current = (_current == "0") ? digit : _current + digit;
    _justCalculated = false;
    notifyListeners();
  }

  void addDot() {
    if (_isErrorState) _reset();
    _unaryPreview = null;

    if (_justCalculated &&
        _operation == null &&
        _pendingUnary == null &&
        _pendingTwoArg == null) {
      _reset();
    }

    if (isEnteringExpression) {
      if (_current.isEmpty) _current = "0.";
      else _current += ".";
      notifyListeners();
      return;
    }

    if (!_current.contains(".")) {
      _current += ".";
      notifyListeners();
    }
  }

  void toggleSign() {
    if (_isErrorState) _reset();
    _unaryPreview = null;

    if (_current == "0") return;
    _current = _current.startsWith("-") ? _current.substring(1) : "-$_current";
    notifyListeners();
  }

  // constants
  void insertPi() {
    if (isEnteringExpression) {
      _insertToken("pi");
    } else {
      _insertConstant(math.pi);
    }
  }

  void insertE() {
    if (isEnteringExpression) {
      _insertToken("e"); // (можеш додати e в парсер якщо треба)
    } else {
      _insertConstant(math.e);
    }
  }

  void _insertToken(String token) {
    if (_isErrorState) _reset();
    _unaryPreview = null;

    if (_current == "0") {
      _current = token;
    } else {
      final last = _current[_current.length - 1];
      if ("+-*/(".contains(last)) {
        _current += token;
      } else {
        _current += "*$token";
      }
    }
    _justCalculated = false;
    notifyListeners();
  }

  void _insertConstant(double v) {
    if (_isErrorState) _reset();
    _unaryPreview = null;

    if (_justCalculated &&
        _operation == null &&
        _pendingUnary == null &&
        _pendingTwoArg == null) {
      _reset();
    }

    _current = _format(v);
    _justCalculated = false;
    notifyListeners();
  }

  // clear / delete
  void clear() {
    _reset();
    notifyListeners();
  }

  void deleteLast() {
    if (_isErrorState) {
      _reset();
      notifyListeners();
      return;
    }
    _unaryPreview = null;

    if (_current.length <= 1 ||
        (_current.length == 2 && _current.startsWith("-"))) {
      _current = "0";
    } else {
      _current = _current.substring(0, _current.length - 1);
      if (_current.isEmpty) _current = "0";
    }
    notifyListeners();
  }

  // ===== OPERATIONS =====
  Future<void> setOperation(MathematicsFunctions op) async {
    if (_isErrorState) _reset();
    _unaryPreview = null;
    _justCalculated = false;

    if (_pendingTwoArg != null) {
      await commitPendingTwoArg();
    }

    if (_pendingUnary != null) {
      await commitPendingUnary();
    }

    if (op == MathematicsFunctions.percent) {
      final value = double.tryParse(_current) ?? 0;
      final base = _stored ?? 1;
      final result = _execute(base, value, MathematicsFunctions.percent);

      _current = _format(result);
      _stored = result.isFinite ? result : null;
      _operation = null;
      _isTypingSecond = false;
      _justCalculated = true;

      notifyListeners();
      return;
    }

    if (_operation != null && _isTypingSecond) {
      await calculate();
    }

    _stored ??= double.tryParse(_current) ?? 0;
    _operation = op;

    _isTypingSecond = false;
    _current = "0";
    _secondOperandExprForHistory = null;

    notifyListeners();
  }

  // ===== "=" =====
  Future<void> equals() async {
    if (_isErrorState) {
      notifyListeners();
      return;
    }

    if (_pendingTwoArg != null) {
      final hadBinary = _operation != null;
      await commitPendingTwoArg();
      if (hadBinary && _operation != null && _pendingTwoArg == null) {
        await calculate();
      }
      return;
    }

    if (_pendingUnary != null) {
      final hadBinary = _operation != null;
      await commitPendingUnary();
      if (hadBinary && _operation != null) {
        await calculate();
      }
      return;
    }

    _unaryPreview = null;

    if (_operation != null) {
      await calculate();
    } else {
      await repeatEquals();
    }
  }

  Future<void> calculate() async {
    if (_operation == null) return;

    final a = _stored ?? 0;
    final b = double.tryParse(_current) ?? 0;

    _lastSecond = b;
    _lastOperation = _operation;

    final opSymbol = _symbol(_operation!);
    final result = _execute(a, b, _operation!);

    final bExpr = _secondOperandExprForHistory ?? _format(b);
    final expression = "${_format(a)} $opSymbol $bExpr";
    _secondOperandExprForHistory = null;

    final resultStr = _format(result);

    _stored = result.isFinite ? result : null;
    _current = resultStr;
    _operation = null;
    _isTypingSecond = false;
    _justCalculated = true;

    await _saveToHistory(expression: expression, result: resultStr);
    notifyListeners();
  }

  Future<void> repeatEquals() async {
    if (_lastOperation == null || _lastSecond == null) return;

    final a = _stored ?? double.tryParse(_current) ?? 0;
    final result = _execute(a, _lastSecond!, _lastOperation!);

    final expression =
        "${_format(a)} ${_symbol(_lastOperation!)} ${_format(_lastSecond!)}";

    final resultStr = _format(result);

    _stored = result.isFinite ? result : null;
    _current = resultStr;
    _justCalculated = true;

    await _saveToHistory(expression: expression, result: resultStr);
    notifyListeners();
  }

  // ============================
  // ✅ Pending unary start/commit
  // ============================
  void startUnaryInput(PendingUnary u) {
    if (_isErrorState) _reset();
    _unaryPreview = null;

    _pendingTwoArg = null;
    _twoArgStage = 0;
    _logBase = null;
    _rootDegree = null;

    _pendingUnary = u;

    if (_operation != null) {
      _isTypingSecond = true;
      _current = "0";
      _justCalculated = false;
      notifyListeners();
      return;
    }

    _current = "0";
    _stored = null;
    _operation = null;
    _isTypingSecond = false;
    _justCalculated = false;

    notifyListeners();
  }

  Future<void> commitPendingUnary() async {
    final u = _pendingUnary;
    if (u == null) return;

    final hadBinary = _operation != null;

    final argRaw = _current;
    final x = _evalUnaryArg(argRaw);
    final xStrForHistory = argRaw.replaceAll("π", "pi");

    double result;
    String historyExpr;

    // якщо парсер не зміг — одразу NaN
    if (x == null) {
      result = double.nan;
      historyExpr = "${_pendingLabel(u)}($xStrForHistory)";
    } else {
      switch (u) {
        case PendingUnary.sin:
          result = math.sin(_toRad(x));
          historyExpr = "sin($xStrForHistory)";
          break;
        case PendingUnary.cos:
          result = math.cos(_toRad(x));
          historyExpr = "cos($xStrForHistory)";
          break;
        case PendingUnary.tan:
          result = math.tan(_toRad(x));
          historyExpr = "tan($xStrForHistory)";
          break;
        case PendingUnary.cot:
          final t = math.tan(_toRad(x));
          result = (t == 0) ? double.nan : 1 / t;
          historyExpr = "cot($xStrForHistory)";
          break;

        // ✅ inverse trig
        case PendingUnary.arcsin:
          result = (x < -1 || x > 1) ? double.nan : math.asin(x);
          if (_isDeg && result.isFinite) result = _toDeg(result);
          historyExpr = "arcsin($xStrForHistory)";
          break;
        case PendingUnary.arccos:
          result = (x < -1 || x > 1) ? double.nan : math.acos(x);
          if (_isDeg && result.isFinite) result = _toDeg(result);
          historyExpr = "arccos($xStrForHistory)";
          break;
        case PendingUnary.arctan:
          result = math.atan(x);
          if (_isDeg && result.isFinite) result = _toDeg(result);
          historyExpr = "arctan($xStrForHistory)";
          break;
        case PendingUnary.arccot:
          // arccot(x) = atan(1/x), arccot(0)=pi/2
          if (x == 0) {
            result = math.pi / 2;
          } else {
            result = math.atan(1 / x);
          }
          if (_isDeg && result.isFinite) result = _toDeg(result);
          historyExpr = "arccot($xStrForHistory)";
          break;

        case PendingUnary.ln:
          result = x <= 0 ? double.nan : math.log(x);
          historyExpr = "ln($xStrForHistory)";
          break;
        case PendingUnary.log10:
          result = x <= 0 ? double.nan : math.log(x) / math.ln10;
          historyExpr = "log10($xStrForHistory)";
          break;
        case PendingUnary.exp:
          result = math.exp(x);
          historyExpr = "exp($xStrForHistory)";
          break;
        case PendingUnary.sqrt:
          result = x < 0 ? double.nan : math.sqrt(x);
          historyExpr = "sqrt($xStrForHistory)";
          break;
        case PendingUnary.cbrt:
          if (x == 0) {
            result = 0;
          } else {
            result = x < 0
                ? -math.pow(-x, 1 / 3).toDouble()
                : math.pow(x, 1 / 3).toDouble();
          }
          historyExpr = "cbrt($xStrForHistory)";
          break;
        case PendingUnary.sq:
          result = x * x;
          historyExpr = "sq($xStrForHistory)";
          break;
        case PendingUnary.cube:
          result = x * x * x;
          historyExpr = "cube($xStrForHistory)";
          break;
      }
    }

    final resultStr = _format(result);
    _pendingUnary = null;
    _current = resultStr;

    if (!hadBinary) {
      _stored = result.isFinite ? result : null;
      _operation = null;
      _isTypingSecond = false;
      _justCalculated = true;

      await _saveToHistory(expression: historyExpr, result: resultStr);
    } else {
      _secondOperandExprForHistory = historyExpr;
      _isTypingSecond = true;
      _justCalculated = false;
    }

    notifyListeners();
  }

  String _pendingLabel(PendingUnary u) {
    switch (u) {
      case PendingUnary.sin:
        return "sin";
      case PendingUnary.cos:
        return "cos";
      case PendingUnary.tan:
        return "tan";
      case PendingUnary.cot:
        return "cot";
      case PendingUnary.arcsin:
        return "arcsin";
      case PendingUnary.arccos:
        return "arccos";
      case PendingUnary.arctan:
        return "arctan";
      case PendingUnary.arccot:
        return "arccot";
      case PendingUnary.ln:
        return "ln";
      case PendingUnary.log10:
        return "log₁₀";
      case PendingUnary.exp:
        return "e";
      case PendingUnary.sqrt:
        return "√";
      case PendingUnary.cbrt:
        return "∛";
      case PendingUnary.sq:
        return "";
      case PendingUnary.cube:
        return "";
    }
  }

  // ==================
  // ✅ logₓ(y)
  // ==================
  void startLogBaseY() {
    if (_isErrorState) _reset();
    _unaryPreview = null;

    final hadBinary = _operation != null;

    _pendingUnary = null;
    _justCalculated = false;

    _pendingTwoArg = PendingTwoArg.logBase;
    _twoArgStage = 0;
    _logBase = null;
    _current = "0";

    if (!hadBinary) {
      _stored = null;
      _operation = null;
      _isTypingSecond = false;
    } else {
      _isTypingSecond = true;
    }

    notifyListeners();
  }

  // ==================
  // ✅ ⁿ√(x)
  // ==================
  void startNthRoot() {
    if (_isErrorState) _reset();
    _unaryPreview = null;

    final hadBinary = _operation != null;

    _pendingUnary = null;
    _justCalculated = false;

    _pendingTwoArg = PendingTwoArg.nthRoot;
    _twoArgStage = 0;
    _rootDegree = null;
    _current = "0";

    if (!hadBinary) {
      _stored = null;
      _operation = null;
      _isTypingSecond = false;
    } else {
      _isTypingSecond = true;
    }

    notifyListeners();
  }

  Future<void> commitPendingTwoArg() async {
    if (_pendingTwoArg == null) return;

    final hadBinary = _operation != null;

    if (_pendingTwoArg == PendingTwoArg.logBase) {
      if (_twoArgStage == 0) {
        _logBase = double.tryParse(_current) ?? 0;
        _twoArgStage = 1;
        _current = "0";
        _justCalculated = false;
        notifyListeners();
        return;
      }

      final base = _logBase ?? 0;
      final y = double.tryParse(_current) ?? 0;

      final result = (base <= 0 || base == 1 || y <= 0)
          ? double.nan
          : math.log(y) / math.log(base);

      final expr = "log_${_format(base)}(${_format(y)})";
      final resStr = _format(result);

      _pendingTwoArg = null;
      _twoArgStage = 0;
      _logBase = null;

      _current = resStr;

      if (!hadBinary) {
        _stored = result.isFinite ? result : null;
        _operation = null;
        _isTypingSecond = false;
        _justCalculated = true;

        await _saveToHistory(expression: expr, result: resStr);
      } else {
        _secondOperandExprForHistory = expr;
        _isTypingSecond = true;
        _justCalculated = false;
      }

      notifyListeners();
      return;
    }

    if (_pendingTwoArg == PendingTwoArg.nthRoot) {
      if (_twoArgStage == 0) {
        _rootDegree = double.tryParse(_current) ?? 0;
        _twoArgStage = 1;
        _current = "0";
        _justCalculated = false;
        notifyListeners();
        return;
      }

      final n = _rootDegree ?? 0;
      final x = double.tryParse(_current) ?? 0;

      double result;
      if (n == 0) {
        result = double.nan;
      } else if (x < 0 && (n % 2 == 0)) {
        result = double.nan;
      } else {
        result = (x < 0)
            ? -math.pow(-x, 1 / n).toDouble()
            : math.pow(x, 1 / n).toDouble();
      }

      final expr = "root_${_format(n)}(${_format(x)})";
      final resStr = _format(result);

      _pendingTwoArg = null;
      _twoArgStage = 0;
      _rootDegree = null;

      _current = resStr;

      if (!hadBinary) {
        _stored = result.isFinite ? result : null;
        _operation = null;
        _isTypingSecond = false;
        _justCalculated = true;

        await _saveToHistory(expression: expr, result: resStr);
      } else {
        _secondOperandExprForHistory = expr;
        _isTypingSecond = true;
        _justCalculated = false;
      }

      notifyListeners();
      return;
    }
  }

  // =========================
  // ✅ PUBLIC METHODS FOR VIEW
  // =========================
  Future<void> sqrt() async => startUnaryInput(PendingUnary.sqrt);
  Future<void> cbrt() async => startUnaryInput(PendingUnary.cbrt);
  Future<void> square() async => startUnaryInput(PendingUnary.sq);
  Future<void> cube() async => startUnaryInput(PendingUnary.cube);

  Future<void> abs() => _applyUnary(
        displayName: "|x|",
        historyName: "abs",
        fn: (x) => x.abs(),
        previewBuilder: (xStr) => "|$xStr|",
      );

  Future<void> reciprocal() => _applyUnary(
        displayName: "1/x",
        historyName: "inv",
        fn: (x) => x == 0 ? double.nan : 1 / x,
        previewBuilder: (xStr) => "1/($xStr)",
      );

  Future<void> factorial() => _applyUnary(
        displayName: "!",
        historyName: "fact",
        fn: (x) {
          if (x.isNaN || x.isInfinite) return double.nan;
          if (x < 0) return double.nan;
          if (x != x.floor()) return double.nan;
          final n = x.toInt();
          if (n > 170) return double.infinity;

          double r = 1;
          for (int i = 2; i <= n; i++) r *= i;
          return r;
        },
        previewBuilder: (xStr) => "$xStr!",
      );

  Future<void> _applyUnary({
    required String displayName,
    required String historyName,
    required double Function(double x) fn,
    String Function(String xStr)? previewBuilder,
  }) async {
    if (_isErrorState) return;

    if (_pendingTwoArg != null) await commitPendingTwoArg();
    if (_pendingUnary != null) await commitPendingUnary();

    final x = double.tryParse(_current) ?? 0;
    final xStr = _format(x);

    _unaryPreview = previewBuilder?.call(xStr) ?? "$displayName($xStr)";
    notifyListeners();

    final result = fn(x);

    final expression = "$historyName($xStr)";
    final resultStr = _format(result);

    _stored = result.isFinite ? result : null;
    _current = resultStr;
    _operation = null;
    _isTypingSecond = false;
    _justCalculated = true;

    await _saveToHistory(expression: expression, result: resultStr);

    _unaryPreview = null;
    notifyListeners();
  }

  // =========================
  // ✅ PARSER for unary args:
  // supports: 1/2, pi/6, 2*pi/3, (pi/2)
  // =========================
  double? _evalUnaryArg(String raw) {
    var s = raw.trim().toLowerCase();
    if (s.isEmpty) return null;
    s = s.replaceAll('π', 'pi');
    s = s.replaceAll(' ', '');

    s = _stripOuterParens(s);

    // split by * and /
    final parts = <String>[];
    final ops = <String>[];

    var buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final ch = s[i];
      if ((ch == '*' || ch == '/') && buf.isNotEmpty) {
        parts.add(buf.toString());
        ops.add(ch);
        buf = StringBuffer();
      } else {
        buf.write(ch);
      }
    }
    parts.add(buf.toString());

    double? parseAtom(String a) {
      var t = a.trim();
      if (t.isEmpty) return null;
      t = _stripOuterParens(t);

      // unary plus/minus
      if (t.startsWith('+')) t = t.substring(1);
      if (t.startsWith('-')) {
        final v = parseAtom(t.substring(1));
        return v == null ? null : -v;
      }

      if (t == 'pi') return math.pi;

      // NOTE: якщо захочеш e — розкоментуй:
      // if (t == 'e') return math.e;

      return double.tryParse(t);
    }

    final first = parseAtom(parts[0]);
    if (first == null) return null;
    double acc = first;

    for (int i = 0; i < ops.length; i++) {
      final b = parseAtom(parts[i + 1]);
      if (b == null) return null;

      final op = ops[i];
      if (op == '*') {
        acc = acc * b;
      } else {
        if (b == 0) return double.nan;
        acc = acc / b;
      }
    }

    return acc;
  }

  String _stripOuterParens(String s) {
    var t = s;
    while (t.startsWith('(') && t.endsWith(')')) {
      final inner = t.substring(1, t.length - 1);
      if (_isBalanced(inner)) {
        t = inner;
      } else {
        break;
      }
    }
    return t;
  }

  bool _isBalanced(String s) {
    int depth = 0;
    for (final ch in s.split('')) {
      if (ch == '(') depth++;
      if (ch == ')') {
        depth--;
        if (depth < 0) return false;
      }
    }
    return depth == 0;
  }

  // ===== helpers =====
  double _toRad(double x) => _isDeg ? (x * math.pi / 180.0) : x;
  double _toDeg(double r) => r * 180.0 / math.pi;

  double _execute(double a, double b, MathematicsFunctions op) {
    switch (op) {
      case MathematicsFunctions.add:
        return a + b;
      case MathematicsFunctions.subtract:
        return a - b;
      case MathematicsFunctions.multiply:
        return a * b;
      case MathematicsFunctions.divide:
        return b == 0 ? double.nan : a / b;
      case MathematicsFunctions.mod:
        if (b == 0) return double.nan;
        return a % b;
      case MathematicsFunctions.percent:
        return a * b / 100;
      case MathematicsFunctions.power:
        if (a < 0 && b != b.floor()) return double.nan;
        return math.pow(a, b).toDouble();
      case MathematicsFunctions.logBase:
        return double.nan;
    }
  }

  void _reset() {
    _unaryPreview = null;
    _pendingUnary = null;

    _pendingTwoArg = null;
    _twoArgStage = 0;
    _logBase = null;
    _rootDegree = null;

    _secondOperandExprForHistory = null;

    _current = "0";
    _stored = null;
    _operation = null;
    _isTypingSecond = false;
    _justCalculated = false;

    _lastSecond = null;
    _lastOperation = null;
  }

  String _symbol(MathematicsFunctions op) {
    switch (op) {
      case MathematicsFunctions.add:
        return '+';
      case MathematicsFunctions.subtract:
        return '-';
      case MathematicsFunctions.multiply:
        return '×';
      case MathematicsFunctions.divide:
        return '÷';
      case MathematicsFunctions.mod:
        return 'mod';
      case MathematicsFunctions.percent:
        return '%';
      case MathematicsFunctions.power:
        return '^';
      case MathematicsFunctions.logBase:
        return 'log';
    }
  }

  String _format(double v) {
    if (v.isNaN) return "NaN";
    if (v.isInfinite) return "∞";
    if (v == v.toInt()) return v.toInt().toString();
    return double.parse(v.toStringAsPrecision(12)).toString();
  }

  String _toSuperscript(String s) {
    const map = {
      '0': '⁰',
      '1': '¹',
      '2': '²',
      '3': '³',
      '4': '⁴',
      '5': '⁵',
      '6': '⁶',
      '7': '⁷',
      '8': '⁸',
      '9': '⁹',
      '+': '⁺',
      '-': '⁻',
      '.': '·',
      '(': '⁽',
      ')': '⁾',
    };
    return s.split('').map((c) => map[c] ?? c).join();
  }

  String _toSubscript(String s) {
    const map = {
      '0': '₀',
      '1': '₁',
      '2': '₂',
      '3': '₃',
      '4': '₄',
      '5': '₅',
      '6': '₆',
      '7': '₇',
      '8': '₈',
      '9': '₉',
      '+': '₊',
      '-': '₋',
      '.': '·',
      '(': '₍',
      ')': '₎',
    };
    return s.split('').map((c) => map[c] ?? c).join();
  }
}
