import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_settings.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String surname = '';
  String name = '';
  String patronymic = '';
  String age = '';

  // Notification settings are intentionally kept as they were.
  bool lowBatteryNotification = true;
  bool connectionNotification = true;
  bool electrodeNotification = true;

  AppSettingsController get settings => AppSettingsController.instance;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      surname = prefs.getString('surname') ?? '';
      name = prefs.getString('name') ?? '';
      patronymic = prefs.getString('patronymic') ?? '';
      age = prefs.getString('age') ?? '';
      lowBatteryNotification = prefs.getBool('lowBatteryNotification') ?? true;
      connectionNotification = prefs.getBool('connectionNotification') ?? true;
      electrodeNotification = prefs.getBool('electrodeNotification') ?? true;
    });
  }

  String get fullName => [
    surname,
    name,
    patronymic,
  ].where((part) => part.trim().isNotEmpty).join(' ');

  Future<void> _editPatientData() async {
    final surnameController = TextEditingController(text: surname);
    final nameController = TextEditingController(text: name);
    final patronymicController = TextEditingController(text: patronymic);
    final ageController = TextEditingController(text: age);

    final shouldSave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(tr('Данные пациента')),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: surnameController,
                decoration: InputDecoration(labelText: tr('Фамилия')),
              ),
              TextField(
                controller: nameController,
                decoration: InputDecoration(labelText: tr('Имя')),
              ),
              TextField(
                controller: patronymicController,
                decoration: InputDecoration(labelText: tr('Отчество')),
              ),
              TextField(
                controller: ageController,
                decoration: InputDecoration(labelText: tr('Возраст')),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(tr('Отмена')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(tr('Сохранить')),
          ),
        ],
      ),
    );

    if (shouldSave != true) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('surname', surnameController.text.trim());
    await prefs.setString('name', nameController.text.trim());
    await prefs.setString('patronymic', patronymicController.text.trim());
    await prefs.setString('age', ageController.text.trim());
    if (!mounted) return;
    setState(() {
      surname = surnameController.text.trim();
      name = nameController.text.trim();
      patronymic = patronymicController.text.trim();
      age = ageController.text.trim();
    });
  }

  String get themeLabel => switch (settings.themeMode) {
    ThemeMode.light => tr('Светлая'),
    ThemeMode.dark => tr('Тёмная'),
    ThemeMode.system => tr('Системная'),
  };

  Future<bool> _confirmPermissionRevoke() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        content: Text(tr('Вы уверены, что хотите отозвать разрешение?')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(tr('Отмена')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(tr('Подтвердить')),
          ),
        ],
      ),
    );

    return confirmed == true;
  }

  Future<void> _setPermissionToggle({
    required bool value,
    required String preferenceKey,
    required void Function(bool value) updateState,
  }) async {
    if (!value) {
      final confirmed = await _confirmPermissionRevoke();
      if (!confirmed) return;
    }

    setState(() => updateState(value));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(preferenceKey, value);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: settings,
      builder: (context, _) => Scaffold(
        appBar: AppBar(title: Text(tr('Настройки'))),
        body: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            _section(tr('Внешний вид')),
            ListTile(
              leading: const Icon(Icons.palette),
              title: Text(tr('Тема приложения')),
              subtitle: Text(themeLabel),
              trailing: const Icon(Icons.chevron_right),
              onTap: _showThemeDialog,
            ),
            const Divider(),
            _section(tr('Язык')),
            ListTile(
              leading: const Icon(Icons.language),
              title: Text(tr('Язык приложения')),
              subtitle: Text(languageName(settings.languageCode)),
              trailing: const Icon(Icons.chevron_right),
              onTap: _showLanguageDialog,
            ),
            const Divider(),
            _section(tr('Доступность')),
            SwitchListTile(
              secondary: const Icon(Icons.text_fields),
              title: Text(tr('Режим для слабовидящих')),
              subtitle: Text(tr('Увеличивает текст во всём приложении')),
              value: settings.largeFontMode,
              onChanged: settings.setLargeFontMode,
            ),
            const Divider(),
            _section(tr('Пациент')),
            ListTile(
              leading: const Icon(Icons.person),
              title: Text(tr('ФИО')),
              subtitle: Text(fullName.isEmpty ? tr('Не указано') : fullName),
            ),
            ListTile(
              leading: const Icon(Icons.cake),
              title: Text(tr('Возраст')),
              subtitle: Text(age.isEmpty ? tr('Не указан') : age),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: OutlinedButton.icon(
                onPressed: _editPatientData,
                icon: const Icon(Icons.edit),
                label: Text(tr('Редактировать данные пациента')),
              ),
            ),
            const Divider(),
            // The notification section below retains the original behavior.
            _section(tr('Уведомления')),
            SwitchListTile(
              title: Text(tr('Низкий заряд')),
              value: lowBatteryNotification,
              onChanged: (value) => _setPermissionToggle(
                value: value,
                preferenceKey: 'lowBatteryNotification',
                updateState: (newValue) => lowBatteryNotification = newValue,
              ),
            ),
            SwitchListTile(
              title: Text(tr('Потеря связи')),
              value: connectionNotification,
              onChanged: (value) => _setPermissionToggle(
                value: value,
                preferenceKey: 'connectionNotification',
                updateState: (newValue) => connectionNotification = newValue,
              ),
            ),
            SwitchListTile(
              title: Text(tr('Потеря контакта электродов')),
              value: electrodeNotification,
              onChanged: (value) => _setPermissionToggle(
                value: value,
                preferenceKey: 'electrodeNotification',
                updateState: (newValue) => electrodeNotification = newValue,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _section(String title) => ListTile(
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
  );

  Future<void> _showThemeDialog() async {
    final selected = await showDialog<ThemeMode>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: Text(tr('Выберите тему')),
        children: ThemeMode.values.map((mode) {
          final label = switch (mode) {
            ThemeMode.light => tr('Светлая'),
            ThemeMode.dark => tr('Тёмная'),
            ThemeMode.system => tr('Системная'),
          };
          final icon = switch (mode) {
            ThemeMode.light => Icons.light_mode,
            ThemeMode.dark => Icons.dark_mode,
            ThemeMode.system => Icons.phone_android,
          };
          return ListTile(
            title: Text(label),
            leading: Icon(icon),
            trailing: settings.themeMode == mode
                ? const Icon(Icons.check)
                : null,
            onTap: () => Navigator.pop(dialogContext, mode),
          );
        }).toList(),
      ),
    );
    if (selected != null) await settings.setThemeMode(selected);
  }

  Future<void> _showLanguageDialog() async {
    final selected = await showDialog<String>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: Text(tr('Выберите язык')),
        children: supportedAppLanguages.entries
            .map(
              (entry) => ListTile(
                title: Text(entry.value),
                leading: const Icon(Icons.language),
                trailing: settings.languageCode == entry.key
                    ? const Icon(Icons.check)
                    : null,
                onTap: () => Navigator.pop(dialogContext, entry.key),
              ),
            )
            .toList(),
      ),
    );
    if (selected != null) await settings.setLanguage(selected);
  }
}
