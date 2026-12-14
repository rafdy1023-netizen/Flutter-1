import 'package:material_ui/material_ui.dart';

void main() => runApp(const CalculatorApp());

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const CalculatorPage(),
    );
  }
}

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  static const _ops = {'÷', '×', '-', '+'};

  String _display = '0';
  double? _first;
  String? _op;
  bool _fresh = false; // next digit starts a new number

  double _compute(double a, double b, String op) {
    switch (op) {
      case '+':
        return a + b;
      case '-':
        return a - b;
      case '×':
        return a * b;
      default:
        return a / b;
    }
  }

  String _format(double v) {
    if (v.isNaN || v.isInfinite) return 'Error';
    return v == v.truncateToDouble() ? v.toInt().toString() : v.toString();
  }

  void _onPress(String label) {
    setState(() {
      if (label == 'C') {
        _display = '0';
        _first = null;
        _op = null;
        _fresh = false;
      } else if (_display == 'Error' && label != 'C') {
        // any key after an error resets the calculator
        _display = '0';
        _first = null;
        _op = null;
        _fresh = false;
        if (!_ops.contains(label) && label != '=' && label != '⌫') {
          _onPressInput(label);
        }
      } else {
        _onPressInput(label);
      }
    });
  }

  void _onPressInput(String label) {
    if (label == '⌫') {
      if (_fresh) return;
      _display =
          _display.length > 1 ? _display.substring(0, _display.length - 1) : '0';
    } else if (label == '.') {
      if (_fresh) {
        _display = '0.';
        _fresh = false;
      } else if (!_display.contains('.')) {
        _display += '.';
      }
    } else if (_ops.contains(label)) {
      final current = double.tryParse(_display) ?? 0;
      if (_op != null && _first != null && !_fresh) {
        _display = _format(_compute(_first!, current, _op!));
        _first = double.tryParse(_display);
      } else {
        _first = current;
      }
      _op = label;
      _fresh = true;
    } else if (label == '=') {
      if (_op != null && _first != null) {
        final current = double.tryParse(_display) ?? 0;
        _display = _format(_compute(_first!, current, _op!));
        _first = null;
        _op = null;
        _fresh = true;
      }
    } else {
      // digit
      if (_display == '0' || _fresh) {
        _display = label;
        _fresh = false;
      } else {
        _display += label;
      }
    }
  }

  Widget _button(String label, {int flex = 1}) {
    final scheme = Theme.of(context).colorScheme;
    final isOp = _ops.contains(label) || label == '=';
    final isClear = label == 'C' || label == '⌫';
    final bg = isOp
        ? scheme.primary
        : isClear
            ? scheme.tertiaryContainer
            : scheme.surfaceContainerHighest;
    final fg = isOp
        ? scheme.onPrimary
        : isClear
            ? scheme.onTertiaryContainer
            : scheme.onSurface;

    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: SizedBox(
          height: 72,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: bg,
              foregroundColor: fg,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            onPressed: () => _onPress(label),
            child: Text(label, style: const TextStyle(fontSize: 26)),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const rows = [
      ['C', '⌫', '÷', '×'],
      ['7', '8', '9', '-'],
      ['4', '5', '6', '+'],
      ['1', '2', '3', '='],
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Flutter Calculator')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Container(
                alignment: Alignment.bottomRight,
                padding: const EdgeInsets.all(24),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _display,
                    style: const TextStyle(
                        fontSize: 72, fontWeight: FontWeight.w300),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
              child: Column(
                children: [
                  for (final row in rows)
                    Row(children: [for (final l in row) _button(l)]),
                  Row(children: [_button('0', flex: 2), _button('.', flex: 2)]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
