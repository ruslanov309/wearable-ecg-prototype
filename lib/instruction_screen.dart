import 'package:flutter/material.dart';

import 'app_bottom_navigation.dart';
import 'app_settings.dart';
import 'events_screen.dart';
import 'main.dart';
import 'profile_screen.dart';
import 'settings_screen.dart';

enum InstructionScenario { electrode, battery, memory, signal }

class InstructionStep {
  const InstructionStep({
    required this.title,
    required this.heading,
    required this.description,
    required this.tip,
    required this.asset,
  });

  final String title;
  final String heading;
  final String description;
  final String tip;
  final String asset;
}

class InstructionScenarioInfo {
  const InstructionScenarioInfo({
    required this.scenario,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.steps,
  });

  final InstructionScenario scenario;
  final String title;
  final String subtitle;
  final IconData icon;
  final List<InstructionStep> steps;
}

const _electrodeSteps = [
  InstructionStep(
    title: 'Отклеился электрод',
    heading: 'Обнаружено отклеивание электрода',
    description:
        'Во время мониторирования приложение обнаружило нарушение контакта одного из электродов с кожей.',
    tip: 'Не снимайте остальные электроды.',
    asset: 'assets/instructions/electrode_1.png',
  ),
  InstructionStep(
    title: 'Отклеился электрод',
    heading: 'Проверьте место крепления',
    description:
        'Осмотрите места крепления электродов, убедитесь, что патч не повреждён.',
    tip: 'Проверьте отсутствие загрязнений и влаги вблизи и под электродами.',
    asset: 'assets/instructions/electrode_2.png',
  ),
  InstructionStep(
    title: 'Отклеился электрод',
    heading: 'Подготовьте кожу',
    description:
        'При необходимости очистите и высушите участок кожи перед повторным креплением электрода.',
    tip: 'Не используйте жирные кремы и лосьоны.',
    asset: 'assets/instructions/electrode_3.png',
  ),
  InstructionStep(
    title: 'Отклеился электрод',
    heading: 'Закрепите электрод',
    description:
        'Плотно прижмите электрод к коже и удерживайте на протяжении 5–10 секунд.',
    tip: 'Убедитесь, что края электрода полностью прилегают к коже.',
    asset: 'assets/instructions/electrode_4.png',
  ),
  InstructionStep(
    title: 'Отклеился электрод',
    heading: 'Схема расположения электродов',
    description:
        'Если электрод был снят полностью, установите его согласно схеме размещения.',
    tip: 'Соблюдайте исходное расположение всех электродов.',
    asset: 'assets/instructions/electrode_5.png',
  ),
];

const _signalSteps = [
  InstructionStep(
    title: 'Потеря сигнала',
    heading: 'Потерян сигнал',
    description: 'Приложение не получает данные от устройства мониторирования.',
    tip: 'Сохраняйте спокойствие и выполните следующие действия.',
    asset: 'assets/instructions/signal_1.png',
  ),
  InstructionStep(
    title: 'Потеря сигнала',
    heading: 'Проверьте расстояние',
    description: 'Убедитесь, что смартфон находится рядом с устройством.',
    tip: 'Рекомендуемое расстояние — до 10 метров.',
    asset: 'assets/instructions/signal_2.png',
  ),
  InstructionStep(
    title: 'Потеря сигнала',
    heading: 'Проверьте Bluetooth',
    description: 'Убедитесь, что Bluetooth включён на смартфоне.',
    tip: 'Не отключайте Bluetooth во время мониторирования.',
    asset: 'assets/instructions/signal_3.png',
  ),
  InstructionStep(
    title: 'Потеря сигнала',
    heading: 'Проверьте электроды',
    description:
        'Потеря сигнала может быть связана с нарушением контакта электродов.',
    tip: 'При необходимости воспользуйтесь инструкцией «Отклеился электрод».',
    asset: 'assets/instructions/signal_4.png',
  ),
  InstructionStep(
    title: 'Потеря сигнала',
    heading: 'Повторное подключение',
    description:
        'Перейдите на экран подключения и выполните повторное соединение с устройством.',
    tip: 'Дождитесь сообщения об успешном подключении.',
    asset: 'assets/instructions/signal_5.png',
  ),
];

