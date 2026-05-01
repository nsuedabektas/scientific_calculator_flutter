import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';

void main() {
  runApp(const ScientificCalculatorApp());
}

class ScientificCalculatorApp extends StatelessWidget {
  const ScientificCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Scientific Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Inter',
        primarySwatch: Colors.green,
        scaffoldBackgroundColor: const Color(0xFFE8F5E9),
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
  String userInput = '';
  String result = '0';

  final Color bgColor = const Color(0xFFE8F5E9);
  final Color numColor = const Color(0xFFC8E6C9);
  final Color funcColor = const Color(0xFFBBDEFB);
  final Color opColor = const Color(0xFFFFCC80);
  final Color delColor = const Color(0xFFFFCDD2);
  final Color equalColor = const Color(0xFFA5D6A7);
  final Color textColor = const Color(0xFF1B5E20);

  void buttonPressed(String text) {
    setState(() {
      if (text == 'C') {
        userInput = '';
        result = '0';
      } else if (text == 'DEL') {
        if (userInput.isNotEmpty) {
          userInput = userInput.substring(0, userInput.length - 1);
        }
      } else if (text == '=') {
        calculateResult();
      } else if (text == '+' || text == '-' || text == 'x' || text == '÷' || text == '^') {
        if (userInput.isNotEmpty) {
          String lastChar = userInput[userInput.length - 1];
          // If the last character is already an operator, just replace it
          if (lastChar == '+' || lastChar == '-' || lastChar == 'x' || lastChar == '÷' || lastChar == '^') {
            userInput = userInput.substring(0, userInput.length - 1) + text;
          } else {
            // Count parentheses to safely perform sequential/chain evaluation
            int openParens = userInput.split('(').length - 1;
            int closeParens = userInput.split(')').length - 1;
            
            if (openParens == closeParens) {
              calculateResult();
              if (result != 'Hata') {
                userInput = result + text;
              } else {
                userInput += text;
              }
            } else {
              userInput += text;
            }
          }
        } else if (text == '-') {
          // Allow starting with negative number
          userInput += text;
        }
      } else {
        userInput += text;
      }
    });
  }

  void calculateResult() {
    if (userInput.isEmpty) return;

    String finalInput = userInput;
    finalInput = finalInput.replaceAll('x', '*');
    finalInput = finalInput.replaceAll('÷', '/');
    finalInput = finalInput.replaceAll('log(', 'ln(');

    // Auto-close missing parentheses gracefully
    int openParens = finalInput.split('(').length - 1;
    int closeParens = finalInput.split(')').length - 1;
    for (int i = 0; i < openParens - closeParens; i++) {
      finalInput += ')';
    }

    try {
      Parser p = Parser();
      Expression exp = p.parse(finalInput);
      ContextModel cm = ContextModel();
      double eval = exp.evaluate(EvaluationType.REAL, cm);

      setState(() {
        if (eval.isInfinite || eval.isNaN) {
          result = 'Hata';
        } else {
          String res = eval.toString();
          if (res.endsWith('.0')) {
            res = res.substring(0, res.length - 2);
          }
          result = res;
        }
      });
    } catch (e) {
      setState(() {
        result = 'Hata';
      });
    }
  }

  Widget buildButton(String text, Color color, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            enableFeedback: false,
            backgroundColor: color,
            foregroundColor: textColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.0),
            ),
            padding: EdgeInsets.zero,
            elevation: 2,
            shadowColor: Colors.black12,
          ),
          onPressed: () => buttonPressed(text),
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.0,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Display Screen Section
            Expanded(
              flex: 3,
              child: Container(
                padding: const EdgeInsets.all(24.0),
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Color(0xFFF1F8E9),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      offset: Offset(0, 4),
                      blurRadius: 10.0,
                    ),
                  ],
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(32.0),
                    bottomRight: Radius.circular(32.0),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      width: double.infinity,
                      alignment: Alignment.centerRight,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          userInput,
                          textAlign: TextAlign.right,
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: 28,
                            color: textColor.withOpacity(0.6),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      alignment: Alignment.centerRight,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          result,
                          textAlign: TextAlign.right,
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: 56,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Keypad Section
            Expanded(
              flex: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                child: Column(
                  children: [
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          buildButton('sin(', funcColor),
                          buildButton('cos(', funcColor),
                          buildButton('tan(', funcColor),
                          buildButton('log(', funcColor),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          buildButton('sqrt(', funcColor),
                          buildButton('^', funcColor),
                          buildButton('(', funcColor),
                          buildButton(')', funcColor),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          buildButton('7', numColor),
                          buildButton('8', numColor),
                          buildButton('9', numColor),
                          buildButton('÷', opColor),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          buildButton('4', numColor),
                          buildButton('5', numColor),
                          buildButton('6', numColor),
                          buildButton('x', opColor),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          buildButton('1', numColor),
                          buildButton('2', numColor),
                          buildButton('3', numColor),
                          buildButton('-', opColor),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          buildButton('0', numColor),
                          buildButton('.', numColor),
                          buildButton('DEL', delColor),
                          buildButton('+', opColor),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          buildButton('C', delColor, flex: 2),
                          buildButton('=', equalColor, flex: 2),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
