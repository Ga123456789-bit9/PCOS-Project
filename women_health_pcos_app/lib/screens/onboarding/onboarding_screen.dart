import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../onboarding/health_baseline_screen.dart';

class OnboardingScreen extends StatefulWidget {
  final String name;

  const OnboardingScreen({super.key, required this.name});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int currentPage = 0;

  final List<Map<String, dynamic>> pages = [
    {
      "title": "Know Your Rhythm",
      "desc":
          "Go beyond basic dates. Log your daily symptoms to uncover your unique hormonal patterns.",
      "points": [
        "Phase-specific insights",
        "Personalized cycle predictions",
        "Daily symptom logging"
      ]
    },
    {
      "title": "Understand Patterns",
      "desc":
          "Analyze your cycle trends and identify irregularities early.",
      "points": [
        "Cycle tracking",
        "Health insights",
        "Smart alerts"
      ]
    },
    {
      "title": "Take Control",
      "desc":
          "Improve your health decisions with AI-driven recommendations.",
      "points": [
        "Lifestyle suggestions",
        "Risk prediction",
        "Better awareness"
      ]
    }
  ];

  // 🔥 COMPLETE ONBOARDING
  Future<void> finishOnboarding() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const HealthBaselineScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F1FA),
      body: SafeArea(
        child: Column(
          children: [

            const SizedBox(height: 20),

            // 🔹 TOP PROGRESS
            Row(
              children: [
                buildTopBar(true),
                buildTopBar(true),
                buildTopBar(false),
              ],
            ),

            const SizedBox(height: 25),

            // 🔹 ICON
            Container(
              height: 70,
              width: 70,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFB39DDB), Color(0xFF9575CD)],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.bolt,
                  color: Colors.white, size: 35),
            ),

            const SizedBox(height: 20),

            // 🔹 TITLE
            const Text(
              "Track your cycle",
              style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold),
            ),

            const Text(
              "Understand your health",
              style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.purple),
            ),

            const SizedBox(height: 10),

            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 30),
              child: Text(
                "Track your cycle, understand patterns, and get early health insights.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            ),

            const SizedBox(height: 25),

            // 🔥 PAGE VIEW CARD
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: pages.length,
                onPageChanged: (index) {
                  setState(() => currentPage = index);
                },
                itemBuilder: (_, index) {
                  final page = pages[index];

                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          const Icon(Icons.calendar_month,
                              color: Colors.purple),

                          const SizedBox(height: 10),

                          Text(page["title"],
                              style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold)),

                          const SizedBox(height: 10),

                          Text(page["desc"],
                              style:
                                  const TextStyle(color: Colors.grey)),

                          const SizedBox(height: 15),

                          ...page["points"].map<Widget>((point) {
                            return Padding(
                              padding:
                                  const EdgeInsets.only(bottom: 6),
                              child: Row(
                                children: [
                                  const Icon(Icons.check,
                                      size: 18),
                                  const SizedBox(width: 5),
                                  Text(point),
                                ],
                              ),
                            );
                          }).toList()
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 10),

            // 🔹 DOTS
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(pages.length, (index) {
                return Container(
                  margin: const EdgeInsets.all(4),
                  width: currentPage == index ? 16 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: currentPage == index
                        ? Colors.purple
                        : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                );
              }),
            ),

            const SizedBox(height: 20),

            // 🔹 INFO BOX
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline,
                      color: Colors.purple),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "This feature provides educational insights and does not provide a medical diagnosis.",
                      style: TextStyle(fontSize: 12),
                    ),
                  )
                ],
              ),
            ),

            const SizedBox(height: 20),

            // 🔥 BUTTON
            GestureDetector(
              onTap: finishOnboarding,
              child: Container(
                margin:
                    const EdgeInsets.symmetric(horizontal: 20),
                height: 55,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFFB39DDB),
                      Color(0xFFF48FB1)
                    ],
                  ),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Center(
                  child: Row(
                    mainAxisAlignment:
                        MainAxisAlignment.center,
                    children: [
                      Text(
                        "Get Started",
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold),
                      ),
                      SizedBox(width: 8),
                      Icon(Icons.arrow_forward,
                          color: Colors.white)
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 15),

            const Text(
              "By clicking Get Started, you acknowledge our Privacy Policy and Terms of Use.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 10, color: Colors.grey),
            ),

            const SizedBox(height: 15),
          ],
        ),
      ),
    );
  }

  Widget buildTopBar(bool active) {
    return Expanded(
      child: Container(
        height: 4,
        margin: const EdgeInsets.symmetric(horizontal: 3),
        decoration: BoxDecoration(
          color: active ? Colors.pink : Colors.grey.shade300,
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}