const _batterySteps = [
  InstructionStep(
    title: 'Низкий заряд',
    heading: 'Низкий уровень заряда',
    description:
        'Заряд аккумулятора устройства приближается к критическому уровню.',
    tip: 'Подготовьте зарядное устройство заранее.',
    asset: 'assets/instructions/battery_1.png',
  ),
  InstructionStep(
    title: 'Низкий заряд',
    heading: 'Подключите зарядное устройство',
    description: 'Подключите прибор к комплектному зарядному устройству.',
    tip: 'Используйте только рекомендованный адаптер питания.',
    asset: 'assets/instructions/battery_2.png',
  ),
  InstructionStep(
    title: 'Низкий заряд',
    heading: 'Продолжайте мониторирование',
    description:
        'Во время зарядки устройство может продолжать регистрацию данных.',
    tip: 'Не отключайте электроды во время зарядки.',
    asset: 'assets/instructions/battery_3.png',
  ),
  InstructionStep(
    title: 'Низкий заряд',
    heading: 'Контроль заряда',
    description:
        'После подключения убедитесь, что индикатор зарядки отображается корректно.',
    tip: 'При отсутствии индикации проверьте кабель и источник питания.',
    asset: 'assets/instructions/battery_4.png',
  ),
];

const _memorySteps = [
  InstructionStep(
    title: 'Закончилась память прибора',
    heading: 'Память устройства заполнена',
    description:
        'Свободное место для записи данных отсутствует. Для продолжения записи необходимо освободить память.',
    tip: 'Не отключайте прибор до завершения передачи данных.',
    asset: 'assets/instructions/memory_1.png',
  ),
  InstructionStep(
    title: 'Закончилась память прибора',
    heading: 'Выполните передачу данных',
    description:
        'Подключите устройство к приложению и начните передачу сохранённых записей.',
    tip: 'Убедитесь в стабильном Bluetooth-соединении.',
    asset: 'assets/instructions/memory_2.png',
  ),
  InstructionStep(
    title: 'Закончилась память прибора',
    heading: 'Очистка памяти',
    description:
        'После успешной передачи данных память устройства может быть очищена автоматически.',
    tip: 'Проверьте сохранение записи перед удалением.',
    asset: 'assets/instructions/memory_3.png',
  ),
  InstructionStep(
    title: 'Закончилась память прибора',
    heading: 'Возобновление работы',
    description:
        'После освобождения памяти устройство готово к дальнейшей регистрации сигнала.',
    tip: 'Проверьте доступный объём памяти в приложении.',
    asset: 'assets/instructions/memory_4.png',
  ),
];

const _scenarios = [
  InstructionScenarioInfo(
    scenario: InstructionScenario.electrode,
    title: 'Отклеился электрод',
    subtitle: 'Посмотреть инструкцию по установке',
    icon: Icons.sensors_off_outlined,
    steps: _electrodeSteps,
  ),
  InstructionScenarioInfo(
    scenario: InstructionScenario.battery,
    title: 'Низкий заряд',
    subtitle: 'Что делать при низком заряде',
    icon: Icons.battery_alert_outlined,
    steps: _batterySteps,
  ),
  InstructionScenarioInfo(
    scenario: InstructionScenario.memory,
    title: 'Закончилась память прибора',
    subtitle: 'Что делать при заполнении памяти устройства',
    icon: Icons.storage_outlined,
    steps: _memorySteps,
  ),
  InstructionScenarioInfo(
    scenario: InstructionScenario.signal,
    title: 'Потеря сигнала',
    subtitle: 'Что делать при потере сигнала',
    icon: Icons.bluetooth_disabled_outlined,
    steps: _signalSteps,
  ),
];

