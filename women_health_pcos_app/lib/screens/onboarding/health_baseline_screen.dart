import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../home/home_screen.dart';

class HealthBaselineScreen extends StatefulWidget {
  const HealthBaselineScreen({super.key});

  @override
  State<HealthBaselineScreen> createState() => _HealthBaselineScreenState();
}

class _HealthBaselineScreenState extends State<HealthBaselineScreen> {

  final ageController = TextEditingController();
  final heightController = TextEditingController();
  final weightController = TextEditingController();
  final cycleLengthController = TextEditingController(text: "28");

  int periodDuration = 5;

  String periodRegularity = "Regular";
  String weightChange = "No Changes";
  bool severeCramps = false;

  DateTime? lastPeriodDate;

  // 🔥 SUBMIT
  Future<void> submit() async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) return;

      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .update({

        // 🔹 Physical
        "age": int.parse(ageController.text),
        "height": double.parse(heightController.text),
        "weight": double.parse(weightController.text),

        // 🔹 Cycle
        "cycleLength": int.parse(cycleLengthController.text),
        "periodDuration": periodDuration,
        "periodRegularity": periodRegularity,
        "lastPeriodDate": lastPeriodDate?.toIso8601String(),

        // 🔹 Optional
        "severeCramps": severeCramps,
        "weightChange": weightChange,

        // 🔥 IMPORTANT
        "isProfileComplete": true,
      });

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => HomeScreen(),
        ),
      );

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F1FA),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // 🔥 TOP PROGRESS
              Row(
                children: [
                  buildProgress(true),
                  buildProgress(true),
                  buildProgress(true),
                ],
              ),

              const SizedBox(height: 20),

              const Text(
                "Set up your health baseline",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 5),

              const Text(
                "This helps us personalize your cycle tracking and PCOS risk insights.",
                style: TextStyle(color: Colors.grey),
              ),

              const SizedBox(height: 20),

              // 🔹 PHYSICAL
              sectionCard(
                "Physical Baseline",
                Column(
                  children: [
                    input("Age", ageController),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(child: input("Height (cm)", heightController)),
                        const SizedBox(width: 10),
                        Expanded(child: input("Weight (kg)", weightController)),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // 🔹 CYCLE
              sectionCard(
                "Cycle Baseline",
                Column(
                  children: [

                    ListTile(
                      title: const Text("Last Period Start Date"),
                      subtitle: Text(
                        lastPeriodDate == null
                            ? "Select date"
                            : "${lastPeriodDate!.day}/${lastPeriodDate!.month}/${lastPeriodDate!.year}",
                      ),
                      trailing: const Icon(Icons.calendar_today),
                      onTap: pickDate,
                    ),

                    input("Average Cycle Length (days)", cycleLengthController),

                    const SizedBox(height: 10),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Period Duration"),
                        Row(
                          children: [
                            IconButton(
                              onPressed: () {
                                setState(() {
                                  if (periodDuration > 1) periodDuration--;
                                });
                              },
                              icon: const Icon(Icons.remove),
                            ),
                            Text("$periodDuration"),
                            IconButton(
                              onPressed: () {
                                setState(() {
                                  periodDuration++;
                                });
                              },
                              icon: const Icon(Icons.add),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // 🔹 OPTIONAL
              sectionCard(
                "Optional",
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    const Text("Period Regularity"),
                    wrapChips(
                      ["Regular", "Sometimes irregular", "Irregular"],
                      periodRegularity,
                      (val) => setState(() => periodRegularity = val),
                    ),

                    const SizedBox(height: 15),

                    SwitchListTile(
                      title: const Text("Severe Cramps"),
                      value: severeCramps,
                      onChanged: (val) {
                        setState(() => severeCramps = val);
                      },
                    ),

                    const SizedBox(height: 10),

                    const Text("Recent Weight Change"),
                    wrapChips(
                      ["No Changes", "Slight Gain", "Significant Gain"],
                      weightChange,
                      (val) => setState(() => weightChange = val),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // 🔥 WHY THIS MATTERS
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Text(
                  "Accurate cycle data improves ovulation prediction and enables early detection of hormonal imbalances or risk factors.",
                  style: TextStyle(fontSize: 12),
                ),
              ),

              const SizedBox(height: 25),

              // 🔥 BUTTON
              GestureDetector(
                onTap: submit,
                child: Container(
                  height: 55,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFB39DDB), Color(0xFFF48FB1)],
                    ),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Continue",
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold),
                        ),
                        SizedBox(width: 8),
                        Icon(Icons.arrow_forward, color: Colors.white),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() => lastPeriodDate = picked);
    }
  }

  Widget sectionCard(String title, Widget child) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget input(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        const SizedBox(height: 5),
        TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.grey.shade100,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }

  Widget wrapChips(
    List<String> items,
    String selected,
    Function(String) onTap,
  ) {
    return Wrap(
      spacing: 10,
      children: items.map((item) {
        return ChoiceChip(
          label: Text(item),
          selected: selected == item,
          onSelected: (_) => onTap(item),
        );
      }).toList(),
    );
  }

  Widget buildProgress(bool active) {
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