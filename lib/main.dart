import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'calculator_logic.dart';

void main() {
  runApp(const SimpleCalculatorApp());
}

enum CalculatorMode { basic, scientific }

class SimpleCalculatorApp extends StatelessWidget {
  const SimpleCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Simple Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0E1117),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFFF9F0A),
          surface: Color(0xFF161B22),
        ),
        useMaterial3: true,
      ),
      home: const CalculatorScreen(),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  CalculatorLogic _logic = CalculatorLogic();
  final FocusNode _focusNode = FocusNode();
  CalculatorMode _mode = CalculatorMode.basic;

  static const List<List<String>> _basicRows = [
    ['C', '⌫', '%', '÷'],
    ['7', '8', '9', '×'],
    ['4', '5', '6', '-'],
    ['1', '2', '3', '+'],
    ['±', '0', '.', '='],
  ];

  static const List<List<String>> _scientificRows = [
    ['sin', 'cos', 'tan', 'log', 'ln'],
    ['x²', 'xʸ', '√', '1/x', 'n!'],
    ['(', ')', 'C', '⌫', '÷'],
    ['π', '7', '8', '9', '×'],
    ['e', '4', '5', '6', '-'],
    ['%', '1', '2', '3', '+'],
    ['±', '0', '.', '='],
  ];

  static const Set<String> _operators = {'÷', '×', '-', '+'};
  static const Set<String> _utilities = {'C', '⌫', '%'};
  static const Set<String> _scientificButtons = {
    'sin',
    'cos',
    'tan',
    'log',
    'ln',
    'x²',
    'xʸ',
    '√',
    '1/x',
    'n!',
    '(',
    ')',
    'π',
    'e',
  };

  @override
  void reassemble() {
    super.reassemble();
    if (_mode != CalculatorMode.basic && _mode != CalculatorMode.scientific) {
      _mode = CalculatorMode.basic;
    }
    try {
      // Reinitialize stale pre-edit CalculatorLogic instances after hot reload.
      _logic.openParenCount;
      _logic.isDegrees;
    } catch (_) {
      _logic = CalculatorLogic();
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _onButtonPressed(String label) {
    setState(() {
      _logic.press(label);
    });
  }

  void _setMode(CalculatorMode mode) {
    if (_mode == mode) return;
    setState(() {
      _mode = mode;
    });
  }

  void _toggleAngleUnit() {
    setState(() {
      _logic.toggleAngleUnit();
    });
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) {
      return KeyEventResult.ignored;
    }

    final mapped = _mapKeyToButton(event);
    if (mapped == null) {
      return KeyEventResult.ignored;
    }

    _onButtonPressed(mapped);
    return KeyEventResult.handled;
  }

  String? _mapKeyToButton(KeyDownEvent event) {
    final key = event.logicalKey;
    final char = event.character;

    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter ||
        char == '=') {
      return '=';
    }
    if (key == LogicalKeyboardKey.backspace) {
      return '⌫';
    }
    if (key == LogicalKeyboardKey.escape || key == LogicalKeyboardKey.delete) {
      return 'C';
    }
    if (char == '*') return '×';
    if (char == '/') return '÷';
    if (char == '^') return 'xʸ';
    if (char == '+' ||
        char == '-' ||
        char == '%' ||
        char == '.' ||
        char == '(' ||
        char == ')') {
      return char;
    }
    if (char != null &&
        char.length == 1 &&
        char.codeUnitAt(0) >= 48 &&
        char.codeUnitAt(0) <= 57) {
      return char;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final isScientific = _mode == CalculatorMode.scientific;

    return Scaffold(
      body: Focus(
        focusNode: _focusNode,
        autofocus: true,
        onKeyEvent: _handleKeyEvent,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
                child: Column(
                  children: [
                    _TopControlsBar(
                      mode: _mode,
                      isDegrees: _logic.isDegrees,
                      onModeChanged: _setMode,
                      onToggleAngleUnit: _toggleAngleUnit,
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      flex: isScientific ? 2 : 3,
                      child: _DisplayPanel(
                        expression: _logic.expression,
                        display: _logic.display,
                        hasError: _logic.hasError,
                        isScientific: isScientific,
                        isDegrees: _logic.isDegrees,
                        openParenCount: _logic.openParenCount,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Expanded(
                      flex: isScientific ? 6 : 5,
                      child: _ButtonGrid(
                        rows: isScientific ? _scientificRows : _basicRows,
                        isScientific: isScientific,
                        activeOperator: _logic.activeOperator,
                        operators: _operators,
                        utilities: _utilities,
                        scientificButtons: _scientificButtons,
                        onPressed: _onButtonPressed,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TopControlsBar extends StatelessWidget {
  const _TopControlsBar({
    required this.mode,
    required this.isDegrees,
    required this.onModeChanged,
    required this.onToggleAngleUnit,
  });

  final CalculatorMode mode;
  final bool isDegrees;
  final ValueChanged<CalculatorMode> onModeChanged;
  final VoidCallback onToggleAngleUnit;

  @override
  Widget build(BuildContext context) {
    final isScientific = mode == CalculatorMode.scientific;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: const Color(0xFF161B22),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFF262C36)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _ModeChip(
                key: const Key('mode_basic'),
                label: 'Basic',
                selected: !isScientific,
                onTap: () => onModeChanged(CalculatorMode.basic),
              ),
              const SizedBox(width: 4),
              _ModeChip(
                key: const Key('mode_scientific'),
                label: 'Scientific',
                selected: isScientific,
                onTap: () => onModeChanged(CalculatorMode.scientific),
              ),
            ],
          ),
        ),
        if (isScientific)
          Material(
            color: const Color(0xFF161B22),
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              key: const Key('angle_unit_toggle'),
              onTap: onToggleAngleUnit,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF262C36)),
                ),
                child: Text(
                  isDegrees ? 'DEG' : 'RAD',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFFF9F0A),
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ModeChip extends StatelessWidget {
  const _ModeChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFF9F0A) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected
                ? const Color(0xFF0E1117)
                : const Color(0xFF8B949E),
          ),
        ),
      ),
    );
  }
}

