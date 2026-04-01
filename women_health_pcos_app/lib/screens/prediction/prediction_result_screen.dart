import 'package:flutter/material.dart';
import 'dart:math';

class PredictionResultScreen extends StatelessWidget {
  final Map<String, dynamic> data;

  const PredictionResultScreen({super.key, required this.data});

  double get riskScore {
    if (data["risk"] != null) return data["risk"] * 100;
    if (data["probability"] != null) return data["probability"] * 100;
    return 0;
  }

  String get riskLabel {
    if (riskScore < 30) return "Low Risk";
    if (riskScore < 70) return "Moderate Risk";
    return "High Risk";
  }

  String get explanation =>
      data['message'] ?? "No strong PCOS indicators detected.";

  Color getRiskColor() {
    if (riskScore < 30) return Colors.green;
    if (riskScore < 70) return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    final color = getRiskColor();

    return Scaffold(
      backgroundColor: Colors.white,

      // 🔥 FIXED APPBAR (DARK TEXT + CLEAN)
      appBar: AppBar(
        title: const Text(
          "Your Result",
          style: TextStyle(color: Colors.black),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: const [
          Icon(Icons.share, color: Colors.black),
          SizedBox(width: 10),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            const SizedBox(height: 10),

            // 🔥 FIXED GAUGE ALIGNMENT
            SizedBox(
              height: 200,
              child: Stack(
                alignment: Alignment.center,
                children: [

                  CustomPaint(
                    size: const Size(250, 140),
                    painter: GaugePainter(riskScore, color),
                  ),

                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [

                      const Text(
                        "Risk Score",
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                        ),
                      ),

                      const SizedBox(height: 5),

                      Text(
                        "${riskScore.toInt()}%",
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),

                      const SizedBox(height: 6),

                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          riskLabel,
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),

            const SizedBox(height: 20),

            // 🔥 FIXED TEXT (DARKER)
            Text(
              explanation,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.black87,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 25),

            // 🔥 PRIMARY BUTTON
            GestureDetector(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Insights coming soon")),
                );
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFB39DDB), Color(0xFFF48FB1)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.description, color: Colors.white),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "View Health Insights",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            "Detailed breakdown of your symptoms",
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios,
                        color: Colors.white, size: 16)
                  ],
                ),
              ),
            ),

            const SizedBox(height: 15),

            // 🔥 OUTLINE BUTTON
            GestureDetector(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Saved to health report")),
                );
              },
              child: outlineButton("Add to Health Report"),
            ),

            const SizedBox(height: 10),

            // 🔥 CHAT BUTTON
            GestureDetector(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Chatbot coming soon")),
                );
              },
              child: Container(
                width: double.infinity,
                height: 55,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Center(
                  child: Text(
                    "Ask Health Chatbot",
                    style: TextStyle(color: Colors.black),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              "Medical Disclaimer: This result is generated by AI and is not a medical diagnosis.",
              style: TextStyle(fontSize: 11, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),

      // 🔥 FIX: ADD BOTTOM NAV (STATIC)
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 2,
        selectedItemColor: Colors.purple,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,

        onTap: (index) {
          switch (index) {
            case 0:
              Navigator.pushReplacementNamed(context, '/home');
              break;
            case 1:
              Navigator.pushReplacementNamed(context, '/track');
              break;
            case 2:
              // already here
              break;
            case 3:
              Navigator.pushReplacementNamed(context, '/learn');
              break;
            case 4:
              Navigator.pushReplacementNamed(context, '/profile');
              break;
          }
        },

        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_month), label: "Track"),
          BottomNavigationBarItem(icon: Icon(Icons.favorite), label: "Risk"),
          BottomNavigationBarItem(icon: Icon(Icons.menu_book), label: "Learn"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }

  Widget outlineButton(String text) {
    return Container(
      width: double.infinity,
      height: 55,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.grey.shade400),
      ),
      child: Center(
        child: Text(
          text,
          style: const TextStyle(
            fontWeight: FontWeight.w500,
            color: Colors.black,
          ),
        ),
      ),
    );
  }
}

// 🔥 IMPROVED GAUGE (BETTER CURVE + ALIGNMENT)
class GaugePainter extends CustomPainter {
  final double value;
  final Color color;

  GaugePainter(this.value, this.color);

  @override
  void paint(Canvas canvas, Size size) {

    final rect = Rect.fromLTWH(
      0,
      0,
      size.width,
      size.height * 2,
    );

    final bgPaint = Paint()
      ..color = Colors.grey.shade300
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;

    final valuePaint = Paint()
      ..shader = LinearGradient(
        colors: [color.withOpacity(0.4), color],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, pi, pi, false, bgPaint);
    canvas.drawArc(rect, pi, pi * (value / 100), false, valuePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}