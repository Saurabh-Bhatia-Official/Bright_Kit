import 'dart:math' as math;

/// Recursive-descent mathematical expression evaluator supporting:
/// - Operators: `+`, `-`, `*`, `/`, `%` (modulo), `^` (right-assoc power)
/// - Unary: `+`, `-`, postfix `!` (factorial)
/// - Implicit multiplication: `2pi`, `3(4+5)`, `2x`
/// - Constants: `pi`, `e`, `tau`, `ans`
/// - Functions: `sin`, `cos`, `tan`, `asin`, `acos`, `atan`, `sinh`, `cosh`,
///   `tanh`, `sqrt`, `cbrt`, `ln`, `log` (base 10), `log2`, `exp`, `abs`,
///   `floor`, `ceil`, `round`
/// - Optional variables map (e.g. `{'x': 2.5}` for Graph Plotter)
/// - Degrees or Radians angle mode for trigonometric functions.
class ExpressionParser {
  ExpressionParser({
    this.useDegrees = false,
    Map<String, double>? variables,
  }) : variables = variables ?? const {};

  final bool useDegrees;
  final Map<String, double> variables;

  double evaluate(String expression) {
    final normalized = expression
        .replaceAll('×', '*')
        .replaceAll('÷', '/')
        .replaceAll('−', '-')
        .replaceAll('π', 'pi')
        .replaceAll('√', 'sqrt')
        .replaceAll('^', '^')
        .trim();
    if (normalized.isEmpty) {
      throw const FormatException('Expression is empty');
    }
    final tokens = _tokenize(normalized);
    final parser = _Parser(tokens, useDegrees: useDegrees, variables: variables);
    final value = parser.parseExpression();
    if (!parser.isAtEnd) {
      throw FormatException('Unexpected token "${parser.peek.value}"');
    }
    return value;
  }

  /// Safely attempts evaluation and returns null on syntax/domain errors.
  double? tryEvaluate(String expression) {
    try {
      final result = evaluate(expression);
      return result.isFinite ? result : null;
    } catch (_) {
      return null;
    }
  }

  static String formatResult(double value, {int maxDecimals = 10}) {
    if (value.isNaN) return 'NaN';
    if (value.isInfinite) return value.isNegative ? '-∞' : '∞';
    if (value == 0) return '0';
    final absVal = value.abs();
    if (absVal >= 1e12 || absVal < 1e-9) {
      return value.toStringAsExponential(6).replaceAll(RegExp(r'\.?0+e'), 'e');
    }
    final fixed = value.toStringAsFixed(maxDecimals);
    return fixed
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  List<_Token> _tokenize(String input) {
    final raw = <_Token>[];
    var i = 0;
    while (i < input.length) {
      final c = input[i];
      if (c == ' ' || c == '\t' || c == '\n' || c == ',') {
        i++;
        continue;
      }
      if (_isDigit(c) || c == '.') {
        final start = i;
        var hasDot = c == '.';
        i++;
        while (i < input.length) {
          final ch = input[i];
          if (_isDigit(ch)) {
            i++;
          } else if (ch == '.' && !hasDot) {
            hasDot = true;
            i++;
          } else if ((ch == 'e' || ch == 'E') && i > start) {
            // Scientific notation like 1e-5 or 2.5E+3
            if (i + 1 < input.length &&
                (_isDigit(input[i + 1]) ||
                    ((input[i + 1] == '+' || input[i + 1] == '-') &&
                        i + 2 < input.length &&
                        _isDigit(input[i + 2])))) {
              i++;
              if (input[i] == '+' || input[i] == '-') i++;
            } else {
              break;
            }
          } else {
            break;
          }
        }
        raw.add(_Token(_TokenType.number, input.substring(start, i)));
        continue;
      }
      if (_isLetter(c)) {
        final start = i;
        i++;
        while (i < input.length &&
            (_isLetter(input[i]) || _isDigit(input[i]) || input[i] == '_')) {
          i++;
        }
        raw.add(_Token(_TokenType.ident, input.substring(start, i).toLowerCase()));
        continue;
      }
      switch (c) {
        case '+':
        case '-':
        case '*':
        case '/':
        case '%':
        case '^':
        case '!':
          raw.add(_Token(_TokenType.op, c));
          i++;
        case '(':
          raw.add(const _Token(_TokenType.lparen, '('));
          i++;
        case ')':
          raw.add(const _Token(_TokenType.rparen, ')'));
          i++;
        default:
          throw FormatException('Unexpected character "$c"');
      }
    }

    // Insert implicit multiplication tokens:
    // number/rparen/ident/! followed by lparen/ident/number
    final out = <_Token>[];
    for (var idx = 0; idx < raw.length; idx++) {
      final cur = raw[idx];
      if (out.isNotEmpty) {
        final prev = out.last;
        final prevEndsValue = prev.type == _TokenType.number ||
            prev.type == _TokenType.rparen ||
            (prev.type == _TokenType.op && prev.value == '!') ||
            (prev.type == _TokenType.ident && !_functions.contains(prev.value));
        final curStartsValue = cur.type == _TokenType.lparen ||
            cur.type == _TokenType.ident ||
            cur.type == _TokenType.number;
        if (prevEndsValue && curStartsValue) {
          out.add(const _Token(_TokenType.op, '*'));
        }
      }
      out.add(cur);
    }
    return out;
  }

  static bool _isDigit(String c) => c.codeUnitAt(0) >= 48 && c.codeUnitAt(0) <= 57;
  static bool _isLetter(String c) {
    final code = c.codeUnitAt(0);
    return (code >= 65 && code <= 90) || (code >= 97 && code <= 122);
  }

  static const _functions = {
    'sin',
    'cos',
    'tan',
    'asin',
    'acos',
    'atan',
    'sinh',
    'cosh',
    'tanh',
    'sqrt',
    'cbrt',
    'ln',
    'log',
    'log2',
    'exp',
    'abs',
    'floor',
    'ceil',
    'round',
  };
}

enum _TokenType { number, ident, op, lparen, rparen }

class _Token {
  const _Token(this.type, this.value);
  final _TokenType type;
  final String value;
}

class _Parser {
  _Parser(this.tokens, {required this.useDegrees, required this.variables});

