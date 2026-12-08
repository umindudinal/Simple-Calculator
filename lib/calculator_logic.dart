import 'dart:math' as math;

class _ParenFrame {
  const _ParenFrame({
    required this.firstOperand,
    required this.operator,
    required this.exprPrefix,
  });

  final double? firstOperand;
  final String? operator;
  final String exprPrefix;
}

/// Calculator state machine supporting both basic and scientific operations.
class CalculatorLogic {
  String _display = '0';
  String _expression = '';
  double? _firstOperand;
  String? _operator;
  bool _waitingForSecondOperand = false;
  bool _justEvaluated = false;
  bool _hasError = false;
  String? _lastOperator;
  double? _lastSecondOperand;
  bool _isDegrees = true;
  final List<_ParenFrame> _parenStack = [];

  static const int _maxDigits = 15;

  String get display => _display;
  String get expression => _expression;
  String? get activeOperator => _waitingForSecondOperand ? _operator : null;
  bool get hasError => _hasError;
  bool get isDegrees => _isDegrees;
  int get openParenCount => _parenStack.length;

  void toggleAngleUnit() {
    _isDegrees = !_isDegrees;
  }

  /// Handles any calculator button label.
  void press(String label) {
    switch (label) {
      case 'C':
        clear();
      case '⌫':
        backspace();
      case '±':
        toggleSign();
      case '%':
        percent();
      case '.':
        inputDecimal();
      case '=':
        evaluate();
      case '+':
      case '-':
      case '×':
      case '÷':
        setOperator(label);
      case 'xʸ':
      case '^':
        setOperator('^');
      case '(':
        openParen();
      case ')':
        closeParen();
      case 'π':
        inputConstant('π', math.pi);
      case 'e':
        inputConstant('e', math.e);
      case 'sin':
      case 'cos':
      case 'tan':
      case 'log':
      case 'ln':
      case '√':
      case 'x²':
      case '1/x':
      case 'n!':
        applyUnary(label);
      default:
        if (label.length == 1 &&
            label.codeUnitAt(0) >= 48 &&
            label.codeUnitAt(0) <= 57) {
          inputDigit(label);
        }
    }
  }

  void inputDigit(String digit) {
    if (_hasError) {
      clear();
    }

    if (_justEvaluated) {
      _firstOperand = null;
      _operator = null;
      _lastOperator = null;
      _lastSecondOperand = null;
      _expression = '';
      _justEvaluated = false;
      _display = digit;
      return;
    }

    if (_waitingForSecondOperand) {
      _display = digit;
      _waitingForSecondOperand = false;
      return;
    }

    if (_display == '0') {
      _display = digit;
      return;
    }

    final digitCount = _display.replaceAll('-', '').replaceAll('.', '').length;
    if (digitCount >= _maxDigits) {
      return;
    }

    _display += digit;
  }

  void inputDecimal() {
    if (_hasError) {
      clear();
    }

    if (_justEvaluated) {
      _firstOperand = null;
      _operator = null;
      _lastOperator = null;
      _lastSecondOperand = null;
      _expression = '';
      _justEvaluated = false;
      _display = '0.';
      return;
    }

    if (_waitingForSecondOperand) {
      _display = '0.';
      _waitingForSecondOperand = false;
      return;
    }

    if (!_display.contains('.')) {
      _display += '.';
    }
  }

  void inputConstant(String symbol, double value) {
    if (_hasError) {
      clear();
    }

    if (_justEvaluated) {
      _firstOperand = null;
      _operator = null;
      _lastOperator = null;
      _lastSecondOperand = null;
      _expression = '';
      _justEvaluated = false;
    }

    _waitingForSecondOperand = false;
    _display = _formatNumber(value);
    if (_parenStack.isEmpty && _operator == null) {
      _expression = symbol;
    }
  }

  void clear() {
    _display = '0';
    _expression = '';
    _firstOperand = null;
    _operator = null;
    _waitingForSecondOperand = false;
    _justEvaluated = false;
    _hasError = false;
    _lastOperator = null;
    _lastSecondOperand = null;
    _parenStack.clear();
  }

  void backspace() {
    if (_hasError) {
      clear();
      return;
    }
    if (_waitingForSecondOperand || _justEvaluated) {
      return;
    }

    if (_display.length <= 1 ||
        (_display.startsWith('-') && _display.length == 2)) {
      _display = '0';
    } else {
      _display = _display.substring(0, _display.length - 1);
      if (_display == '-') {
        _display = '0';
      }
    }
  }

