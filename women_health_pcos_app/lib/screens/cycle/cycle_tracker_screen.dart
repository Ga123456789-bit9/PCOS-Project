
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CycleTrackerScreen extends StatefulWidget {
  const CycleTrackerScreen({super.key});

  @override
  State<CycleTrackerScreen> createState() => _CycleTrackerScreenState();
}

class _CycleTrackerScreenState extends State<CycleTrackerScreen> {

  DateTime selectedMonth = DateTime.now();
  DateTime selectedDay = DateTime.now();

  DateTime? lastPeriodDate;
  int cycleLength = 28;
  int periodLength = 5;

  bool isLoading = true;

  List<DateTime> periodDays = [];
  List<DateTime> fertileDays = [];
  DateTime? ovulationDay;
  List<DateTime> predictedDays = [];

  List<DateTime> markedPeriodDays = [];

  DateTime? baselineLastDate;

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  // 🔥 LOAD
  Future<void> loadUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final userDoc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    final base = userDoc.data();

    if (base != null) {
      if (base["lastPeriodDate"] != null) {
        baselineLastDate = DateTime.parse(base["lastPeriodDate"]);
        lastPeriodDate = baselineLastDate;
      }

      cycleLength = base["cycleLength"] ?? 28;
      periodLength = base["periodDuration"] ?? 5;
    }

    // 🔥 USER LOGS
    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('cycle_logs')
        .get();

   markedPeriodDays.clear();
   
    if (baselineLastDate != null) {
            for (int i = 0; i < periodLength; i++) {
              DateTime d = baselineLastDate!.add(Duration(days: i));

              if (!markedPeriodDays.any((e) => isSameDay(e, d))) {
                markedPeriodDays.add(d);
              }
           }
    }

for (var doc in snapshot.docs) {
  final data = doc.data();

  if (!data.containsKey("date")) continue;

  final raw = data["date"];

  try {
    DateTime parsed;

    if (raw is String) {
      parsed = DateTime.parse(raw);
    } else if (raw is Timestamp) {
      parsed = raw.toDate();
    } else {
      continue;
    }

    markedPeriodDays.add(parsed);
  } catch (_) {}
}

markedPeriodDays.sort((a, b) => a.compareTo(b));

    calculateFromUser();

