import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_settings.dart';
import 'patient_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  bool _showIntro = false;
  bool _changingLanguage = false;

  Future<void> _selectLanguage(String code) async {
    if (_changingLanguage) return;
    setState(() => _changingLanguage = true);
    await AppSettingsController.instance.setLanguage(code);
    await Future<void>.delayed(const Duration(milliseconds: 180));
    if (!mounted) return;
    setState(() {
      _showIntro = true;
      _changingLanguage = false;
    });
  }

  Future<void> _continue() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboardingComplete', true);
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 600),
        pageBuilder: (_, animation, secondaryAnimation) =>
            const PatientScreen(),
        transitionsBuilder: (_, animation, secondaryAnimation, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF3478F6).withValues(alpha: 0.18),
              colors.surface,
              colors.surface,
            ],
          ),
        ),
        child: SafeArea(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 700),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) {
              final slide = Tween<Offset>(
                begin: const Offset(0.05, 0),
                end: Offset.zero,
              ).animate(animation);
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(position: slide, child: child),
              );
            },
            child: _showIntro
                ? _IntroPage(
                    key: const ValueKey('intro'),
                    onContinue: _continue,
                  )
                : _LanguagePage(
                    key: const ValueKey('languages'),
                    busy: _changingLanguage,
                    onSelected: _selectLanguage,
                  ),
          ),
        ),
      ),
    );
  }
}

class _LanguagePage extends StatelessWidget {
  const _LanguagePage({
    super.key,
    required this.busy,
    required this.onSelected,
  });

  final bool busy;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 700),
      tween: Tween(begin: 0, end: 1),
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 18 * (1 - value)),
          child: child,
        ),
      ),
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 34,
                  backgroundColor: Color(0xFF3478F6),
                  child: Icon(Icons.language, size: 38, color: Colors.white),
                ),
                const SizedBox(height: 20),
                Text(
                  tr('Выберите язык'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  tr('Язык можно изменить позже в настройках'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: 26),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: supportedAppLanguages.entries.map((entry) {
                      final selected =
                          AppSettingsController.instance.languageCode ==
                          entry.key;
                      return ListTile(
                        enabled: !busy,
                        leading: Text(
                          _flag(entry.key),
                          style: const TextStyle(fontSize: 27),
                        ),
                        title: Text(
                          entry.value,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        trailing: selected
                            ? const Icon(
                                Icons.check_circle,
                                color: Color(0xFF3478F6),
                              )
                            : const Icon(Icons.chevron_right),
                        onTap: () => onSelected(entry.key),
                      );
                    }).toList(),
                  ),
                ),
                if (busy) ...[
                  const SizedBox(height: 20),
                  const CircularProgressIndicator(),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _flag(String code) => switch (code) {
    'en' => '🇬🇧',
    'de' => '🇩🇪',
    'it' => '🇮🇹',
    'sr' => '🇷🇸',
    _ => '🇷🇺',
  };
}

class _IntroPage extends StatelessWidget {
  const _IntroPage({super.key, required this.onContinue});

  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Column(
                    children: [
                      TweenAnimationBuilder<double>(
                        duration: const Duration(milliseconds: 900),
                        curve: Curves.easeOutBack,
                        tween: Tween(begin: 0.72, end: 1),
                        builder: (context, value, child) => Opacity(
                          opacity: value.clamp(0, 1),
                          child: Transform.scale(scale: value, child: child),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(36),
                          child: Image.asset(
                            'assets/app_logo.png',
                            width: 270,
                            height: 270,
                            fit: BoxFit.cover,
                            semanticLabel: tr('Логотип приложения'),
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      Text(
                        tr('Добро пожаловать!'),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        tr(
                          'Данное приложение разработано в рамках прохождения практики в ООО «Компания Нео» студентами СПбГЭТУ «ЛЭТИ»',
                        ),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onContinue,
              iconAlignment: IconAlignment.end,
              icon: const Icon(Icons.arrow_forward),
              label: Text(tr('Далее')),
              style: FilledButton.styleFrom(
                backgroundColor: Color(0xFF3478F6),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