  final List<_Token> tokens;
  final bool useDegrees;
  final Map<String, double> variables;
  int pos = 0;

  bool get isAtEnd => pos >= tokens.length;
  _Token get peek => tokens[pos];
  _Token advance() => tokens[pos++];

  double parseExpression() {
    var left = parseTerm();
    while (!isAtEnd &&
        peek.type == _TokenType.op &&
        (peek.value == '+' || peek.value == '-')) {
      final op = advance().value;
      final right = parseTerm();
      left = op == '+' ? left + right : left - right;
    }
    return left;
  }

  double parseTerm() {
    var left = parseUnary();
    while (!isAtEnd &&
        peek.type == _TokenType.op &&
        (peek.value == '*' || peek.value == '/' || peek.value == '%')) {
      final op = advance().value;
      final right = parseUnary();
      if (op == '*') {
        left *= right;
      } else if (op == '/') {
        if (right == 0) throw const FormatException('Division by zero');
        left /= right;
      } else {
        if (right == 0) throw const FormatException('Modulo by zero');
        left %= right;
      }
    }
    return left;
  }

  double parseUnary() {
    if (!isAtEnd && peek.type == _TokenType.op) {
      if (peek.value == '+') {
        advance();
        return parseUnary();
      }
      if (peek.value == '-') {
        advance();
        return -parseUnary();
      }
    }
    return parsePower();
  }

  double parsePower() {
    final base = parsePostfix();
    if (!isAtEnd && peek.type == _TokenType.op && peek.value == '^') {
      advance();
      final exponent = parseUnary();
      return math.pow(base, exponent).toDouble();
    }
    return base;
  }

  double parsePostfix() {
    var value = parsePrimary();
    while (!isAtEnd && peek.type == _TokenType.op && peek.value == '!') {
      advance();
      value = _factorial(value);
    }
    return value;
  }

  double parsePrimary() {
    if (isAtEnd) {
      throw const FormatException('Unexpected end of expression');
    }
    final tok = advance();
    if (tok.type == _TokenType.number) {
      final v = double.tryParse(tok.value);
      if (v == null) throw FormatException('Invalid number "${tok.value}"');
      return v;
    }
    if (tok.type == _TokenType.lparen) {
      final v = parseExpression();
      if (isAtEnd || peek.type != _TokenType.rparen) {
        throw const FormatException('Missing closing parenthesis');
      }
      advance();
      return v;
    }
    if (tok.type == _TokenType.ident) {
      final name = tok.value;
      if (ExpressionParser._functions.contains(name)) {
        double arg;
        if (!isAtEnd && peek.type == _TokenType.lparen) {
          advance();
          arg = parseExpression();
          if (isAtEnd || peek.type != _TokenType.rparen) {
            throw const FormatException('Missing closing parenthesis');
          }
          advance();
        } else {
          arg = parseUnary();
        }
        return _callFunction(name, arg);
      }
      if (variables.containsKey(name)) {
        return variables[name]!;
      }
      return switch (name) {
        'pi' => math.pi,
        'e' => math.e,
        'tau' => math.pi * 2,
        _ => throw FormatException('Unknown identifier "$name"'),
      };
    }
    throw FormatException('Unexpected token "${tok.value}"');
  }

  double _callFunction(String name, double x) {
    final rad = useDegrees ? x * math.pi / 180.0 : x;
    return switch (name) {
      'sin' => math.sin(rad),
      'cos' => math.cos(rad),
      'tan' => math.tan(rad),
      'asin' => useDegrees ? math.asin(x) * 180.0 / math.pi : math.asin(x),
      'acos' => useDegrees ? math.acos(x) * 180.0 / math.pi : math.acos(x),
      'atan' => useDegrees ? math.atan(x) * 180.0 / math.pi : math.atan(x),
      'sinh' => (math.exp(x) - math.exp(-x)) / 2,
      'cosh' => (math.exp(x) + math.exp(-x)) / 2,
      'tanh' => (math.exp(x) - math.exp(-x)) / (math.exp(x) + math.exp(-x)),
      'sqrt' => x < 0
          ? throw const FormatException('Square root of negative number')
          : math.sqrt(x),
      'cbrt' => x < 0 ? -math.pow(-x, 1 / 3).toDouble() : math.pow(x, 1 / 3).toDouble(),
      'ln' => x <= 0
          ? throw const FormatException('Logarithm of non-positive number')
          : math.log(x),
      'log' => x <= 0
          ? throw const FormatException('Logarithm of non-positive number')
          : math.log(x) / math.ln10,
      'log2' => x <= 0
          ? throw const FormatException('Logarithm of non-positive number')
          : math.log(x) / math.ln2,
      'exp' => math.exp(x),
      'abs' => x.abs(),
      'floor' => x.floorToDouble(),
      'ceil' => x.ceilToDouble(),
      'round' => x.roundToDouble(),
      _ => throw FormatException('Unknown function "$name"'),
    };
  }

  double _factorial(double n) {
    if (n < 0 || n != n.roundToDouble() || n > 170) {
      throw const FormatException('Factorial requires integer 0..170');
    }
    var result = 1.0;
    for (var i = 2; i <= n.toInt(); i++) {
      result *= i;
    }
    return result;
  }
}
