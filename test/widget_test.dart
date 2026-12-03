import 'package:flutter_test/flutter_test.dart';
import 'package:ecg_app/ecg_event.dart';
import 'package:ecg_app/app_settings.dart';
import 'package:ecg_app/heart_monitor.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('event JSON round trip preserves editable fields', () {
    final event = EcgEvent(
      id: '1',
      type: 'chestPain',
      start: DateTime(2026, 6, 21, 10, 30),
      end: DateTime(2026, 6, 21, 10, 45),
      comment: 'Test comment',
    );

    final restored = EcgEvent.fromJson(event.toJson());

    expect(restored.id, event.id);
    expect(restored.type, event.type);
    expect(restored.start, event.start);
    expect(restored.end, event.end);
    expect(restored.comment, event.comment);
  });

  test('legacy event is migrated without losing its note', () {
    final event = EcgEvent.fromLegacy('21.06.2026 14:05:10\nСтарая заметка', 0);

    expect(event.start, DateTime(2026, 6, 21, 14, 5, 10));
    expect(event.customTitle, 'Старая заметка');
    expect(event.type, 'other');
  });

  test('heart monitor respects refractory period', () {
    final monitor = HeartMonitor(250);

    monitor.processSample(1.2, time: 0.30);
    monitor.processSample(1.2, time: 0.40);
    expect(monitor.heartRate, 0);

    monitor.processSample(1.2, time: 0.55);
    expect(monitor.heartRate, 240); // 60 seconds / 0.25 seconds between peaks.
  });

  test('heart monitor detects extreme tachycardia', () {
    final monitor = HeartMonitor(250);

    for (var i = 1; i <= 18; i++) {
      monitor.processSample(1.2, time: i * 0.35);
    }

    expect(monitor.tachycardiaAlarm, isTrue);
  });

  test('heart monitor detects extreme bradycardia', () {
    final monitor = HeartMonitor(250);

    for (var i = 1; i <= 6; i++) {
      monitor.processSample(1.2, time: i * 1.7);
    }

    expect(monitor.bradycardiaAlarm, isTrue);
  });

  test('all selectable languages translate the settings title', () async {
    SharedPreferences.setMockInitialValues({});
    final settings = AppSettingsController.instance;
    const expected = {
      'ru': 'Настройки',
      'en': 'Settings',
      'de': 'Einstellungen',
      'it': 'Impostazioni',
      'sr': 'Подешавања',
    };

    for (final entry in expected.entries) {
      await settings.setLanguage(entry.key);
      expect(tr('Настройки'), entry.value);
    }
    await settings.setLanguage('ru');
  });

  test('instruction paragraphs do not fall back to English', () async {
    SharedPreferences.setMockInitialValues({});
    final settings = AppSettingsController.instance;
    const paragraphs = [
      'Выберите неповреждённый участок кожи. При необходимости аккуратно удалите волосы в местах установки электродов, очистите кожу и полностью высушите её перед приклеиванием.',
      'Разместите электроды как на картинке: правый — под правой ключицей, левый — под левой, средний — с правой стороны рёбер ниже грудных мышц. Плотно прижмите каждый электрод на 10–15 секунд.',
      'Убедитесь, что центральный модуль закреплён на патче. Нажмите и удерживайте кнопку питания, пока индикатор не загорится или не начнёт мигать.',
      'Включите Bluetooth на телефоне. При первом запуске разрешите приложению поиск устройств поблизости. На Android также может потребоваться разрешение на геолокацию.',
      'Откройте экран «Главная» и нажмите «Выбрать устройство». Дождитесь окончания поиска, затем нажмите на название вашего ЭКГ-регистратора в появившемся списке.',
      'На экране «Главная» статус должен измениться на «Подключено». Ниже находятся заряд батареи, состояние связи, график ЭКГ и показатель ЧСС.',
      'На главном экране нажмите «Отметить событие», выберите тип, дату и время. Для необычного симптома выберите «Другое» и опишите произошедшее. Все записи находятся на экране «События».',
      '«Главная» — подключение и текущая ЭКГ. «События» — симптомы и заметки. «Профиль» — данные пациента. «Инструкция» — эта памятка. «Настройки» — язык, тема, крупный шрифт и данные пациента.',
      'Выберите необходимую инструкцию',
      'Отклеился электрод',
      'Во время мониторирования приложение обнаружило нарушение контакта одного из электродов с кожей.',
      'Потеря сигнала может быть связана с нарушением контакта электродов.',
      'Заряд аккумулятора устройства приближается к критическому уровню.',
      'Свободное место для записи данных отсутствует. Для продолжения записи необходимо освободить память.',
    ];

    await settings.setLanguage('en');
    final english = paragraphs.map(tr).toList();
    for (final language in ['de', 'it', 'sr']) {
      await settings.setLanguage(language);
      for (var i = 0; i < paragraphs.length; i++) {
        expect(tr(paragraphs[i]), isNot(english[i]));
      }
    }
    await settings.setLanguage('ru');
  });
}
