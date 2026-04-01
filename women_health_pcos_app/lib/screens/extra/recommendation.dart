import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../extra/daily_checkin_screen.dart';

class RecommendationScreen extends StatefulWidget {
  const RecommendationScreen({super.key});

  @override
  State<RecommendationScreen> createState() => _RecommendationScreenState();
}

class _RecommendationScreenState extends State<RecommendationScreen> {

  String phase = "Follicular";
  int day = 1;
  List<String> symptoms = [];

  double water = 0.5;
  String sleep = "Poor";
  String activity = "Low";
  String cravings = "Strong";

  // 🔥 NEW
  String riskLevel = "Low";

  int currentIndex = 3;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  // 🔥 LOAD DATA (UPDATED)
  Future<void> loadData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    // 🔹 DAILY LOG
    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('daily_logs')
        .orderBy('date', descending: true)
        .limit(1)
        .get();

    if (snapshot.docs.isNotEmpty) {
      final data = snapshot.docs.first.data();

      symptoms = List<String>.from(data["symptoms"] ?? []);
      final rawWater = data["water"];

      if (rawWater is int || rawWater is double) {
        water = rawWater / 2500;
      } else if (rawWater is String) {
        // Convert label → approximate value
        if (rawWater == "Low") {
          water = 0.3;
        } else if (rawWater == "Adequate") water = 0.6;
        else if (rawWater == "High") water = 0.9;
        else water = 0.5;
      } else {
        water = 0.5;
      }

      sleep = data["sleep"] ?? "Poor";
      activity = data["activity"] ?? "Low";
      cravings = data["cravings"] ?? "Strong";
    }

    // 🔥 PREDICTION DATA (NEW)
    final predSnapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('predictions')
        .orderBy('created_at', descending: true)
        .limit(1)
        .get();

    if (predSnapshot.docs.isNotEmpty) {
      final pred = predSnapshot.docs.first.data();
      riskLevel = pred["risk_level"] ?? "Low";
    }

    setState(() => isLoading = false);
  }

  String getTitle() {
    if (phase == "Follicular") return "Energy Rising";
    return "Slow Down";
  }

  String getDescription() {
    if (phase == "Follicular") {
      return "Your energy is increasing — great time to stay active.";
    }
    return "Focus on rest and calming your body.";
  }

  @override
  Widget build(BuildContext context) {

    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F0FA),

      appBar: AppBar(
        title: const Text("Daily Recommendation"),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const BackButton(color: Colors.black),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // 🔥 TOP CARD
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFB39DDB), Color(0xFFF8BBD0)],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Text("$phase Phase • Day $day",
                      style: const TextStyle(color: Colors.white)),

                  const SizedBox(height: 10),

                  Text(
                    getTitle(),
                    style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    getDescription(),
                    style: const TextStyle(color: Colors.white),
                  ),

                  const SizedBox(height: 15),

                  taskTile("20–30 mins activity"),
                  taskTile("Spend time outdoors"),
                  taskTile("Focus on one task"),
                ],
              ),
            ),

            const SizedBox(height: 20),

            const Text("Lifestyle Suggestions",
                style: TextStyle(fontWeight: FontWeight.bold)),

            const SizedBox(height: 10),

            card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  rowTitle("Water Intake", "Low"),
                  const SizedBox(height: 5),
                  const Text("Drink regularly"),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: water,
                    color: Colors.purple,
                  ),
                ],
              ),
            ),

            card(
              child: listTile("Sleep Quality", "Sleep before 11PM", sleep),
            ),

            card(
              child: listTile("Activity Level", "20–30 mins", activity),
            ),

            card(
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Dietary Focus",
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  Text("Include: Protein, Vegetables"),
                  Text("Avoid: Sugar, Fried food"),
                ],
              ),
            ),

            card(
              child: listTile("Cravings", "Eat fruits/nuts", cravings),
            ),

            const SizedBox(height: 20),

            const Text("Symptom-Based Suggestions",
                style: TextStyle(fontWeight: FontWeight.bold)),

            const SizedBox(height: 10),

            ...symptoms.map((s) => card(
                  child: ListTile(
                    title: Text(s),
                    subtitle: Text(getSuggestion(s)),
                  ),
                )),

            const SizedBox(height: 20),

            // 🔥 NEW: RISK GUIDANCE
            card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Risk Guidance",
                      style: TextStyle(fontWeight: FontWeight.bold)),

                  const SizedBox(height: 10),

                  Text("Risk Level: $riskLevel"),

                  const SizedBox(height: 10),

                  if (riskLevel == "Low") ...[
                    const Text("• Maintain healthy routine"),
                  ] else if (riskLevel == "Moderate") ...[
                    const Text("• Track symptoms daily"),
                    const Text("• Improve sleep & diet"),
                  ] else ...[
                    const Text("• Consult a doctor"),
                    const Text("• Strict lifestyle changes needed"),
                  ]
                ],
              ),
            ),

            const SizedBox(height: 20),

            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const DailyCheckinScreen(),
                  ),
                );
              },
              child: Container(
                width: double.infinity,
                height: 55,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF8E24AA), Color(0xFFD81B60)],
                  ),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Center(
                  child: Text(
                    "Update Today's Check-in",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        ),
      )
    );
  }

  // 🔧 HELPERS

  Widget card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(15),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: child,
    );
  }

  Widget listTile(String title, String sub, String status) {
    return ListTile(
      title: Text(title),
      subtitle: Text(sub),
      trailing: Text(status),
    );
  }

  Widget rowTitle(String title, String status) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(status, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  Widget taskTile(String text) {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.3),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(text, style: const TextStyle(color: Colors.white)),
          const Icon(Icons.check_circle_outline, color: Colors.white),
        ],
      ),
    );
  }

  String getSuggestion(String s) {
    switch (s) {
      case "Acne":
        return "Reduce sugar & oily food";
      case "Bloating":
        return "Avoid heavy meals";
      case "Fatigue":
        return "Add iron-rich foods";
      default:
        return "Maintain healthy lifestyle";
    }
  }
}