    setState(() => isLoading = false);
  }

  // 🔥 SMART CALCULATION
  void calculateFromUser() {

    if (markedPeriodDays.isEmpty) {
      calculateCycle();
      return;
    }

    List<List<DateTime>> cycles = [];
    List<DateTime> current = [];

    for (int i = 0; i < markedPeriodDays.length; i++) {

      if (current.isEmpty) {
        current.add(markedPeriodDays[i]);
      } else {
        int diff = markedPeriodDays[i]
            .difference(current.last)
            .inDays;

        if (diff == 1) {
          current.add(markedPeriodDays[i]);
        } else {
          cycles.add(current);
          current = [markedPeriodDays[i]];
        }
      }
    }

    if (current.isNotEmpty) cycles.add(current);

    lastPeriodDate = cycles.last.first;
    periodLength = cycles.last.length;

    if (cycles.length > 1) {
      List<int> gaps = [];

      for (int i = 1; i < cycles.length; i++) {
        gaps.add(
          cycles[i].first.difference(cycles[i - 1].first).inDays,
        );
      }

      cycleLength =
          (gaps.reduce((a, b) => a + b) / gaps.length).round();
    }

    calculateCycle();
  }

  // 🔥 CALCULATE
  void calculateCycle() {
    if (lastPeriodDate == null) return;

    periodDays.clear();
    fertileDays.clear();
    predictedDays.clear();

    for (int i = 0; i < periodLength; i++) {
      periodDays.add(lastPeriodDate!.add(Duration(days: i)));
    }

    ovulationDay =
        lastPeriodDate!.add(Duration(days: cycleLength - 14));

    for (int i = -4; i <= 1; i++) {
      fertileDays.add(ovulationDay!.add(Duration(days: i)));
    }

    for (int i = 0; i < periodLength; i++) {
      predictedDays.add(
        lastPeriodDate!.add(Duration(days: cycleLength + i)),
      );
    }
  }

  bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year &&
        a.month == b.month &&
        a.day == b.day;
  }

  // 🔥 COLOR PRIORITY
  Color? getColor(DateTime day) {

  // 🔥 ALL MARKED PERIODS (baseline + user)
  if (markedPeriodDays.any((d) => isSameDay(d, day))) {
    return Colors.deepPurple;
  }

  // 🔥 CURRENT CYCLE ONLY (latest)
  if (periodDays.any((d) => isSameDay(d, day))) {
    return Colors.deepPurple;
  }

  if (fertileDays.any((d) => isSameDay(d, day))) {
    return Colors.pink.shade200;
  }

  if (predictedDays.any((d) => isSameDay(d, day))) {
    return Colors.purple.shade100;
  }

  return null;
}

  // 🔥 STRICT MARKING LOGIC
  Future<void> markPeriod(DateTime day) async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return;

  DateTime today = DateTime.now();

  // ❌ BLOCK FUTURE
  if (day.isAfter(today)) return;

  // ❌ BLOCK BASELINE AREA
  if (baselineLastDate != null &&
      day.isBefore(baselineLastDate!)) {
    return;
  }

  // 🔥 NORMALIZE DAY (IMPORTANT)
  day = DateTime(day.year, day.month, day.day);

  // 🔥 CHECK ALREADY MARKED
  bool exists = markedPeriodDays.any((d) => isSameDay(d, day));

  if (exists) {
    // ❌ REMOVE (allow unmark)
    final snap = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('cycle_logs')
        .where("date", isEqualTo: day.toIso8601String())
        .get();

    for (var d in snap.docs) {
      await d.reference.delete();
    }
  } else {
    // 🔥 CONTINUITY CHECK

    if (markedPeriodDays.isNotEmpty) {
      DateTime last = markedPeriodDays.last;

      int diff = day.difference(last).inDays;

      // ❌ BLOCK RANDOM GAP MARKING
      if (diff > 1 && diff < 25) {
        return; // user skipped day → block
      }
    }

    // ✅ SAVE
    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('cycle_logs')
        .add({
      "date": day.toIso8601String(),
      "is_period": true,
    });
  }

  loadUserData();
}

  String getPhase() {
    if (ovulationDay == null) return "";
    return selectedDay.isBefore(ovulationDay!)
        ? "Follicular"
        : "Luteal";
  }

  @override
  Widget build(BuildContext context) {

    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    int daysInMonth =
        DateUtils.getDaysInMonth(selectedMonth.year, selectedMonth.month);

    int firstWeekday =
        DateTime(selectedMonth.year, selectedMonth.month, 1).weekday % 7;

    DateTime nextPeriod =
        lastPeriodDate!.add(Duration(days: cycleLength));

    return Scaffold(
      backgroundColor: const Color(0xFFF6F1FA),

      appBar: AppBar(
        title: const Text("Cycle Tracker"),
        backgroundColor: Colors.white,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(15),
        child: Column(
          children: [

            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedMonth = DateTime(
                              selectedMonth.year,
                              selectedMonth.month - 1,
                            );
                          });
                        },
                        child: const Icon(Icons.arrow_back_ios),
                      ),

                      Column(
                        children: [
                          Text(
                            "${_monthName(selectedMonth.month)} ${selectedMonth.year}",
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            "Current Phase: ${getPhase()}",
                            style: const TextStyle(color: Colors.purple),
                          ),
                        ],
                      ),

                      GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedMonth = DateTime(
                              selectedMonth.year,
                              selectedMonth.month + 1,
                            );
                          });
                        },
                        child: const Icon(Icons.arrow_forward_ios),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  GridView.builder(
  shrinkWrap: true,
  physics: const NeverScrollableScrollPhysics(),
  itemCount: daysInMonth + firstWeekday,
  gridDelegate:
      const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7),
  itemBuilder: (context, index) {

    if (index < firstWeekday) {
      return const SizedBox();
    }

    int dayNumber = index - firstWeekday + 1;

    DateTime day = DateTime(
      selectedMonth.year,
      selectedMonth.month,
      dayNumber,
    );

    Color? fill = getColor(day);

    // 🔥 STATE DETECTION
    DateTime today = DateTime.now();

    bool isFuture = day.isAfter(today);

    bool isLocked = baselineLastDate != null &&
    day.isBefore(
      baselineLastDate!.add(Duration(days: periodLength))
    );

    bool isMarked =
        markedPeriodDays.any((d) => isSameDay(d, day));

    bool isClickable = !isFuture && !isLocked;

    return GestureDetector(
      onTap: isClickable
          ? () {
              markPeriod(day);
              setState(() => selectedDay = day);
            }
          : null,

      child: Container(
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: fill,
          shape: BoxShape.circle,
        ),

        child: Stack(
          alignment: Alignment.center,
          children: [

            // 🔥 DAY TEXT (DIM IF LOCKED/FUTURE)
            Text(
              "$dayNumber",
              style: TextStyle(
                color: fill != null
                    ? Colors.white
                    : (isClickable ? Colors.black : Colors.grey),
              ),
            ),

            // 🔴 OVULATION RING
            if (ovulationDay != null &&
                isSameDay(day, ovulationDay!))
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.red, width: 2),
                ),
              ),

            // 🔒 LOCK OVERLAY (BASELINE)
            if (isLocked)
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.6),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.lock,
                  size: 12,
                  color: Colors.grey,
                ),
              ),

            // 🚫 FUTURE OVERLAY
            if (isFuture)
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.7),
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  },
),

                  const SizedBox(height: 10),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: const [
                      Legend(color: Colors.deepPurple, text: "PERIOD"),
                      Legend(color: Colors.pink, text: "FERTILE"),
                      Legend(color: Colors.red, text: "OVULATION"),
                      Legend(color: Colors.grey, text: "PREDICTED"),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFB39DDB), Color(0xFFF48FB1)],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  const Text(
                    "Next Period Expected",
                    style: TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    "${_monthName(nextPeriod.month)} ${nextPeriod.day}",
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: statCard("Average Cycle", "$cycleLength Days"),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: statCard("Average Length", "$periodLength Days"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget statCard(String title, String value) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          Text(title, style: const TextStyle(fontSize: 12)),
          const SizedBox(height: 5),
          Text(value,
              style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  String _monthName(int month) {
    const months = [
      "", "January", "February", "March", "April",
      "May", "June", "July", "August",
      "September", "October", "November", "December"
    ];
    return months[month];
  }
}

class Legend extends StatelessWidget {
  final Color color;
  final String text;

  const Legend({super.key, required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(radius: 4, backgroundColor: color),
        const SizedBox(width: 5),
        Text(text, style: const TextStyle(fontSize: 10)),
      ],
    );
  }
}