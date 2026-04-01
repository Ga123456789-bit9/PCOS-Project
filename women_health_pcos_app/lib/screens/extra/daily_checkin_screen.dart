import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DailyCheckinScreen extends StatefulWidget {
  const DailyCheckinScreen({super.key});

  @override
  State<DailyCheckinScreen> createState() => _DailyCheckinScreenState();
}

class _DailyCheckinScreenState extends State<DailyCheckinScreen> {

  DateTime selectedDate = DateTime.now();

  Set<String> symptoms = {};
  String flow = "Medium";
  bool cramps = true;
  Set<String> bodySignals = {};
  String mood = "Neutral";

  String sleep = "Average";
  String activity = "Moderate";
  String water = "Adequate";
  String cravings = "Mild";
  String diet = "Average";

  bool isLoading = false;

  final List<String> symptomList = [
    "Acne", "Excess Hair Growth", "Hair Loss", "Skin Darkening", "Weight Gain"
  ];

  final List<String> bodyList = ["Fatigue", "Bloating"];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F0FA),

      appBar: AppBar(
        title: const Text("Daily Check-in"),
        backgroundColor: Colors.white,
        elevation: 0,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            const Text(
              "Track daily symptoms to improve your insights.",
              style: TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 15),

            card(
              child: GestureDetector(
                onTap: pickDate,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Today, ${formatDate(selectedDate)}",
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    const Icon(Icons.arrow_forward_ios, size: 16),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 15),

            sectionCard(
              "Physical Symptoms",
              Wrap(
                spacing: 10,
                children: symptomList.map((s) {
                  return chip(s, symptoms.contains(s), () {
                    setState(() {
                      symptoms.contains(s)
                          ? symptoms.remove(s)
                          : symptoms.add(s);
                    });
                  });
                }).toList(),
              ),
            ),

            const SizedBox(height: 15),

            sectionCard(
              "Cycle Health",
              Column(
                children: [
                  optionRow("Flow Intensity", ["Light", "Medium", "Heavy"],
                      flow, (val) => setState(() => flow = val)),

                  const SizedBox(height: 10),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Cramps"),
                      Switch(
                        value: cramps,
                        onChanged: (val) {
                          setState(() => cramps = val);
                        },
                      )
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 15),

            sectionCard(
              "Body Signals",
              Wrap(
                spacing: 10,
                children: bodyList.map((s) {
                  return chip(s, bodySignals.contains(s), () {
                    setState(() {
                      bodySignals.contains(s)
                          ? bodySignals.remove(s)
                          : bodySignals.add(s);
                    });
                  });
                }).toList(),
              ),
            ),

            const SizedBox(height: 15),

            sectionCard(
              "Mood",
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: ["Happy", "Calm", "Neutral", "Irritated", "Low"]
                    .map((m) => GestureDetector(
                          onTap: () => setState(() => mood = m),
                          child: Column(
                            children: [
                              CircleAvatar(
                                backgroundColor:
                                    mood == m ? Colors.purple : Colors.grey[200],
                                child: Text(getMoodEmoji(m)),
                              ),
                              Text(m, style: const TextStyle(fontSize: 10))
                            ],
                          ),
                        ))
                    .toList(),
              ),
            ),

            const SizedBox(height: 15),

            sectionCard(
              "Lifestyle",
              Column(
                children: [
                  optionRow("Sleep Quality", ["Poor", "Average", "Good"],
                      sleep, (val) => setState(() => sleep = val)),

                  optionRow("Activity Level", ["Low", "Moderate", "Active"],
                      activity, (val) => setState(() => activity = val)),

                  optionRow("Water Intake", ["Low", "Adequate"],
                      water, (val) => setState(() => water = val)),

                  optionRow("Cravings", ["No", "Mild", "Strong"],
                      cravings, (val) => setState(() => cravings = val)),

                  optionRow("Diet Quality", ["Balanced", "Average", "Unhealthy"],
                      diet, (val) => setState(() => diet = val)),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Container(
              width: double.infinity,
              height: 50,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFB39DDB), Color(0xFFF48FB1)],
                ),
                borderRadius: BorderRadius.circular(30),
              ),
              child: ElevatedButton(
                onPressed: saveCheckin,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                ),
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Save Check-in"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String getMoodEmoji(String mood) {
  switch (mood) {
    case "Happy":
      return "😄";
    case "Calm":
      return "😌";
    case "Neutral":
      return "😐";
    case "Irritated":
      return "😠";
    case "Low":
      return "😢";
    default:
      return "🙂";
  }
}

  // 🔥 SAVE TO FIREBASE
  Future<void> saveCheckin() async {
    try {
      setState(() => isLoading = true);

      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;
      String docId = "${selectedDate.year}-${selectedDate.month}-${selectedDate.day}";

      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('daily_logs')
          .doc(docId)
          .set({
        "date": selectedDate.toIso8601String(),
        "symptoms": symptoms.toList(),
        "flow": flow,
        "cramps": cramps,
        "body_signals": bodySignals.toList(),
        "mood": mood,
        "sleep": sleep,
        "activity": activity,
        "water": water,
        "cravings": cravings,
        "diet": diet,
        "created_at": Timestamp.now(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Check-in saved")),
      );

    } catch (e) {
      print("ERROR: $e");
    }

    setState(() => isLoading = false);
  }

  Future<void> pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  String formatDate(DateTime date) {
    return "${date.day} ${_monthName(date.month)} ${date.year}";
  }

  String _monthName(int month) {
    const months = [
      "Jan", "Feb", "Mar", "Apr", "May", "Jun",
      "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"
    ];
    return months[month - 1];
  }

  Widget card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: child,
    );
  }

  Widget sectionCard(String title, Widget child) {
    return card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget chip(String text, bool selected, VoidCallback onTap) {
    return ChoiceChip(
      label: Text(text),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }

  Widget optionRow(
      String title, List<String> options, String selected, Function(String) onTap) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title),
        const SizedBox(height: 5),
        Wrap(
          spacing: 10,
          children: options.map((o) {
            return ChoiceChip(
              label: Text(o),
              selected: selected == o,
              onSelected: (_) => onTap(o),
            );
          }).toList(),
        ),
        const SizedBox(height: 10),
      ],
    );
  }
}