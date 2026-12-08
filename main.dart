import 'package:material_ui/material_ui.dart';
import 'package:math_expressions/math_expressions.dart';

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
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
  String userInput = "";
  String result = "0";

  // القائمة المحدثة بالأشكال الجديدة: ÷ و x والأقواس
  final List<String> buttons = [
    'C',
    'DEL',
    '(',
    ')',
    '7',
    '8',
    '9',
    '÷',
    '4',
    '5',
    '6',
    'x',
    '1',
    '2',
    '3',
    '-',
    '0',
    '.',
    '=',
    '+',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Column(
        children: [
          // شاشة العرض (المدخلات والنتيجة)
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(30),
              alignment: Alignment.bottomRight,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    userInput,
                    style: const TextStyle(fontSize: 35, color: Colors.white70),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    result,
                    style: const TextStyle(
                        fontSize: 50,
                        fontWeight: FontWeight.bold,
                        color: Colors.greenAccent),
                  ),
                ],
              ),
            ),
          ),
          // لوحة الأزرار
          Expanded(
            flex: 2,
            child: GridView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: buttons.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                childAspectRatio: 1.1,
              ),
              itemBuilder: (context, index) {
                return MyButton(
                  buttonText: buttons[index],
                  onTap: () => onTapped(buttons[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void onTapped(String btn) {
    setState(() {
      if (btn == "C") {
        userInput = "";
        result = "0";
      } else if (btn == "DEL") {
        if (userInput.isNotEmpty) {
          userInput = userInput.substring(0, userInput.length - 1);
        }
      } else if (btn == "=") {
        calculateResult();
      } else {
        userInput += btn;
      }
    });
  }

  void calculateResult() {
    if (userInput.isEmpty) return;
    try {
      // أهم خطوة: تحويل الأشكال الجمالية لرموز رياضية بيفهمها المبرمج
      String finalInput = userInput.replaceAll('÷', '/').replaceAll('x', '*');

      ShuntingYardParser p = ShuntingYardParser();
      Expression exp = p.parse(finalInput);
      ContextModel cm = ContextModel();
      double eval = exp.evaluate(EvaluationType.REAL, cm);

      setState(() {
        // لو الرقم صحيح شيل الفاصلة (مثلاً 5.0 خليها 5)
        if (eval == eval.toInt()) {
          result = eval.toInt().toString();
        } else {
          result = eval.toString();
        }
      });
    } catch (e) {
      setState(() {
        result = "خطأ";
      });
    }
  }
}

class MyButton extends StatelessWidget {
  final String buttonText;
  final VoidCallback onTap;

  const MyButton({super.key, required this.buttonText, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isOperator(buttonText)
              ? Colors.orangeAccent
              : (buttonText == 'C' || buttonText == 'DEL'
                  ? Colors.redAccent
                  : Colors.grey[900]),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Center(
          child: Text(
            buttonText,
            style: const TextStyle(
                color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  bool isOperator(String x) {
    if (x == '÷' ||
        x == 'x' ||
        x == '-' ||
        x == '+' ||
        x == '=' ||
        x == '(' ||
        x == ')') {
      return true;
    }
    return false;
  }
}