  void toggleSign() {
    if (_hasError) return;

    final parsed = double.tryParse(_display);
    if (parsed == null || parsed == 0) return;

    if (_justEvaluated) {
      _justEvaluated = false;
      _expression = '';
      _firstOperand = null;
      _operator = null;
    }

    if (_display.startsWith('-')) {
      _display = _display.substring(1);
    } else {
      _display = '-$_display';
    }
  }

  void percent() {
    if (_hasError) return;

    final current = double.tryParse(_display);
    if (current == null) return;

    final double result;
    if (_firstOperand != null &&
        _operator != null &&
        !_waitingForSecondOperand) {
      if (_operator == '+' || _operator == '-') {
        result = _firstOperand! * (current / 100);
      } else {
        result = current / 100;
      }
    } else {
      result = current / 100;
      if (_justEvaluated) {
        _justEvaluated = false;
        _expression = '';
        _firstOperand = null;
        _operator = null;
      }
    }

    _display = _formatNumber(result);
  }

  void applyUnary(String fn) {
    if (_hasError) return;

    final current = double.tryParse(_display);
    if (current == null) return;

    final double? result = _computeUnary(fn, current);
    final formattedInput = _formatNumber(current);
    final label = _formatUnaryExpression(fn, formattedInput);

    if (result == null) {
      _setError(label);
      return;
    }

    _display = _formatNumber(result);
    _waitingForSecondOperand = false;

    if (_operator == null && _parenStack.isEmpty) {
      _expression = '$label =';
      _firstOperand = result;
      _justEvaluated = true;
      _lastOperator = null;
      _lastSecondOperand = null;
    }
  }

  void openParen() {
    if (_hasError) {
      clear();
    }

    if (_justEvaluated) {
      _firstOperand = null;
      _operator = null;
      _lastOperator = null;
      _lastSecondOperand = null;
      _expression = '';
      _justEvaluated = false;
    }

    final prefix = _buildExprPrefix();
    _parenStack.add(
      _ParenFrame(
        firstOperand: _firstOperand,
        operator: _operator,
        exprPrefix: prefix,
      ),
    );
    _firstOperand = null;
    _operator = null;
    _waitingForSecondOperand = true;
    _display = '0';
    _expression = prefix.isEmpty ? '(' : '$prefix (';
  }

  void closeParen() {
    if (_hasError || _parenStack.isEmpty) return;

    final double? innerValue;
    final String innerText;
    if (_operator != null) {
      final first = _firstOperand ?? 0;
      final second =
          _waitingForSecondOperand ? first : (double.tryParse(_display) ?? 0);
      innerValue = _compute(first, second, _operator!);
      innerText = '${_formatNumber(first)} $_operator ${_formatNumber(second)}';
    } else {
      innerValue = double.tryParse(_display) ?? 0;
      innerText = _formatNumber(innerValue);
    }

    final frame = _parenStack.removeLast();
    if (innerValue == null) {
      _setError(
        frame.exprPrefix.isEmpty
            ? '($innerText)'
            : '${frame.exprPrefix} ($innerText)',
      );
      return;
    }

    _firstOperand = frame.firstOperand;
    _operator = frame.operator;
    _waitingForSecondOperand = false;
    _justEvaluated = false;
    _display = _formatNumber(innerValue);
    _expression = frame.exprPrefix.isEmpty
        ? '($innerText)'
        : '${frame.exprPrefix} ($innerText)';
  }

  void setOperator(String op) {
    if (_hasError) return;

    final current = double.tryParse(_display) ?? 0;

    if (_operator != null && !_waitingForSecondOperand && !_justEvaluated) {
      final result = _compute(_firstOperand!, current, _operator!);
      if (result == null) {
        _setError(
          '${_formatNumber(_firstOperand!)} $_operator ${_formatNumber(current)} =',
        );
        return;
      }
      _firstOperand = result;
      _display = _formatNumber(result);
    } else {
      _firstOperand = current;
    }

    _operator = op;
    _waitingForSecondOperand = true;
    _justEvaluated = false;
    _expression = _buildExprPrefix();
  }

