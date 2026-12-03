import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'main.dart';
import 'app_settings.dart';

class PatientScreen extends StatefulWidget {
  const PatientScreen({super.key});

  @override
  State<PatientScreen> createState() => _PatientScreenState();
}

class _PatientScreenState extends State<PatientScreen> {
  final surnameController = TextEditingController();
  final nameController = TextEditingController();
  final patronymicController = TextEditingController();
  final ageController = TextEditingController();

  Future<void> savePatientData() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('surname', surnameController.text);

    await prefs.setString('name', nameController.text);

    await prefs.setString('patronymic', patronymicController.text);

    await prefs.setString('age', ageController.text);

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const MainScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(tr('Данные пациента')),
        backgroundColor: Color(0xFF3478F6),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: surnameController,
              decoration: InputDecoration(
                labelText: tr('Фамилия'),
                focusedBorder: const OutlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFF3478F6), width: 2),
                ),
                enabledBorder: const OutlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFF3478F6), width: 1),
                ),
                labelStyle: const TextStyle(color: Color(0xFF3478F6)),
              ),
            ),

            const SizedBox(height: 16),

            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: tr('Имя'),
                focusedBorder: const OutlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFF3478F6), width: 2),
                ),
                enabledBorder: const OutlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFF3478F6), width: 1),
                ),
                labelStyle: const TextStyle(color: Color(0xFF3478F6)),
              ),
            ),

            const SizedBox(height: 16),

            TextField(
              controller: patronymicController,
              decoration: InputDecoration(
                labelText: tr('Отчество'),
                focusedBorder: const OutlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFF3478F6), width: 2),
                ),
                enabledBorder: const OutlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFF3478F6), width: 1),
                ),
                labelStyle: const TextStyle(color: Color(0xFF3478F6)),
              ),
            ),

            const SizedBox(height: 16),

            TextField(
              controller: ageController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: tr('Возраст'),
                focusedBorder: const OutlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFF3478F6), width: 2),
                ),
                enabledBorder: const OutlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFF3478F6), width: 1),
                ),
                labelStyle: const TextStyle(color: Color(0xFF3478F6)),
              ),
            ),

            const SizedBox(height: 24),

            ElevatedButton(
              onPressed: savePatientData,
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF3478F6),
                foregroundColor: Colors.white,
              ),
              child: Text(tr('Продолжить')),
            ),
          ],
        ),
      ),
    );
  }
}
