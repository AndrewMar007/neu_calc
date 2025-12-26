import 'package:flutter/material.dart';
import 'package:flutter_application_2/view/provider/calc_provider.dart';
import 'package:flutter_application_2/view/widgets/neumoprh_button.dart';
import 'package:flutter_application_2/view/widgets/neumorph_wrapper.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:hidden_drawer_menu/controllers/simple_hidden_drawer_controller.dart';
import 'package:provider/provider.dart';

class CalcPage extends StatefulWidget {
  const CalcPage({super.key});

  @override
  State<CalcPage> createState() => _CalcPageState();
}

class _CalcPageState extends State<CalcPage> {
  final FixedExtentScrollController _wheelController =
      FixedExtentScrollController();
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CalculatorProvider>().loadHistory();
    });
  }

  @override
  void dispose() {
    _wheelController.dispose();
    super.dispose();
  }

  // =========================
  // ✅ PRETTY HISTORY HELPERS
  // =========================
  String prettyHistoryExpression(String raw) {
    var s = raw.trim();

    s = s.replaceAll('*', '×').replaceAll('/', '÷');

    s = s.replaceAllMapped(
      RegExp(r'\blog10\(([^()]*)\)'),
      (m) => 'log₁₀(${m[1]})',
    );

    s = s.replaceAllMapped(RegExp(r'\bln\(([^()]*)\)'), (m) => 'ln(${m[1]})');

    s = s.replaceAllMapped(
      RegExp(r'\bexp\(([^()]*)\)'),
      (m) => 'e${_toSuperscript(m[1] ?? "")}',
    );

    // root_n(x) -> ⁿ√(x)   (root_3(8))
    s = s.replaceAllMapped(RegExp(r'\broot_([^\(]+)\(([^()]*)\)'), (m) {
      final n = (m[1] ?? '').trim();
      final x = (m[2] ?? '').trim();
      return '${_toSuperscript(n)}√($x)';
    });

    // log_base(y) -> log₍base₎(y)
    s = s.replaceAllMapped(RegExp(r'\blog_([^\(]+)\(([^()]*)\)'), (m) {
      final base = (m[1] ?? '').trim();
      final y = (m[2] ?? '').trim();
      return 'log${_toSubscript(base)}($y)';
    });

    s = s.replaceAllMapped(RegExp(r'\bsqrt\(([^()]*)\)'), (m) => '√(${m[1]})');
    s = s.replaceAllMapped(RegExp(r'\bcbrt\(([^()]*)\)'), (m) => '∛(${m[1]})');
    s = s.replaceAllMapped(RegExp(r'\binv\(([^()]*)\)'), (m) => '1/(${m[1]})');
    s = s.replaceAllMapped(RegExp(r'\babs\(([^()]*)\)'), (m) => '|${m[1]}|');
    s = s.replaceAllMapped(RegExp(r'\bsq\(([^()]*)\)'), (m) => '${m[1]}²');
    s = s.replaceAllMapped(RegExp(r'\bcube\(([^()]*)\)'), (m) => '${m[1]}³');
    s = s.replaceAllMapped(RegExp(r'\bfact\(([^()]*)\)'), (m) => '${m[1]}!');

    s = s.replaceAll("pi", "π");

    return s;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 211, 224, 255),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final maxW = constraints.maxWidth;
            final maxH = constraints.maxHeight;

            final paddingH = (maxW * 0.04).clamp(12.0, 20.0);
            final gap = (maxH * 0.015).clamp(8.0, 16.0);
            final displayH = (maxH * 0.09).clamp(56.0, 86.0);
            final historyH = (maxH * 0.16).clamp(90.0, 140.0);

            final deleteW = (maxW * 0.18).clamp(56.0, 84.0);
            final scale = (constraints.maxWidth / 390).clamp(0.85, 1.2);

            return Padding(
              padding: EdgeInsets.symmetric(horizontal: paddingH),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 6),
                  Stack(
                    alignment: AlignmentGeometry.center,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: GestureDetector(
                          child: Icon(
                            Icons.menu,
                            color: Colors.black,
                            size: 26 * scale,
                          ),
                          onTap: () {
                            SimpleHiddenDrawerController.of(context).toggle();
                          },
                        ),
                      ),
                      Text(
                        "NeuCalc",
                        style: TextStyle(
                          fontFamily: "Meow",
                          fontSize: 20 * scale,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: gap),

                  Consumer<CalculatorProvider>(
                    builder: (context, value, _) {
                      return NeumorphWrapper(
                        height: displayH,
                        width: double.infinity,
                        child: Center(
                          child: Padding(
                            padding: EdgeInsets.only(left: paddingH),
                            child: SizedBox(
                              height: displayH,
                              width: double.infinity,
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  value.display,
                                  style: const TextStyle(
                                    fontFamily: 'Meow',
                                    fontSize: 20,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  SizedBox(height: gap * 2),

                  // History + actions
                  Padding(
                    padding: EdgeInsets.only(left: paddingH),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            'History',
                            style: TextStyle(
                              fontFamily: "Meow",
                              fontSize: 15 * scale,
                            ),
                          ),
                          SizedBox(width: maxW * 0.29),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              InkWell(
                                child: SizedBox(
                                  height: maxH * 0.045,
                                  width: maxW * 0.1,
                                  child: Icon(
                                    Icons.delete_outline,
                                    size: 20 * scale,
                                  ),
                                ),
                                onTap: () => context
                                    .read<CalculatorProvider>()
                                    .clearHistory(),
                              ),
                              SizedBox(width: gap / 2),
                              InkWell(
                                child: SizedBox(
                                  height: maxH * 0.045,
                                  width: maxW * 0.1,
                                  child: Icon(
                                    Icons.backspace_sharp,
                                    color: Colors.black,
                                    size: 20 * scale,
                                  ),
                                ),
                                onTap: () => context
                                    .read<CalculatorProvider>()
                                    .deleteLastHistoryItem(),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: gap / 5),

                  SizedBox(
                    height: historyH,
                    child: Row(
                      children: [
                        Expanded(
                          child: NeumorphWrapper(
                            height: historyH,
                            width: double.infinity,
                            child: Consumer<CalculatorProvider>(
                              builder: (context, calc, _) {
                                if (calc.history.isEmpty) {
                                  return Center(
                                    child: Text(
                                      "History is empty",
                                      style: TextStyle(
                                        fontFamily: 'Meow',
                                        fontSize: 17 * scale,
                                      ),
                                    ),
                                  );
                                }

                                final itemExtent = (historyH * 0.45).clamp(
                                  44.0,
                                  60.0,
                                );

                                return ListWheelScrollView.useDelegate(
                                  controller: _wheelController,
                                  physics: const FixedExtentScrollPhysics(),
                                  itemExtent: itemExtent,
                                  diameterRatio: 2.2,
                                  perspective: 0.0025,
                                  squeeze: 1.05,
                                  useMagnifier: false,
                                  magnification: 1.18,
                                  onSelectedItemChanged: (index) {
                                    setState(() => _selectedIndex = index);
                                  },
                                  childDelegate: ListWheelChildBuilderDelegate(
                                    childCount: calc.history.length,
                                    builder: (context, index) {
                                      final h = calc.history[index];
                                      final isSelected =
                                          index == _selectedIndex;

                                      final prettyExpr =
                                          prettyHistoryExpression(h.expression);

                                      return Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                        ),
                                        child: GestureDetector(
                                          onTap: () => calc.applyHistoryItem(h),
                                          child: AnimatedOpacity(
                                            duration: const Duration(
                                              milliseconds: 220,
                                            ),
                                            curve: Curves.easeOut,
                                            opacity: isSelected ? 1.0 : 0.6,
                                            child: AnimatedScale(
                                              duration: const Duration(
                                                milliseconds: 220,
                                              ),
                                              curve: Curves.easeOut,
                                              scale: isSelected ? 1.05 : 0.92,
                                              child: Center(
                                                child: FittedBox(
                                                  fit: BoxFit.scaleDown,
                                                  child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: [
                                                      Text(
                                                        prettyExpr,
                                                        maxLines: 1,
                                                        style: TextStyle(
                                                          fontSize: isSelected
                                                              ? 18
                                                              : 14,
                                                          fontWeight: isSelected
                                                              ? FontWeight.w600
                                                              : FontWeight.w400,
                                                        ),
                                                      ),
                                                      const SizedBox(width: 8),
                                                      const Text("="),
                                                      const SizedBox(width: 8),
                                                      Text(
                                                        h.result,
                                                        style: TextStyle(
                                                          fontSize: isSelected
                                                              ? 15
                                                              : 13,
                                                          color:
                                                              const Color.fromARGB(
                                                                255,
                                                                88,
                                                                88,
                                                                88,
                                                              ),
                                                          fontWeight: isSelected
                                                              ? FontWeight.w600
                                                              : FontWeight.w400,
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
                                    },
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        SizedBox(
                          width: deleteW,
                          child: NeumoprhButton(
                            widget: Icon(
                              Icons.backspace_outlined,
                              size: 22 * scale,
                            ),
                            onPressed: () =>
                                context.read<CalculatorProvider>().deleteLast(),
                            height: historyH,
                            width: deleteW,
                            backgroundColor: const Color.fromARGB(
                              255,
                              113,
                              132,
                              176,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: gap),

                  Expanded(child: CalculatorKeyboard(scale: scale)),
                  const SizedBox(height: 6),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

// =========================================================
// ✅ KEYBOARD
// =========================================================

class CalculatorKeyboard extends StatefulWidget {
  final double scale;
  const CalculatorKeyboard({super.key, required this.scale});

  @override
  State<CalculatorKeyboard> createState() => _CalculatorKeyboardState();
}

class _CalculatorKeyboardState extends State<CalculatorKeyboard>
    with TickerProviderStateMixin {
  bool _sci = false;

  static const _baseItems = [
    "AC",
    "+/_",
    "%",
    "/",
    "7",
    "8",
    "9",
    "X",
    "4",
    "5",
    "6",
    "-",
    "1",
    "2",
    "3",
    "+",
    "SCI",
    "0",
    ",",
    "=",
  ];

  static const _sciItems = [
    "DEG/RAD",
    "INV", // ✅ NEW
    "sin",
    "cos",
    "tan",
    "cot",
    "π",
    "e",
    "x^y",
    "x^2",
    "x^3",
    "e^x",
    "ln",
    "log10",
    "√",
    "∛",
    "!",
    "|x|",
    "1/x",
    "(",
    ")",
    "mod",
    "logx(y)",
    "n√",
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth;
        final h = c.maxHeight;

        const sciCols = 5;
        const spacing = 10.0;

        final sciCount = _sciItems.length;
        final sciRows = (sciCount / sciCols).ceil();

        final sciItemSize = ((w - spacing * (sciCols - 1)) / sciCols).clamp(
          32.0,
          60.0,
        );

        final sciPanelH = _sci
            ? (sciRows * sciItemSize + (sciRows - 1) * spacing + 12).clamp(
                0.0,
                h * 0.42,
              )
            : 0.0;

        final availableForBase = (h - sciPanelH).clamp(0.0, h);
        final ratio = (w / availableForBase);

        final baseAspect = _sci
            ? (ratio < 0.95 ? 1.00 : 1.9)
            : (ratio < 0.95 ? 1.01 : 1.35);

        return Column(
          children: [
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              child: SizedBox(
                height: sciPanelH,
                child: _sci
                    ? _SciGrid(
                        items: _sciItems,
                        spacing: spacing,
                        keyWidget: (label) => _keyWidget(label),
                        onTap: (label) => _onSciPressed(context, label),
                      )
                    : const SizedBox.shrink(),
              ),
            ),
            Expanded(
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.only(top: 4),
                itemCount: _baseItems.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: spacing,
                  crossAxisSpacing: spacing,
                  childAspectRatio: baseAspect,
                ),
                itemBuilder: (context, i) {
                  final label = _baseItems[i];
                  return NeumoprhButton(
                    widget: _keyWidget(label),
                    onPressed: () => _onBasePressed(context, label),
                    height: double.infinity,
                    width: double.infinity,
                    backgroundColor: const Color.fromARGB(255, 113, 132, 176),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _keyWidget(String label) {
    final s = 16.0 * widget.scale;
    final textSize = 14.0;
    TextStyle sciText(double fs) => TextStyle(
      fontSize: fs * widget.scale,
      fontFamily: "Meow",
      fontWeight: FontWeight.w800,
    );

    switch (label) {
      case "/":
        return FaIcon(FontAwesomeIcons.divide, size: s);
      case "X":
        return FaIcon(FontAwesomeIcons.xmark, size: s);
      case "-":
        return FaIcon(FontAwesomeIcons.minus, size: s);
      case "+":
        return FaIcon(FontAwesomeIcons.plus, size: s);
      case "=":
        return FaIcon(FontAwesomeIcons.equals, size: s);
      case "%":
        return FaIcon(FontAwesomeIcons.percent, size: s);
      case "+/_":
        return FaIcon(FontAwesomeIcons.plusMinus, size: s);

      case "AC":
        return Text(
          "AC",
          style: TextStyle(
            fontSize: 16 * widget.scale,
            fontWeight: FontWeight.w800,
          ),
        );
      case ",":
        return Text(
          ",",
          style: TextStyle(
            fontSize: 24 * widget.scale,
            fontWeight: FontWeight.w900,
          ),
        );
      case "SCI":
        return Text(
          "SCI",
          style: TextStyle(
            fontSize: 16 * widget.scale,
            fontWeight: FontWeight.w900,
          ),
        );

      case "DEG/RAD":
        return Consumer<CalculatorProvider>(
          builder: (_, calc, _) =>
              Text(calc.isDeg ? "DEG" : "RAD", style: sciText(14)),
        );

      case "INV":
        return Consumer<CalculatorProvider>(
          builder: (_, calc, _) =>
              Text(calc.isInvTrig ? "INV✓" : "INV", style: sciText(14)),
        );

      case "sin":
      case "cos":
      case "tan":
      case "cot":
        return Consumer<CalculatorProvider>(
          builder: (_, calc, __) {
            if (!calc.isInvTrig) return Text(label, style: sciText(textSize));
            switch (label) {
              case "sin":
                return Text("arcsin", style: sciText(12));
              case "cos":
                return Text("arccos", style: sciText(12));
              case "tan":
                return Text("arctan", style: sciText(12));
              case "cot":
                return Text("arccot", style: sciText(12));
              default:
                return Text(label, style: sciText(textSize));
            }
          },
        );

      case "log10":
        return Text(
          "log₁₀",
          style: TextStyle(
            fontFamily: "Meow",
            fontSize: textSize * widget.scale,
            fontWeight: FontWeight.w800,
          ),
        );

      case "ln":
        return Text("ln", style: sciText(textSize));

      case "x^y":
        return Text(
          "xʸ",
          style: TextStyle(
            fontSize: 16 * widget.scale,
            fontFamily: "Meow",
            fontWeight: FontWeight.w800,
          ),
        );

      case "x^2":
        return Text("x²", style: sciText(textSize));

      case "x^3":
        return Text("x³", style: sciText(textSize));

      case "e^x":
        return Text(
          "eˣ",
          style: TextStyle(
            fontSize: 16 * widget.scale,
            fontFamily: "Meow",
            fontWeight: FontWeight.w800,
          ),
        );

      case "√":
      case "∛":
      case "!":
      case "|x|":
      case "1/x":
      case "mod":
      case "(":
      case ")":
        return Text(label, style: sciText(14));

      case "n√":
        return Text(
          "ⁿ√",
          style: TextStyle(
            fontSize: 16 * widget.scale,
            fontFamily: "Meow",
            fontWeight: FontWeight.w800,
          ),
        );

      case "π":
      case "e":
        return Text(label, style: sciText(16));

      case "logx(y)":
        return Text(
          "logₓ(y)",
          style: TextStyle(
            fontFamily: "Meow",
            fontSize: 12 * widget.scale,
            fontWeight: FontWeight.w800,
          ),
        );

      default:
        return Text(
          label,
          style: TextStyle(fontSize: 22 * widget.scale, fontFamily: "Meow"),
        );
    }
  }

  void _onBasePressed(BuildContext context, String label) {
    final calc = context.read<CalculatorProvider>();

    // ✅ Якщо ми вводимо аргумент функції (arcsin(1/2), sin(pi/6), root_n(x), log_x(y))
    // тоді / X + - — це частина виразу, а не бінарна операція
    if (calc.isEnteringExpression) {
      switch (label) {
        case "/":
          calc.insertExprOperator('/');
          return;
        case "X":
          calc.insertExprOperator('*');
          return;
        case "+":
          calc.insertExprOperator('+');
          return;
        case "-":
          calc.insertExprOperator('-');
          return;
      }
    }

    switch (label) {
      case "SCI":
        setState(() => _sci = !_sci);
        return;
      case "AC":
        calc.clear();
        return;
      case "+/_":
        calc.toggleSign();
        return;
      case "%":
        calc.setOperation(MathematicsFunctions.percent);
        return;
      case "/":
        calc.setOperation(MathematicsFunctions.divide);
        return;
      case "X":
        calc.setOperation(MathematicsFunctions.multiply);
        return;
      case "-":
        calc.setOperation(MathematicsFunctions.subtract);
        return;
      case "+":
        calc.setOperation(MathematicsFunctions.add);
        return;
      case ",":
        calc.addDot();
        return;
      case "=":
        calc.equals();
        return;
      default:
        calc.inputDigit(label);
        return;
    }
  }

  void _onSciPressed(BuildContext context, String label) async {
    final calc = context.read<CalculatorProvider>();

    switch (label) {
      case "DEG/RAD":
        calc.toggleDegRad();
        return;

      case "INV":
        calc.toggleInvTrig();
        return;

      case "sin":
        calc.startUnaryInput(calc.isInvTrig ? PendingUnary.arcsin : PendingUnary.sin);
        return;
      case "cos":
        calc.startUnaryInput(calc.isInvTrig ? PendingUnary.arccos : PendingUnary.cos);
        return;
      case "tan":
        calc.startUnaryInput(calc.isInvTrig ? PendingUnary.arctan : PendingUnary.tan);
        return;
      case "cot":
        calc.startUnaryInput(calc.isInvTrig ? PendingUnary.arccot : PendingUnary.cot);
        return;

      case "π":
        calc.insertPi();
        return;
      case "e":
        calc.insertE();
        return;

      case "x^y":
        calc.setOperation(MathematicsFunctions.power);
        return;

      case "x^2":
        await calc.square();
        return;
      case "x^3":
        await calc.cube();
        return;

      case "ln":
        calc.startUnaryInput(PendingUnary.ln);
        return;
      case "log10":
        calc.startUnaryInput(PendingUnary.log10);
        return;
      case "e^x":
        calc.startUnaryInput(PendingUnary.exp);
        return;

      case "√":
        await calc.sqrt();
        return;
      case "∛":
        await calc.cbrt();
        return;
      case "!":
        await calc.factorial();
        return;
      case "|x|":
        await calc.abs();
        return;
      case "1/x":
        await calc.reciprocal();
        return;

      case "(":
        calc.insertLParen();
        return;
      case ")":
        calc.insertRParen();
        return;

      case "mod":
        calc.setOperation(MathematicsFunctions.mod);
        return;

      case "logx(y)":
        calc.startLogBaseY();
        return;
      case "n√":
        calc.startNthRoot();
        return;
    }
  }
}

class _SciGrid extends StatelessWidget {
  final List<String> items;
  final double spacing;
  final void Function(String label) onTap;
  final Widget Function(String label) keyWidget;

  const _SciGrid({
    required this.items,
    required this.spacing,
    required this.onTap,
    required this.keyWidget,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.only(top: 6, bottom: 6),
      itemCount: items.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 6,
        mainAxisSpacing: spacing,
        crossAxisSpacing: spacing,
        childAspectRatio: 1.4,
      ),
      itemBuilder: (context, i) {
        final label = items[i];
        return NeumoprhButton(
          widget: keyWidget(label),
          onPressed: () => onTap(label),
          height: double.infinity,
          width: double.infinity,
          backgroundColor: const Color.fromARGB(255, 113, 132, 176),
        );
      },
    );
  }
}