class InstructionScreen extends StatelessWidget {
  const InstructionScreen({super.key});

  void _openSection(BuildContext context, int index) {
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
    } else if (index == 3) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const ProfileScreen()),
      );
    } else if (index == 4) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const SettingsScreen()),
      );
    }
  }

  void _openScenario(BuildContext context, InstructionScenarioInfo scenario) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => InstructionFlowScreen(info: scenario)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(tr('Инструкция')),
        backgroundColor: Color(0xFF3478F6),
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
        children: [
          Text(
            tr('Выберите необходимую инструкцию'),
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            tr('Основные инструкции'),
            style: theme.textTheme.bodyLarge?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          for (final scenario in _scenarios) ...[
            _InstructionChoiceCard(
              title: tr(scenario.title),
              subtitle: tr(scenario.subtitle),
              icon: scenario.icon,
              onTap: () => _openScenario(context, scenario),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: 2,
        onSelected: (index) => _openSection(context, index),
      ),
    );
  }
}

class InstructionFlowScreen extends StatefulWidget {
  const InstructionFlowScreen({super.key, required this.info});

  final InstructionScenarioInfo info;

  @override
  State<InstructionFlowScreen> createState() => _InstructionFlowScreenState();
}

class _InstructionFlowScreenState extends State<InstructionFlowScreen> {
  final PageController _pageController = PageController();
  int _page = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goTo(int page) {
    _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final steps = widget.info.steps;
    return Scaffold(
      appBar: AppBar(
        title: Text(tr('Инструкция')),
        backgroundColor: Color(0xFF3478F6),
        foregroundColor: Colors.white,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 6),
            child: Text(
              tr(widget.info.title),
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: colors.onSurfaceVariant),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            child: Row(
              children: List.generate(
                steps.length,
                (index) => Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    height: 7,
                    margin: EdgeInsets.only(
                      right: index == steps.length - 1 ? 0 : 7,
                    ),
                    decoration: BoxDecoration(
                      color: index <= _page
                          ? Color(0xFF3478F6)
                          : colors.outlineVariant,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: steps.length,
              onPageChanged: (value) => setState(() => _page = value),
              itemBuilder: (context, index) => _StepCard(
                step: steps[index],
                number: index + 1,
                total: steps.length,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _page == 0 ? null : () => _goTo(_page - 1),
                    icon: const Icon(Icons.arrow_back),
                    label: Text(tr('Назад')),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () {
                      if (_page < steps.length - 1) {
                        _goTo(_page + 1);
                      } else {
                        Navigator.pop(context);
                      }
                    },
                    iconAlignment: IconAlignment.end,
                    icon: Icon(
                      _page == steps.length - 1
                          ? Icons.check
                          : Icons.arrow_forward,
                    ),
                    label: Text(
                      tr(_page == steps.length - 1 ? 'Готово' : 'Далее'),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: Color(0xFF3478F6),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InstructionChoiceCard extends StatelessWidget {
  const _InstructionChoiceCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card(
      elevation: 3,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: Color(0xFF3478F6).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: Color(0xFF3478F6), size: 30),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: colors.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({
    required this.step,
    required this.number,
    required this.total,
  });

  final InstructionStep step;
  final int number;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Card(
        elevation: 3,
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(
                tr(step.title),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Chip(
                label: Text(
                  '${tr('Шаг')} $number ${tr('из')} $total',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                backgroundColor: Color(0xFF3478F6),
                side: BorderSide.none,
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  color: colors.surfaceContainerHighest.withValues(alpha: 0.35),
                  child: Image.asset(
                    step.asset,
                    fit: BoxFit.contain,
                    semanticLabel: tr(step.heading),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                tr(step.heading),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                tr(step.description),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge,
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Color(0xFF3478F6).withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Color(0xFF3478F6).withValues(alpha: 0.18),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.info_outline, color: Color(0xFF3478F6)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tr('Совет'),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 3),
                          Text(tr(step.tip)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
