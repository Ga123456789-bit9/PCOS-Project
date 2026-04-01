import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'prediction_result_screen.dart';
import '../../services/api_service.dart';

class PCOSRiskCheckScreen extends StatefulWidget {
  const PCOSRiskCheckScreen({super.key});

  @override
  State<PCOSRiskCheckScreen> createState() => _PCOSRiskCheckScreenState();
}

class _PCOSRiskCheckScreenState extends State<PCOSRiskCheckScreen> {

  // 🔹 Controllers (NO DEFAULT HARDCODING NOW)
  final ageController = TextEditingController();
  final heightController = TextEditingController();
  final weightController = TextEditingController();

  final cycleController = TextEditingController();
  final periodController = TextEditingController();

  String periodRegularity = "regular";

  Set<String> symptoms = {};

  final List<String> symptomList = [
    "Weight Gain",
    "Excess Hair Growth",
    "Severe Acne",
    "Thinning Hair",
    "Skin Darkening"
  ];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadUserData();
    autoFillSymptoms();
  }

  // 🔥 LOAD BASELINE DATA
  Future<void> loadUserData() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      final data = doc.data();

      if (data != null) {
        ageController.text = (data["age"] ?? "").toString();
        heightController.text = (data["height"] ?? "").toString();
        weightController.text = (data["weight"] ?? "").toString();

        cycleController.text = (data["cycle_length"] ?? 28).toString();
        periodController.text = (data["period_duration"] ?? 5).toString();

        periodRegularity = data["period_regularity"] ?? "regular";
      }

    } catch (e) {
      // TODO: Add proper logging framework
    }

    setState(() => isLoading = false);
  }

  // 🔥 AUTO FILL SYMPTOMS FROM LOGS
  Future<void> autoFillSymptoms() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      DateTime last30 = DateTime.now().subtract(const Duration(days: 30));

      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('daily_logs')
          .where("date", isGreaterThan: last30.toIso8601String())
          .get();

      Map<String, int> count = {};

      for (var doc in snapshot.docs) {
        final data = doc.data();
        List<dynamic> logs = data["symptoms"] ?? [];

        for (var s in logs) {
          count[s] = (count[s] ?? 0) + 1;
        }
      }

      Set<String> auto = {};

      if ((count["Weight Gain"] ?? 0) >= 3) auto.add("Weight Gain");
      if ((count["Excess Hair Growth"] ?? 0) >= 3) auto.add("Excess Hair Growth");
      if ((count["Hair Loss"] ?? 0) >= 3) auto.add("Thinning Hair");
      if ((count["Skin Darkening"] ?? 0) >= 3) auto.add("Skin Darkening");
      if ((count["Acne"] ?? 0) >= 3) auto.add("Severe Acne");

      setState(() {
        symptoms = auto;
      });

    } catch (e) {
      // TODO: Add proper logging framework
    }
  }

  @override
  Widget build(BuildContext context) {

    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F0FA),

      appBar: AppBar(
        title: const Text("PCOS Risk Check"),
        backgroundColor: Colors.white,
        elevation: 0,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            const Text(
              "Health Assessment",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 5),

            const Text(
              "Complete this comprehensive form to help our AI analyze your hormonal patterns.",
              style: TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 20),

            // PERSONAL
            sectionCard(
              "Personal Metrics",
              Column(
                children: [
                  inputField("Age", ageController, "yrs"),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: inputField("Height", heightController, "cm")),
                      const SizedBox(width: 10),
                      Expanded(child: inputField("Weight", weightController, "kg")),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 15),

            // MENSTRUAL
            sectionCard(
              "Menstrual Patterns",
              Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: inputField("Cycle Length", cycleController, "days")),
                      const SizedBox(width: 10),
                      Expanded(child: inputField("Period Duration", periodController, "days")),
                    ],
                  ),

                  const SizedBox(height: 10),

                  Wrap(
                    spacing: 10,
                    children: ["regular", "irregular", "no period"]
                        .map((r) => ChoiceChip(
                              label: Text(r),
                              selected: periodRegularity == r,
                              onSelected: (_) {
                                setState(() => periodRegularity = r);
                              },
                            ))
                        .toList(),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 15),

            // SYMPTOMS
            sectionCard(
              "Symptoms experienced frequently",
              Wrap(
                spacing: 10,
                children: symptomList.map((s) {
                  return ChoiceChip(
                    label: Text(s),
                    selected: symptoms.contains(s),
                    onSelected: (_) {
                      setState(() {
                        symptoms.contains(s)
                            ? symptoms.remove(s)
                            : symptoms.add(s);
                      });
                    },
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 20),

            // BUTTON
            Container(
              width: double.infinity,
              height: 55,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFB39DDB), Color(0xFFF48FB1)],
                ),
                borderRadius: BorderRadius.circular(30),
              ),
              child: ElevatedButton(
                onPressed: _handlePrediction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                ),
                child: const Text("Predict Risk"),
              ),
            ),

            const SizedBox(height: 15),

            const Text(
              "Medical Disclaimer: Not a diagnosis.",
              style: TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  // 🔥 ML CALL
  Future<void> _handlePrediction() async {
    try {
      // 🔥 VALIDATION
      if (ageController.text.isEmpty ||
          heightController.text.isEmpty ||
          weightController.text.isEmpty ||
          cycleController.text.isEmpty ||
          periodController.text.isEmpty) {

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please fill all fields")),
        );
        return;
      }

      setState(() => isLoading = true);

      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final data = {
        "age": int.parse(ageController.text),
        "height": double.parse(heightController.text),
        "weight": double.parse(weightController.text),
        "cycle_length": int.parse(cycleController.text),
        "period_duration": int.parse(periodController.text),
        "period_regularity": periodRegularity,
        "weight_gain": symptoms.contains("Weight Gain"),
        "hair_growth": symptoms.contains("Excess Hair Growth"),
        "skin_darkening": symptoms.contains("Skin Darkening"),
        "hair_loss": symptoms.contains("Thinning Hair"),
        "acne": symptoms.contains("Severe Acne"),
      };

      // 🔥 CALL ML
      final result = await ApiService.predictPCOS(data);

      // 🔥 SAVE TO FIRESTORE
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('predictions')
          .add({
        ...data,
        "probability": result["probability"],
        "risk_level": result["risk_level"],
        "message": result["message"],
        "created_at": Timestamp.now(),
      });

      // 🔥 NAVIGATE WITH EXTRA DATA
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PredictionResultScreen(data:result),
          ),
        );

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Prediction failed")),
        );
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  // UI HELPERS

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
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget inputField(String label, TextEditingController controller, String suffix) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        const SizedBox(height: 5),
        TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            suffixText: suffix,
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
}