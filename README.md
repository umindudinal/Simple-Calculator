# Simple Calculator

A modern dark-theme Flutter calculator application with a live toggle between **Basic** and **Scientific** modes.

## Features

- **Modern Dark Theme**: Clean charcoal-slate UI (`#0E1117` / `#161B22`) with amber operator accents (`#FF9F0A`) and responsive layout for mobile, web, and desktop.
- **Basic & Scientific Mode Switcher**: Switch seamlessly between **Basic** and **Scientific** keypads without losing your current value.
- **Basic Operations**:
  - Addition (`+`), subtraction (`-`), multiplication (`×`), division (`÷`)
  - Percentage (`%`), sign toggle (`±`), backspace (`⌫`), and clear (`C`)
  - Repeated `=` evaluation and floating-point precision cleanup
- **Scientific Operations**:
  - Trigonometry (`sin`, `cos`, `tan`) with **DEG / RAD** angle-unit toggle
  - Logarithms (`log`, `ln`), powers (`x²`, `xʸ`), square root (`√`), reciprocal (`1/x`), and factorial (`n!`)
  - Constants (`π`, `e`) and nested parentheses (`(`, `)`)
- **Keyboard Support (Web & Desktop)**:
  - `0-9`, `.`, `+`, `-`, `*` (`×`), `/` (`÷`), `^` (`xʸ`), `(`, `)`, `%`
  - `Enter` / `=` to evaluate, `Backspace` to delete, `Esc` / `Delete` to clear

## Project Structure

- `lib/main.dart` — App theme, `Basic | Scientific` switcher, responsive display, keypad UI, and keyboard input handling
- `lib/calculator_logic.dart` — Pure Dart calculator state machine for basic and scientific operations
- `test/calculator_logic_test.dart` — Unit tests for arithmetic, scientific functions, parentheses, and error handling
- `test/widget_test.dart` — Widget tests for UI calculations and mode switching

## Getting Started

```bash
flutter pub get
flutter run
```

## Verification

```bash
flutter analyze
flutter test
```