  void evaluate() {
    if (_hasError) return;

    while (_parenStack.isNotEmpty) {
      closeParen();
      if (_hasError) return;
    }

    if (_operator == null) {
      if (_justEvaluated &&
          _lastOperator != null &&
          _lastSecondOperand != null) {
        final first = double.tryParse(_display) ?? 0;
        final second = _lastSecondOperand!;
        final op = _lastOperator!;
        final result = _compute(first, second, op);
        if (result == null) {
          _setError('${_formatNumber(first)} $op ${_formatNumber(second)} =');
          return;
        }
        _expression = '${_formatNumber(first)} $op ${_formatNumber(second)} =';
        _display = _formatNumber(result);
        _firstOperand = result;
      }
      return;
    }

    final first = _firstOperand ?? 0;
    final second =
        _waitingForSecondOperand ? first : (double.tryParse(_display) ?? 0);
    final op = _operator!;

    final result = _compute(first, second, op);
    if (result == null) {
      _setError('${_formatNumber(first)} $op ${_formatNumber(second)} =');
      return;
    }

    _expression = '${_formatNumber(first)} $op ${_formatNumber(second)} =';
    _display = _formatNumber(result);
    _lastOperator = op;
    _lastSecondOperand = second;
    _firstOperand = result;
    _operator = null;
    _waitingForSecondOperand = false;
    _justEvaluated = true;
  }

  String _buildExprPrefix() {
    final parentPrefix =
        _parenStack.isEmpty ? '' : '${_parenStack.last.exprPrefix} ('.trimLeft();
    if (_operator == null || _firstOperand == null) {
      return parentPrefix;
    }
    final currentPart = '${_formatNumber(_firstOperand!)} $_operator';
    return parentPrefix.isEmpty ? currentPart : '$parentPrefix $currentPart';
  }

  String _formatUnaryExpression(String fn, String valueText) {
    switch (fn) {
      case '√':
        return '√($valueText)';
      case 'x²':
        return '($valueText)²';
      case '1/x':
        return '1/($valueText)';
      case 'n!':
        return '($valueText)!';
      default:
        return '$fn($valueText)';
    }
  }

  double? _computeUnary(String fn, double x) {
    final double result;
    switch (fn) {
      case 'sin':
        if (_isDegrees && x % 180 == 0) {
          result = 0;
        } else {
          final rad = _isDegrees ? x * math.pi / 180 : x;
          result = math.sin(rad);
        }
      case 'cos':
        if (_isDegrees && (x.abs() % 180) == 90) {
          result = 0;
        } else {
          final rad = _isDegrees ? x * math.pi / 180 : x;
          result = math.cos(rad);
        }
      case 'tan':
        if (_isDegrees) {
          if ((x.abs() % 180) == 90) return null;
          if (x % 180 == 0) {
            result = 0;
          } else {
            result = math.tan(x * math.pi / 180);
          }
        } else {
          result = math.tan(x);
        }
      case 'log':
        if (x <= 0) return null;
        result = math.log(x) / math.ln10;
      case 'ln':
        if (x <= 0) return null;
        result = math.log(x);
      case '√':
        if (x < 0) return null;
        result = math.sqrt(x);
      case 'x²':
        result = x * x;
      case '1/x':
        if (x == 0) return null;
        result = 1 / x;
      case 'n!':
        if (x < 0 || x != x.truncateToDouble() || x > 170) {
          return null;
        }
        var acc = 1.0;
        for (var i = 2; i <= x.toInt(); i++) {
          acc *= i;
        }
        result = acc;
      default:
        return null;
    }
    if (!result.isFinite) return null;
    return result;
  }

  void _setError(String expr) {
    _display = 'Error';
    _expression = expr;
    _hasError = true;
    _firstOperand = null;
    _operator = null;
    _waitingForSecondOperand = false;
    _justEvaluated = false;
    _lastOperator = null;
    _lastSecondOperand = null;
    _parenStack.clear();
  }

  double? _compute(double a, double b, String op) {
    final double result;
    switch (op) {
      case '+':
        result = a + b;
      case '-':
        result = a - b;
      case '×':
        result = a * b;
      case '÷':
        if (b == 0) return null;
        result = a / b;
      case '^':
        result = math.pow(a, b).toDouble();
      default:
        return null;
    }
    if (!result.isFinite) return null;
    return result;
  }

  String _formatNumber(double value) {
    if (value == 0) return '0';

    if (value.abs() >= 1e12 || value.abs() < 1e-9) {
      final exp = value.toStringAsExponential(6);
      final parts = exp.split('e');
      final mantissa = parts[0].replaceFirst(RegExp(r'\.?0+$'), '');
      return '${mantissa}e${parts[1]}';
    }

    final cleaned = double.parse(value.toStringAsPrecision(12));
    if (cleaned == cleaned.truncateToDouble()) {
      return cleaned.toInt().toString();
    }
    var text = cleaned.toString();
    if (text.endsWith('.0')) {
      text = text.substring(0, text.length - 2);
    }
    return text;
  }
}
