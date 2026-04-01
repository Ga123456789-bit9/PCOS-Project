import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../extra/daily_checkin_screen.dart';
import '../cycle/cycle_tracker_screen.dart';
import '../prediction/pcos_risk_check_screen.dart';
import '../extra/recommendation.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int currentIndex = 0;
  bool isLoading = true;

  String userName = "User";

  DateTime? lastPeriodDate;
  int cycleLength = 28;
  int periodLength = 5;

  DateTime? ovulationDay;
  DateTime? nextPeriod;

  String riskLabel = "No Data";
  double riskPercent = 0;
  String riskMessage = "Complete risk check";

  late final List<Widget> screens;

  @override
  void initState() {
    super.initState();
    loadAllData();

    screens = [
      Container(),
      const CycleTrackerScreen(),
      const PCOSRiskCheckScreen(),
      const RecommendationScreen(),
      Container(),
    ];
  }

  Future<void> loadAllData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final userDoc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    final userData = userDoc.data();

    userName = userData?["name"] ?? "User";

    if (userData != null) {
      if (userData["lastPeriodDate"] != null) {
        lastPeriodDate = DateTime.parse(userData["lastPeriodDate"]);
      }
      cycleLength = userData["cycleLength"] ?? 28;
      periodLength = userData["periodDuration"] ?? 5;
    }

    if (lastPeriodDate != null) {
      ovulationDay = lastPeriodDate!.add(Duration(days: cycleLength - 14));
      nextPeriod = lastPeriodDate!.add(Duration(days: cycleLength));
    }

    // 🔥 FIXED PREDICTION FETCH
    final pred = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('predictions')
        .orderBy('created_at', descending: true)
        .limit(1)
        .get();

    if (pred.docs.isNotEmpty) {
      final p = pred.docs.first.data();

      riskLabel = p["prediction"]?.toString() ?? "Unknown";

      final raw = p["probability"];
      if (raw is num) {
        riskPercent = raw * 100;
      }

      riskMessage =
          p["message"] ?? "Stable cycle patterns and low symptom frequency";
    }

    setState(() => isLoading = false);
  }

  String getPhase() {
    if (ovulationDay == null) return "";
    return DateTime.now().isBefore(ovulationDay!) ? "Follicular" : "Luteal";
  }

  int daysLeft() {
    if (nextPeriod == null) return 0;
    return nextPeriod!.difference(DateTime.now()).inDays;
  }

  int cycleDay() {
    if (lastPeriodDate == null) return 0;
    return DateTime.now().difference(lastPeriodDate!).inDays + 1;
  }

  String formatDate(DateTime d) {
    return "${_month(d.month)} ${d.day}";
  }

  String _month(int m) {
    const months = [
      "",
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec",
    ];
    return months[m];
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    screens[0] = homeUI();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F4F8),
      body: screens[currentIndex],

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (i) => setState(() => currentIndex = i),
        selectedItemColor: const Color(0xFF9B59B6),
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: "Home",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today_outlined),
            label: "Track",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shield_outlined),
            label: "Risk",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.menu_book_outlined),
            label: "Learn",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: "Profile",
          ),
        ],
      ),
    );
  }

  Widget homeUI() {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),

            // 🔥 APP BAR
            Row(
              children: const [
                Icon(Icons.flash_on, color: Color(0xFF7C5CBF)),
                SizedBox(width: 8),
                Text(
                  "Hormonal Health",
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                Spacer(),
                Icon(Icons.notifications_none_outlined),
                SizedBox(width: 12),
                Icon(Icons.settings_outlined),
              ],
            ),

            const SizedBox(height: 20),

            // 🔥 GREETING
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Hi, $userName 👋",
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    Text(
                      "It's day ${cycleDay()} • ${getPhase()} Phase",
                      style: const TextStyle(color: Color(0xFF9B59B6)),
                    ),
                  ],
                ),
                const CircleAvatar(radius: 24),
              ],
            ),

            const SizedBox(height: 20),

            // 🔥 CYCLE CARD
            if (nextPeriod != null)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "NEXT PERIOD",
                              style: TextStyle(color: Color(0xFF9B59B6)),
                            ),

                            Row(
                              children: [
                                Text(
                                  formatDate(nextPeriod!),
                                  style: const TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  "in ${daysLeft()} days",
                                  style: const TextStyle(color: Colors.black),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const Icon(
                          Icons.calendar_today,
                          color: Color(0xFF9B59B6),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    LinearProgressIndicator(
                      value: 0.6,
                      color: const Color(0xFF9B59B6),
                      backgroundColor: const Color(0xFFEDE7F6),
                    ),

                    const SizedBox(height: 12),

                    Row(
                    children: [

                      // 🔥 FERTILE WINDOW
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "FERTILE WINDOW",
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: Colors.black,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              ovulationDay == null
                                  ? "-"
                                  : "${formatDate(ovulationDay!.subtract(const Duration(days: 4)))} - ${formatDate(ovulationDay!)}",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ),

                      Container(width: 1, height: 30, color: Colors.grey.shade300),

                      const SizedBox(width: 10),

                      // 🔥 OVULATION
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "OVULATION",
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: Colors.black,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              ovulationDay == null
                                  ? "-"
                                  : formatDate(ovulationDay!),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  ],
                ),
              ),

            const SizedBox(height: 16),

            // 🔥 PCOS CARD (PERFECT MATCH)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FAF0),
                borderRadius: BorderRadius.circular(16),
                border: const Border(
                  left: BorderSide(color: Color(0xFF4CAF50), width: 4),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "PCOS Risk",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          "$riskLabel • ${riskPercent.toInt()}%",
                          style: const TextStyle(color: Colors.black),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 6),

                  const Text(
                    "Based on your trends:",
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    riskMessage,
                    style: const TextStyle(color: Colors.black),
                  ),

                  const SizedBox(height: 8),

                  GestureDetector(
                    onTap: () => setState(() => currentIndex = 2),
                    child: const Text(
                      "View Detailed Report →",
                      style: TextStyle(
                        color: Color(0xFF4CAF50),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // 🔥 QUICK ACTIONS
            Row(
              children: [
                _action(Icons.add_circle_outline, "Daily check-in", () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const DailyCheckinScreen(),
                    ),
                  );
                }),
                _action(Icons.eco_outlined, "Guidance", () {
                  setState(() => currentIndex = 3);
                }),
                _action(Icons.description_outlined, "Health Report", () {}),
              ],
            ),

            const SizedBox(height: 16),

            // 🔥 TIP
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF0F3),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                "During your ${getPhase().toLowerCase()} phase, increasing water intake supports hormonal balance.",
                style: const TextStyle(color: Colors.black),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _action(IconData icon, String text, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              Icon(icon, color: const Color(0xFF9B59B6)),
              const SizedBox(height: 8),
              Text(
                text,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