class _DisplayPanel extends StatelessWidget {
  const _DisplayPanel({
    required this.expression,
    required this.display,
    required this.hasError,
    required this.isScientific,
    required this.isDegrees,
    required this.openParenCount,
  });

  final String expression;
  final String display;
  final bool hasError;
  final bool isScientific;
  final bool isDegrees;
  final int openParenCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: 20,
        vertical: isScientific ? 14 : 20,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFF262C36),
          width: 1,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            children: [
              if (isScientific && openParenCount > 0)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFF212834),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '($openParenCount',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF9ECBFF),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              const SizedBox(width: 8),
              Expanded(
                child: SizedBox(
                  height: 26,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        expression,
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: isScientific ? 17 : 20,
                          color: const Color(0xFF8B949E),
                          fontWeight: FontWeight.w400,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                display,
                key: const Key('calculator_display'),
                maxLines: 1,
                style: TextStyle(
                  fontSize: isScientific ? 54 : 64,
                  fontWeight: FontWeight.w500,
                  color: hasError
                      ? const Color(0xFFFF6B6B)
                      : const Color(0xFFF0F6FC),
                  letterSpacing: -1.0,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ButtonGrid extends StatelessWidget {
  const _ButtonGrid({
    required this.rows,
    required this.isScientific,
    required this.activeOperator,
    required this.operators,
    required this.utilities,
    required this.scientificButtons,
    required this.onPressed,
  });

  final List<List<String>> rows;
  final bool isScientific;
  final String? activeOperator;
  final Set<String> operators;
  final Set<String> utilities;
  final Set<String> scientificButtons;
  final ValueChanged<String> onPressed;

  @override
  Widget build(BuildContext context) {
    final gap = isScientific ? 8.0 : 12.0;

    return Column(
      children: [
        for (var r = 0; r < rows.length; r++) ...[
          if (r > 0) SizedBox(height: gap),
          Expanded(
            child: Row(
              children: [
                for (var c = 0; c < rows[r].length; c++) ...[
                  if (c > 0) SizedBox(width: gap),
                  Expanded(
                    flex: (isScientific && rows[r][c] == '=') ? 2 : 1,
                    child: _CalculatorButton(
                      label: rows[r][c],
                      isCompact: isScientific,
                      isOperator: operators.contains(rows[r][c]),
                      isActiveOperator: activeOperator == rows[r][c] ||
                          (activeOperator == '^' && rows[r][c] == 'xʸ'),
                      isUtility: utilities.contains(rows[r][c]),
                      isScientificFn: scientificButtons.contains(rows[r][c]),
                      isEquals: rows[r][c] == '=',
                      onPressed: () => onPressed(rows[r][c]),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _CalculatorButton extends StatelessWidget {
  const _CalculatorButton({
    required this.label,
    required this.isCompact,
    required this.isOperator,
    required this.isActiveOperator,
    required this.isUtility,
    required this.isScientificFn,
    required this.isEquals,
    required this.onPressed,
  });

  final String label;
  final bool isCompact;
  final bool isOperator;
  final bool isActiveOperator;
  final bool isUtility;
  final bool isScientificFn;
  final bool isEquals;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final Color backgroundColor;
    final Color foregroundColor;

    if (isActiveOperator) {
      backgroundColor = const Color(0xFFF0F6FC);
      foregroundColor = const Color(0xFFFF9F0A);
    } else if (isOperator || isEquals) {
      backgroundColor = const Color(0xFFFF9F0A);
      foregroundColor = const Color(0xFF0E1117);
    } else if (isUtility) {
      backgroundColor = const Color(0xFF2D333B);
      foregroundColor =
          label == 'C' ? const Color(0xFFFF7B72) : const Color(0xFFD0D7DE);
    } else if (isScientificFn) {
      backgroundColor = const Color(0xFF171D26);
      foregroundColor = const Color(0xFF9ECBFF);
    } else {
      backgroundColor = const Color(0xFF1E242D);
      foregroundColor = const Color(0xFFF0F6FC);
    }

    final double fontSize;
    if (isOperator || isEquals) {
      fontSize = isCompact ? 24 : 28;
    } else if (isScientificFn) {
      fontSize = label.length > 1 ? 16 : 20;
    } else {
      fontSize = isCompact ? 20 : 24;
    }

    return SizedBox.expand(
      child: Material(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(isCompact ? 16 : 20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: Key('calc_btn_$label'),
          onTap: onPressed,
          splashColor: Colors.white.withValues(alpha: 0.14),
          highlightColor: Colors.white.withValues(alpha: 0.08),
          child: Center(
            child: label == '⌫'
                ? Icon(
                    Icons.backspace_outlined,
                    color: foregroundColor,
                    size: isCompact ? 21 : 24,
                  )
                : Text(
                    label,
                    style: TextStyle(
                      fontSize: fontSize,
                      fontWeight: FontWeight.w500,
                      color: foregroundColor,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
