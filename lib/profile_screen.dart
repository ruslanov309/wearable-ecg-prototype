import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_settings.dart';
import 'app_bottom_navigation.dart';
import 'events_screen.dart';
import 'main.dart';
import 'settings_screen.dart';
import 'instruction_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String surname = "";
  String name = "";
  String patronymic = "";
  String age = "";

  @override
  void initState() {
    super.initState();
    loadPatientData();
  }

  Future<void> loadPatientData() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      surname = prefs.getString('surname') ?? "";
      name = prefs.getString('name') ?? "";
      patronymic = prefs.getString('patronymic') ?? "";
      age = prefs.getString('age') ?? "";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(tr("Профиль пациента")),
        backgroundColor: Color(0xFF3478F6),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr("Пациент"),
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF3478F6),
                ),
              ),
              const SizedBox(height: 20),

              // Блок для фамилии
              _buildInfoCard(label: tr("Фамилия"), value: surname),
              const SizedBox(height: 12),

              // Блок для имени
              _buildInfoCard(label: tr("Имя"), value: name),
              const SizedBox(height: 12),

              // Блок для отчества
              _buildInfoCard(label: tr("Отчество"), value: patronymic),
              const SizedBox(height: 12),

              // Блок для возраста
              _buildInfoCard(
                label: tr("Возраст"),
                value: age.isEmpty ? "" : age,
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: 3,
        onSelected: (index) {
          if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const MainScreen()),
            );
          } else if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const EventsScreen()),
            );
          } else if (index == 2) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const InstructionScreen()),
            );
          } else if (index == 4) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            );
          }
        },
      ),
    );
  }

  Widget _buildInfoCard({required String label, required String value}) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border.all(color: Color(0xFF3478F6), width: 2),
        borderRadius: BorderRadius.circular(12),
        color: Theme.of(context).colorScheme.surface,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF3478F6),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              value.isEmpty ? tr("Не указано") : value,
              style: TextStyle(
                fontSize: 18,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
