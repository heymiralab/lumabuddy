import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const LumaApp());
}

class LumaApp extends StatelessWidget {
  const LumaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: PetScreen(),
    );
  }
}

class PetScreen extends StatefulWidget {
  const PetScreen({super.key});

  @override
  State<PetScreen> createState() => _PetScreenState();
}

class _PetScreenState extends State<PetScreen> {
  int hunger = 80;
  int mood = 80;
  int energy = 80;
  DateTime lastUpdate = DateTime.now();

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();
    hunger = prefs.getInt('hunger') ?? 80;
    mood = prefs.getInt('mood') ?? 80;
    energy = prefs.getInt('energy') ?? 80;
    lastUpdate =
        DateTime.tryParse(prefs.getString('lastUpdate') ?? '') ??
            DateTime.now();

    applyDecay();
  }

  void applyDecay() {
    final now = DateTime.now();
    final minutes = now.difference(lastUpdate).inMinutes;

    if (minutes > 10) {
      final decay = minutes ~/ 10;
      hunger -= decay * 2;
      mood -= decay * 1;
      energy -= decay * 1;
    }

    hunger = hunger.clamp(0, 100);
    mood = mood.clamp(0, 100);
    energy = energy.clamp(0, 100);

    lastUpdate = now;
    saveData();
  }

  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setInt('hunger', hunger);
    prefs.setInt('mood', mood);
    prefs.setInt('energy', energy);
    prefs.setString('lastUpdate', lastUpdate.toIso8601String());
  }

  void feed() {
    setState(() {
      hunger += 15;
      hunger = hunger.clamp(0, 100);
      saveData();
    });
  }

  void play() {
    setState(() {
      mood += 15;
      energy -= 5;
      energy = energy.clamp(0, 100);
      saveData();
    });
  }

  void sleep() {
    setState(() {
      energy += 20;
      energy = energy.clamp(0, 100);
      saveData();
    });
  }

  String getEmoji() {
    if (hunger < 20 || mood < 20) return "😢";
    if (hunger > 80 && mood > 80) return "✨";
    return "🫧";
  }

  Widget statBar(String label, int value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("$label: $value"),
        LinearProgressIndicator(value: value / 100),
        const SizedBox(height: 10),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    applyDecay();

    return Scaffold(
      appBar: AppBar(title: const Text("LumaBuddy")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(getEmoji(), style: const TextStyle(fontSize: 80)),
            const SizedBox(height: 20),
            statBar("Hunger", hunger),
            statBar("Mood", mood),
            statBar("Energy", energy),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                ElevatedButton(onPressed: feed, child: const Text("Feed")),
                ElevatedButton(onPressed: play, child: const Text("Play")),
                ElevatedButton(onPressed: sleep, child: const Text("Sleep")),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
