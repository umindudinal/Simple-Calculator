import 'package:flutter_test/flutter_test.dart';
import 'package:simple_calculator/calculator_logic.dart';

void main() {
  group('CalculatorLogic - Basic', () {
    late CalculatorLogic calc;

    setUp(() {
      calc = CalculatorLogic();
    });

    test('initial state is 0 with empty expression', () {
      expect(calc.display, '0');
      expect(calc.expression, '');
      expect(calc.hasError, isFalse);
      expect(calc.isDegrees, isTrue);
    });

    test('basic arithmetic operations (+, -, ×, ÷)', () {
      for (final key in ['1', '2', '+', '8', '=']) {
        calc.press(key);
      }
      expect(calc.display, '20');
      expect(calc.expression, '12 + 8 =');

      calc.clear();
      for (final key in ['9', '-', '4', '=']) {
        calc.press(key);
      }
      expect(calc.display, '5');

      calc.clear();
      for (final key in ['6', '×', '7', '=']) {
        calc.press(key);
      }
      expect(calc.display, '42');

      calc.clear();
      for (final key in ['8', '÷', '2', '=']) {
        calc.press(key);
      }
      expect(calc.display, '4');
    });

    test('floating point precision (0.1 + 0.2 = 0.3)', () {
      for (final key in ['0', '.', '1', '+', '0', '.', '2', '=']) {
        calc.press(key);
      }
      expect(calc.display, '0.3');
    });

    test('chained operations evaluate left-to-right', () {
      for (final key in ['5', '+', '3', '×', '2', '=']) {
        calc.press(key);
      }
      expect(calc.display, '16');
    });

    test('division by zero produces Error and recovers on digit or clear', () {
      for (final key in ['9', '÷', '0', '=']) {
        calc.press(key);
      }
      expect(calc.display, 'Error');
      expect(calc.hasError, isTrue);

      calc.press('5');
      expect(calc.hasError, isFalse);
      expect(calc.display, '5');
    });

    test('toggle sign (±), percent (%), and backspace (⌫)', () {
      calc.press('4');
      calc.press('5');
      calc.press('±');
      expect(calc.display, '-45');
      calc.press('±');
      expect(calc.display, '45');

      calc.press('⌫');
      expect(calc.display, '4');
      calc.press('⌫');
      expect(calc.display, '0');

      calc.clear();
      for (final key in ['2', '0', '0', '+', '1', '0', '%', '=']) {
        calc.press(key);
      }
      expect(calc.display, '220');
    });

    test('repeated equals repeats last operation', () {
      for (final key in ['5', '+', '2', '=', '=']) {
        calc.press(key);
      }
      expect(calc.display, '9');
    });
  });

  group('CalculatorLogic - Scientific', () {
    late CalculatorLogic calc;

    setUp(() {
      calc = CalculatorLogic();
    });

    test('trig functions in DEG and RAD', () {
      for (final key in ['3', '0', 'sin']) {
        calc.press(key);
      }
      expect(calc.display, '0.5');

      calc.clear();
      for (final key in ['9', '0', 'cos']) {
        calc.press(key);
      }
      expect(calc.display, '0');

      calc.clear();
      for (final key in ['9', '0', 'tan']) {
        calc.press(key);
      }
      expect(calc.display, 'Error');

      calc.clear();
      calc.toggleAngleUnit();
      expect(calc.isDegrees, isFalse);
      calc.press('0');
      calc.press('cos');
      expect(calc.display, '1');
    });

    test('log, ln, sqrt, square, reciprocal, factorial, and power', () {
      for (final key in ['1', '0', '0', '0', 'log']) {
        calc.press(key);
      }
      expect(calc.display, '3');

      calc.clear();
      calc.press('e');
      calc.press('ln');
      expect(calc.display, '1');

      calc.clear();
      for (final key in ['1', '6', '√']) {
        calc.press(key);
      }
      expect(calc.display, '4');

      calc.clear();
      for (final key in ['9', 'x²']) {
        calc.press(key);
      }
      expect(calc.display, '81');

      calc.clear();
      for (final key in ['4', '1/x']) {
        calc.press(key);
      }
      expect(calc.display, '0.25');

      calc.clear();
      for (final key in ['5', 'n!']) {
        calc.press(key);
      }
      expect(calc.display, '120');

      calc.clear();
      for (final key in ['2', 'xʸ', '8', '=']) {
        calc.press(key);
      }
      expect(calc.display, '256');
    });

    test('parentheses evaluate nested expressions properly', () {
      for (final key in ['2', '×', '(', '3', '+', '4', ')', '=']) {
        calc.press(key);
      }
      expect(calc.display, '14');
    });

    test('invalid domain inputs produce Error', () {
      calc.press('0');
      calc.press('log');
      expect(calc.hasError, isTrue);

      calc.clear();
      calc.press('1');
      calc.press('±');
      calc.press('√');
      expect(calc.hasError, isTrue);

      calc.clear();
      calc.press('0');
      calc.press('1/x');
      expect(calc.hasError, isTrue);

      calc.clear();
      calc.press('2');
      calc.press('±');
      calc.press('n!');
      expect(calc.hasError, isTrue);
    });
  });
}
