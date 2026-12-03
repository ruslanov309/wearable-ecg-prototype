import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettingsController extends ChangeNotifier {
  AppSettingsController._();

  static final instance = AppSettingsController._();

  ThemeMode themeMode = ThemeMode.system;
  String languageCode = 'ru';
  bool largeFontMode = false;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    themeMode = switch (prefs.getString('themeMode')) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    final savedLanguage = prefs.getString('language');
    languageCode = switch (savedLanguage) {
      'English' || 'en' => 'en',
      'Deutsch' || 'de' => 'de',
      'Italiano' || 'it' => 'it',
      'Српски' || 'sr' => 'sr',
      _ => 'ru',
    };
    largeFontMode = prefs.getBool('largeFontMode') ?? false;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode value) async {
    themeMode = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('themeMode', value.name);
  }

  Future<void> setLanguage(String value) async {
    languageCode = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', value);
  }

  Future<void> setLargeFontMode(bool value) async {
    largeFontMode = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('largeFontMode', value);
  }
}

const supportedAppLanguages = <String, String>{
  'ru': 'Русский',
  'en': 'English',
  'de': 'Deutsch',
  'it': 'Italiano',
  'sr': 'Српски',
};

String languageName(String code) => supportedAppLanguages[code] ?? 'Русский';

const Map<String, String> _english = {
  'Настройки': 'Settings',
  'Внешний вид': 'Appearance',
  'Тема приложения': 'App theme',
  'Системная': 'System',
  'Светлая': 'Light',
  'Тёмная': 'Dark',
  'Выберите тему': 'Choose theme',
  'Язык': 'Language',
  'Язык приложения': 'App language',
  'Русский': 'Russian',
  'Выберите язык': 'Choose language',
  'Язык можно изменить позже в настройках':
      'You can change the language later in Settings',
  'Доступность': 'Accessibility',
  'Режим для слабовидящих': 'Large text for low vision',
  'Увеличивает текст во всём приложении': 'Increases text throughout the app',
  'Пациент': 'Patient',
  'ФИО': 'Full name',
  'Возраст': 'Age',
  'Не указано': 'Not specified',
  'Не указан': 'Not specified',
  'Редактировать данные пациента': 'Edit patient details',
  'Данные пациента': 'Patient details',
  'Сохранить': 'Save',
  'Отмена': 'Cancel',
  'Главная': 'Home',
  'События': 'Events',
  'Профиль': 'Profile',
  'История записей': 'Recording history',
  'Поиск...': 'Searching...',
  'Выбрать устройство': 'Select device',
  'Статус устройства': 'Device status',
  'Последнее значение ЭКГ': 'Latest ECG value',
  'ИДЕТ ЗАПИСЬ': 'RECORDING',
  'Батарея': 'Battery',
  'Связь': 'Connection',
  'Подключено': 'Connected',
  'Нет связи': 'Disconnected',
  'ЧСС': 'Heart rate',
  'уд/мин': 'bpm',
  'ОТМЕТИТЬ СОБЫТИЕ': 'ADD EVENT',
  'ИСТОРИЯ ЗАПИСЕЙ': 'RECORDING HISTORY',
  'ОТПРАВИТЬ ВРАЧУ': 'SEND TO DOCTOR',
  'Профиль пациента': 'Patient profile',
  'Фамилия': 'Last name',
  'Имя': 'First name',
  'Отчество': 'Middle name',
  'Продолжить': 'Continue',
  'Событий пока нет': 'No events yet',
  'Новое событие': 'New event',
  'Введите описание события': 'Enter event description',
  'Закрыть': 'Close',
  'Повторить': 'Retry',
  'Устройство не выбрано': 'No device selected',
  "Нажмите 'Выбрать устройство'": "Tap 'Select device'",
  'Поиск устройств...': 'Searching for devices...',
  'Устройства не найдены': 'No devices found',
  'Попробуйте повторить поиск': 'Try searching again',
  'Без имени': 'Unnamed',
  'Выберите устройство': 'Select device',
  'Ошибка подключения': 'Connection error',
  'Устройство отключено': 'Device disconnected',
  'Ошибка сервисов': 'Service discovery error',
  'Ошибка электродов': 'Electrode error',
  'Возможно один или несколько электродов отключены.':
      'One or more electrodes may be disconnected.',
  'Информация о записи': 'Recording information',
  'Детали записи': 'Recording details',
  'Начало': 'Start',
  'Конец': 'End',
  'Файл': 'File',
  'Тип': 'Type',
  'Длительность': 'Duration',
  'Количество точек': 'Data points',
  'Не завершена': 'Not finished',
  'Bluetooth': 'Bluetooth',
  'Оффлайн': 'Offline',
  'Мин': 'Min',
  'Макс': 'Max',
  'Среднее': 'Average',
  'Записи BLE': 'BLE recordings',
  'Записи без Bluetooth': 'Recordings without Bluetooth',
  'Точек данных': 'Data points',
  'Нет записей': 'No recordings',
  'Не найдена характеристика для данных': 'Data characteristic not found',
  'Получение данных...': 'Receiving data...',
  'Ошибка настройки данных': 'Data setup error',
  'Повторное подключение...': 'Reconnecting...',
  'Ожидание устройства...': 'Waiting for device...',
  'Добавить событие': 'Add event',
  'Редактировать событие': 'Edit event',
  'Тип события': 'Event type',
  'Физическая активность': 'Physical activity',
  'Боль в груди': 'Chest pain',
  'Приём лекарств': 'Medication taken',
  'Головокружение': 'Dizziness',
  'Одышка': 'Shortness of breath',
  'Другое': 'Other',
  'Своё событие': 'Custom event',
  'Например: слабость или сердцебиение':
      'For example: weakness or palpitations',
  'Время события': 'Event time',
  'Добавить время окончания': 'Add end time',
  'Удалить время окончания': 'Remove end time',
  'Комментарий (необязательно)': 'Comment (optional)',
  'Опишите, что вы чувствовали': 'Describe how you felt',
  'Опишите, что произошло': 'Describe what happened',
  'Время окончания не может быть раньше начала':
      'End time cannot be earlier than start time',
  'СОХРАНИТЬ СОБЫТИЕ': 'SAVE EVENT',
  'СОХРАНИТЬ ИЗМЕНЕНИЯ': 'SAVE CHANGES',
  'Удерживайте для редактирования': 'Press and hold to edit',
  'Инструкция': 'Guide',
  'Как работать с оборудованием': 'How to use the equipment',
  'Шаг': 'Step',
  'из': 'of',
  'Назад': 'Back',
  'Далее': 'Next',
  'Готово': 'Done',
  'Совет': 'Tip',
  'Расположение электродов на груди': 'Electrode placement on the chest',
  'Установка патча': 'Patch placement',
  'Наклейте патч на грудь': 'Place the patch on your chest',
  'Разместите электроды как на картинке: правый — под правой ключицей, левый — под левой, средний — с правой стороны рёбер ниже грудных мышц. Плотно прижмите каждый электрод на 10–15 секунд.':
      'Place the electrodes as shown: right under the right collarbone, left under the left collarbone, and middle on the right side below the chest muscles. Press each electrode firmly for 10–15 seconds.',
  'Кожа должна быть чистой и сухой. Крем или влага ухудшают контакт электродов.':
      'Skin must be clean and dry. Cream or moisture can weaken electrode contact.',
  'Включение устройства': 'Turning on the device',
  'Включите ЭКГ-регистратор': 'Turn on the ECG recorder',
  'Убедитесь, что центральный модуль закреплён на патче. Нажмите и удерживайте кнопку питания, пока индикатор не загорится или не начнёт мигать.':
      'Make sure the central module is attached to the patch. Press and hold the power button until the indicator lights up or starts blinking.',
  'Перед длительной записью проверьте заряд устройства. Его уровень отображается на главном экране.':
      'Check the battery before a long recording. Its level is shown on the Home screen.',
  'Подготовка телефона': 'Preparing the phone',
  'Включите Bluetooth': 'Turn on Bluetooth',
  'Включите Bluetooth на телефоне. При первом запуске разрешите приложению поиск устройств поблизости. На Android также может потребоваться разрешение на геолокацию.':
      'Turn on Bluetooth. On first launch, allow the app to find nearby devices. Android may also request location permission.',
  'Держите телефон рядом с устройством во время первого подключения.':
      'Keep the phone close to the device during the first connection.',
  'Подключение': 'Connection',
  'Откройте экран «Главная» и нажмите «Выбрать устройство». Дождитесь окончания поиска, затем нажмите на название вашего ЭКГ-регистратора в появившемся списке.':
      'Open Home and tap Select device. Wait for the scan to finish, then tap your ECG recorder in the list.',
  'Если устройство не найдено, убедитесь, что оно включено, и запустите поиск повторно.':
      'If the device is not found, make sure it is powered on and search again.',
  'Проверка сигнала': 'Checking the signal',
  'Убедитесь, что запись началась': 'Make sure recording has started',
  'На экране «Главная» статус должен измениться на «Подключено». Ниже находятся заряд батареи, состояние связи, график ЭКГ и показатель ЧСС.':
      'On Home, the status should change to Connected. Below it are battery level, connection status, ECG graph, and heart rate.',
  'Если график отсутствует или появляется ошибка электродов, повторно прижмите электроды к коже.':
      'If there is no graph or an electrode error appears, press the electrodes against the skin again.',
  'Отмечайте изменения самочувствия': 'Record changes in how you feel',
  'На главном экране нажмите «Отметить событие», выберите тип, дату и время. Для необычного симптома выберите «Другое» и опишите произошедшее. Все записи находятся на экране «События».':
      'On Home, tap Add event and select its type, date, and time. Choose Other for an unusual symptom and describe it. All entries are on the Events screen.',
  'Для изменения события удерживайте его карточку: откроется форма редактирования даты, времени и заметки.':
      'Press and hold an event card to edit its date, time, and note.',
  'Разделы приложения': 'App sections',
  'Где находятся данные': 'Where to find your data',
  '«Главная» — подключение, текущая ЭКГ и история записей. «События» — симптомы и заметки. «Профиль» — данные пациента. «Инструкция» — эта памятка. «Настройки» — язык, тема, крупный шрифт и данные пациента.':
      'Home contains connection, live ECG, and recording history. Events contains symptoms and notes. Profile contains patient details. Guide is this walkthrough. Settings contains language, theme, large text, and patient details.',
  'Историю сеансов ЭКГ можно открыть кнопкой «История записей» или значком часов вверху главного экрана.':
      'Open ECG session history with the Recording history button or the clock icon at the top of Home.',
  'Добро пожаловать!': 'Welcome!',
  'Логотип приложения': 'App logo',
  'Данное приложение разработано в рамках прохождения практики в ООО «Компания Нео» студентами СПбГЭТУ «ЛЭТИ»':
      'This application was developed during an internship at OOO “Company Neo” by students of ETU “LETI”.',
  'Подготовка кожи': 'Skin preparation',
  'Подготовьте место установки': 'Prepare the application area',
  'Выберите неповреждённый участок кожи. При необходимости аккуратно удалите волосы в местах установки электродов, очистите кожу и полностью высушите её перед приклеиванием.':
      'Choose an area of intact skin. If necessary, carefully remove hair where the electrodes will be placed, clean the skin, and dry it completely before application.',
  'Не устанавливайте электроды на раздражённую или повреждённую кожу. При появлении выраженного раздражения прекратите использование.':
      'Do not place electrodes on irritated or damaged skin. Stop use if significant irritation develops.',
  '«Главная» — подключение и текущая ЭКГ. «События» — симптомы и заметки. «Профиль» — данные пациента. «Инструкция» — эта памятка. «Настройки» — язык, тема, крупный шрифт и данные пациента.':
      'Home contains connection and live ECG. Events contains symptoms and notes. Profile contains patient details. Guide is this walkthrough. Settings contains language, theme, large text, and patient details.',
  'Перед началом измерения проверьте заряд устройства, качество контакта электродов и статус подключения.':
      'Before recording, check the battery, electrode contact quality, and connection status.',
  'Выберите раздел инструкции': 'Choose a guide section',
  'Сначала подготовьте тело, затем подготовьте и установите патч.':
      'Prepare the body first, then prepare and place the patch.',
  'Подготовка тела к наклейке': 'Body preparation before application',
  'Очистка кожи, проверка места установки и подготовка к электродам.':
      'Skin cleaning, checking the application area, and preparing for electrodes.',
  'Заряд, установка патча, контроль электродов и действия при отклеивании.':
      'Charging, patch placement, electrode checks, and what to do if an electrode comes loose.',
  'Подготовка тела': 'Body preparation',
  'Выберите место наклейки': 'Choose the application area',
  'Осмотрите кожу в местах крепления электродов. Она должна быть целой: без раздражения, ранок, выраженного покраснения и повреждений.':
      'Inspect the skin where the electrodes will attach. It should be intact: no irritation, wounds, strong redness, or damage.',
  'Если кожа раздражена или повреждена, не наклеивайте электроды на этот участок.':
      'If the skin is irritated or damaged, do not place electrodes on that area.',
  'Удалите волосы при необходимости': 'Remove hair if needed',
  'Если волосы мешают плотному контакту электрода с кожей, аккуратно удалите их в зоне приклеивания.':
      'If hair prevents firm electrode contact with the skin, carefully remove it from the application area.',
  'Не используйте агрессивные средства перед наклейкой: они могут вызвать раздражение кожи.':
      'Do not use harsh products before application: they may irritate the skin.',
  'Очистите и высушите кожу': 'Clean and dry the skin',
  'Протрите место установки сухой чистой салфеткой. На коже не должно быть крема, пота, влаги или масла.':
      'Wipe the application area with a clean dry wipe. There should be no cream, sweat, moisture, or oil on the skin.',
  'Хорошо высушенная кожа помогает электродам держаться стабильнее и улучшает качество сигнала.':
      'Well-dried skin helps electrodes stay more stable and improves signal quality.',
  'Проверьте готовность': 'Check readiness',
  'Перед наклейкой убедитесь, что кожа сухая, а все зоны контакта электродов подготовлены.':
      'Before application, make sure the skin is dry and all electrode contact areas are prepared.',
  'После подготовки лучше сразу переходить к установке патча, чтобы кожа не успела вспотеть.':
      'After preparation, it is better to place the patch right away so the skin does not become sweaty.',
  'Проверьте заряд устройства': 'Check the device charge',
  'Перед началом мониторирования убедитесь, что устройство заряжено и готово к работе.':
      'Before monitoring, make sure the device is charged and ready to use.',
  'При низком заряде заранее подключите устройство к зарядному устройству.':
      'If the charge is low, connect the device to the charger in advance.',
  'Подключите зарядное устройство': 'Connect the charger',
  'Если заряд низкий, подключите кабель питания и дождитесь достаточного уровня заряда.':
      'If the charge is low, connect the power cable and wait until the charge level is sufficient.',
  'Используйте только рекомендованный зарядный кабель.':
      'Use only the recommended charging cable.',
  'Плотно закрепите электроды': 'Attach the electrodes firmly',
  'Плотно прижмите каждый электрод к коже и удерживайте 10–15 секунд, чтобы контакт был надёжным.':
      'Press each electrode firmly against the skin and hold it for 10–15 seconds for reliable contact.',
  'Убедитесь, что края электродов полностью прилегают к коже.':
      'Make sure the electrode edges fully adhere to the skin.',
  'Продолжайте мониторирование': 'Continue monitoring',
  'После установки не отсоединяйте электроды во время записи и следите за статусом подключения на главном экране.':
      'After placement, do not detach the electrodes during recording and watch the connection status on the Home screen.',
  'Не отключайте устройство и электроды во время записи.':
      'Do not disconnect the device or electrodes during recording.',
  'Если электрод отклеился': 'If an electrode comes loose',
  'Остановите движение, проверьте место крепления и при необходимости снова прижмите электрод к коже.':
      'Stop moving, check the attachment area, and press the electrode back onto the skin if needed.',
  'Не снимайте все электроды сразу: сначала попробуйте восстановить контакт проблемного электрода.':
      'Do not remove all electrodes at once: first try to restore contact for the problem electrode.',
  "Выберите необходимую инструкцию": "Choose the needed instruction",
  "Основные инструкции": "Main instructions",
  "Отклеился электрод": "Electrode came loose",
  "Посмотреть инструкцию по установке": "View placement instructions",
  "Низкий заряд": "Low battery",
  "Что делать при низком заряде": "What to do when the battery is low",
  "Закончилась память прибора": "Device memory is full",
  "Что делать при заполнении памяти устройства":
      "What to do when device memory is full",
  "Потеря сигнала": "Signal loss",
  "Что делать при потере сигнала": "What to do when signal is lost",
  "Обнаружено отклеивание электрода": "Loose electrode detected",
  "Во время мониторирования приложение обнаружило нарушение контакта одного из электродов с кожей.":
      "During monitoring, the app detected poor contact between one electrode and the skin.",
  "Не снимайте остальные электроды.": "Do not remove the other electrodes.",
  "Проверьте место крепления": "Check the attachment area",
  "Осмотрите места крепления электродов, убедитесь, что патч не повреждён.":
      "Inspect the electrode attachment areas and make sure the patch is not damaged.",
  "Проверьте отсутствие загрязнений и влаги вблизи и под электродами.":
      "Check that there is no dirt or moisture near or under the electrodes.",
  "Подготовьте кожу": "Prepare the skin",
  "При необходимости очистите и высушите участок кожи перед повторным креплением электрода.":
      "If needed, clean and dry the skin area before reattaching the electrode.",
  "Не используйте жирные кремы и лосьоны.":
      "Do not use oily creams or lotions.",
  "Закрепите электрод": "Attach the electrode",
  "Плотно прижмите электрод к коже и удерживайте на протяжении 5–10 секунд.":
      "Press the electrode firmly against the skin and hold it for 5-10 seconds.",
  "Схема расположения электродов": "Electrode placement diagram",
  "Если электрод был снят полностью, установите его согласно схеме размещения.":
      "If the electrode was completely removed, place it according to the diagram.",
  "Соблюдайте исходное расположение всех электродов.":
      "Keep the original placement of all electrodes.",
  "Потерян сигнал": "Signal lost",
  "Приложение не получает данные от устройства мониторирования.":
      "The app is not receiving data from the monitoring device.",
  "Сохраняйте спокойствие и выполните следующие действия.":
      "Stay calm and follow these steps.",
  "Проверьте расстояние": "Check the distance",
  "Убедитесь, что смартфон находится рядом с устройством.":
      "Make sure the smartphone is close to the device.",
  "Рекомендуемое расстояние — до 10 метров.":
      "Recommended distance is up to 10 meters.",
  "Проверьте Bluetooth": "Check Bluetooth",
  "Убедитесь, что Bluetooth включён на смартфоне.":
      "Make sure Bluetooth is enabled on the smartphone.",
  "Не отключайте Bluetooth во время мониторирования.":
      "Do not turn off Bluetooth during monitoring.",
  "Проверьте электроды": "Check the electrodes",
  "Потеря сигнала может быть связана с нарушением контакта электродов.":
      "Signal loss may be caused by poor electrode contact.",
  "При необходимости воспользуйтесь инструкцией «Отклеился электрод».":
      "If needed, use the Electrode came loose instruction.",
  "Повторное подключение": "Reconnect",
  "Перейдите на экран подключения и выполните повторное соединение с устройством.":
      "Go to the connection screen and reconnect to the device.",
  "Дождитесь сообщения об успешном подключении.":
      "Wait for the successful connection message.",
  "Низкий уровень заряда": "Low charge level",
  "Заряд аккумулятора устройства приближается к критическому уровню.":
      "The device battery is approaching a critical level.",
  "Подготовьте зарядное устройство заранее.": "Prepare the charger in advance.",
  "Подключите прибор к комплектному зарядному устройству.":
      "Connect the device to the included charger.",
  "Используйте только рекомендованный адаптер питания.":
      "Use only the recommended power adapter.",
  "Во время зарядки устройство может продолжать регистрацию данных.":
      "The device can continue recording data while charging.",
  "Не отключайте электроды во время зарядки.":
      "Do not disconnect the electrodes while charging.",
  "Контроль заряда": "Charge check",
  "После подключения убедитесь, что индикатор зарядки отображается корректно.":
      "After connecting, make sure the charging indicator is displayed correctly.",
  "При отсутствии индикации проверьте кабель и источник питания.":
      "If there is no indication, check the cable and power source.",
  "Память устройства заполнена": "Device memory is full",
  "Свободное место для записи данных отсутствует. Для продолжения записи необходимо освободить память.":
      "There is no free space for recording data. Free memory is required to continue recording.",
  "Не отключайте прибор до завершения передачи данных.":
      "Do not disconnect the device until data transfer is complete.",
  "Выполните передачу данных": "Transfer the data",
  "Подключите устройство к приложению и начните передачу сохранённых записей.":
      "Connect the device to the app and start transferring saved recordings.",
  "Убедитесь в стабильном Bluetooth-соединении.":
      "Make sure the Bluetooth connection is stable.",
  "Очистка памяти": "Memory cleanup",
  "После успешной передачи данных память устройства может быть очищена автоматически.":
      "After successful data transfer, device memory can be cleared automatically.",
  "Проверьте сохранение записи перед удалением.":
      "Check that the recording is saved before deletion.",
  "Возобновление работы": "Resuming operation",
  "После освобождения памяти устройство готово к дальнейшей регистрации сигнала.":
      "After memory is freed, the device is ready to continue signal recording.",
  "Проверьте доступный объём памяти в приложении.":
      "Check the available memory amount in the app.",
  "Низкий заряд аккумулятора": "Low device battery",
  "Заряд устройства менее 20%": "Device battery is below 20%",
  "Уведомления ЭКГ": "ECG notifications",
  "Асистолия": "Asystole",
  "Нет R-пиков 4 секунды или более.": "No R-peaks for 4 seconds or longer.",
  "Экстремальная брадикардия": "Extreme bradycardia",
  "ЧСС ниже 40 уд/мин в течение 5 последовательных ударов.":
      "Heart rate below 40 bpm for 5 consecutive beats.",
  "Экстремальная тахикардия": "Extreme tachycardia",
  "ЧСС выше 140 уд/мин в течение 17 последовательных ударов.":
      "Heart rate above 140 bpm for 17 consecutive beats.",
};

const Map<String, String> _german = {
  'Настройки': 'Einstellungen',
  'Внешний вид': 'Darstellung',
  'Тема приложения': 'App-Design',
  'Системная': 'System',
  'Светлая': 'Hell',
  'Тёмная': 'Dunkel',
  'Выберите тему': 'Design auswählen',
  'Язык': 'Sprache',
  'Язык приложения': 'App-Sprache',
  'Выберите язык': 'Sprache auswählen',
  'Язык можно изменить позже в настройках':
      'Die Sprache kann später in den Einstellungen geändert werden',
  'Доступность': 'Barrierefreiheit',
  'Режим для слабовидящих': 'Große Schrift',
  'Увеличивает текст во всём приложении':
      'Vergrößert den Text in der gesamten App',
  'Пациент': 'Patient',
  'ФИО': 'Vollständiger Name',
  'Возраст': 'Alter',
  'Не указано': 'Nicht angegeben',
  'Не указан': 'Nicht angegeben',
  'Редактировать данные пациента': 'Patientendaten bearbeiten',
  'Данные пациента': 'Patientendaten',
  'Фамилия': 'Nachname',
  'Имя': 'Vorname',
  'Отчество': 'Vatersname',
  'Сохранить': 'Speichern',
  'Отмена': 'Abbrechen',
  'Продолжить': 'Weiter',
  'Главная': 'Start',
  'События': 'Ereignisse',
  'Профиль': 'Profil',
  'Инструкция': 'Anleitung',
  'История записей': 'Aufzeichnungsverlauf',
  'Поиск...': 'Suche...',
  'Выбрать устройство': 'Gerät auswählen',
  'Статус устройства': 'Gerätestatus',
  'Последнее значение ЭКГ': 'Letzter EKG-Wert',
  'ИДЕТ ЗАПИСЬ': 'AUFZEICHNUNG',
  'Батарея': 'Akku',
  'Связь': 'Verbindung',
  'Подключено': 'Verbunden',
  'Повторное подключение...': 'Erneute Verbindung...',
  'Ожидание устройства...': 'Warten auf das Gerät...',
  'Нет связи': 'Nicht verbunden',
  'ЧСС': 'Herzfrequenz',
  'уд/мин': 'bpm',
  'ОТМЕТИТЬ СОБЫТИЕ': 'EREIGNIS HINZUFÜGEN',
  'ИСТОРИЯ ЗАПИСЕЙ': 'AUFZEICHNUNGSVERLAUF',
  'ОТПРАВИТЬ ВРАЧУ': 'AN ARZT SENDEN',
  'Профиль пациента': 'Patientenprofil',
  'Событий пока нет': 'Noch keine Ereignisse',
  'Добавить событие': 'Ereignis hinzufügen',
  'Редактировать событие': 'Ereignis bearbeiten',
  'Тип события': 'Ereignistyp',
  'Физическая активность': 'Körperliche Aktivität',
  'Боль в груди': 'Brustschmerz',
  'Приём лекарств': 'Medikamenteneinnahme',
  'Головокружение': 'Schwindel',
  'Одышка': 'Atemnot',
  'Другое': 'Sonstiges',
  'Своё событие': 'Eigenes Ereignis',
  'Время события': 'Ereigniszeit',
  'Начало': 'Beginn',
  'Конец': 'Ende',
  'Добавить время окончания': 'Endzeit hinzufügen',
  'Комментарий (необязательно)': 'Kommentar (optional)',
  'Опишите, что вы чувствовали': 'Beschreiben Sie, wie Sie sich fühlten',
  'СОХРАНИТЬ СОБЫТИЕ': 'EREIGNIS SPEICHERN',
  'СОХРАНИТЬ ИЗМЕНЕНИЯ': 'ÄNDERUNGEN SPEICHERN',
  'Удерживайте для редактирования': 'Zum Bearbeiten gedrückt halten',
  'Как работать с оборудованием': 'Verwendung des Geräts',
  'Шаг': 'Schritt',
  'из': 'von',
  'Назад': 'Zurück',
  'Далее': 'Weiter',
  'Готово': 'Fertig',
  'Совет': 'Tipp',
  'Уведомления': 'Benachrichtigungen',
  'Низкий заряд': 'Niedriger Akkustand',
  'Потеря связи': 'Verbindung verloren',
  'Потеря контакта электродов': 'Elektrodenkontakt verloren',
  'Добро пожаловать!': 'Willkommen!',
  'Логотип приложения': 'App-Logo',
  'Данное приложение разработано в рамках прохождения практики в ООО «Компания Нео» студентами СПбГЭТУ «ЛЭТИ»':
      'Diese Anwendung wurde im Rahmen eines Praktikums bei OOO „Company Neo“ von Studierenden der ETU „LETI“ entwickelt.',
  'Подготовка кожи': 'Haut vorbereiten',
  'Подготовьте место установки': 'Bereiten Sie die Anbringungsstelle vor',
  'Выберите неповреждённый участок кожи. При необходимости аккуратно удалите волосы в местах установки электродов, очистите кожу и полностью высушите её перед приклеиванием.':
      'Wählen Sie eine unverletzte Hautstelle. Entfernen Sie bei Bedarf vorsichtig die Haare an den Elektrodenstellen, reinigen Sie die Haut und trocknen Sie sie vor dem Aufkleben vollständig.',
  'Не устанавливайте электроды на раздражённую или повреждённую кожу. При появлении выраженного раздражения прекратите использование.':
      'Bringen Sie Elektroden nicht auf gereizter oder verletzter Haut an. Beenden Sie die Anwendung bei deutlicher Hautreizung.',
  'Установка патча': 'Patch anbringen',
  'Наклейте патч на грудь': 'Kleben Sie das Patch auf die Brust',
  'Разместите электроды как на картинке: правый — под правой ключицей, левый — под левой, средний — с правой стороны рёбер ниже грудных мышц. Плотно прижмите каждый электрод на 10–15 секунд.':
      'Platzieren Sie die Elektroden wie abgebildet: rechts unter dem rechten Schlüsselbein, links unter dem linken und die mittlere rechts unterhalb der Brustmuskulatur. Drücken Sie jede Elektrode 10–15 Sekunden fest an.',
  'Кожа должна быть чистой и сухой. Крем или влага ухудшают контакт электродов.':
      'Die Haut muss sauber und trocken sein. Creme oder Feuchtigkeit verschlechtern den Elektrodenkontakt.',
  'Включение устройства': 'Gerät einschalten',
  'Включите ЭКГ-регистратор': 'Schalten Sie den EKG-Rekorder ein',
  'Убедитесь, что центральный модуль закреплён на патче. Нажмите и удерживайте кнопку питания, пока индикатор не загорится или не начнёт мигать.':
      'Stellen Sie sicher, dass das Zentralmodul am Patch befestigt ist. Halten Sie die Einschalttaste gedrückt, bis die Anzeige leuchtet oder blinkt.',
  'Перед длительной записью проверьте заряд устройства. Его уровень отображается на главном экране.':
      'Prüfen Sie vor einer längeren Aufzeichnung den Akkustand. Er wird auf dem Startbildschirm angezeigt.',
  'Подготовка телефона': 'Telefon vorbereiten',
  'Включите Bluetooth': 'Bluetooth einschalten',
  'Включите Bluetooth на телефоне. При первом запуске разрешите приложению поиск устройств поблизости. На Android также может потребоваться разрешение на геолокацию.':
      'Aktivieren Sie Bluetooth am Telefon. Erlauben Sie der App beim ersten Start die Suche nach Geräten in der Nähe. Unter Android kann zusätzlich die Standortberechtigung erforderlich sein.',
  'Держите телефон рядом с устройством во время первого подключения.':
      'Halten Sie das Telefon bei der ersten Verbindung in der Nähe des Geräts.',
  'Подключение': 'Verbindung',
  'Откройте экран «Главная» и нажмите «Выбрать устройство». Дождитесь окончания поиска, затем нажмите на название вашего ЭКГ-регистратора в появившемся списке.':
      'Öffnen Sie den Startbildschirm und tippen Sie auf „Gerät auswählen“. Warten Sie auf das Ende der Suche und wählen Sie Ihren EKG-Rekorder aus der Liste.',
  'Если устройство не найдено, убедитесь, что оно включено, и запустите поиск повторно.':
      'Wenn das Gerät nicht gefunden wird, prüfen Sie, ob es eingeschaltet ist, und starten Sie die Suche erneut.',
  'Проверка сигнала': 'Signal prüfen',
  'Убедитесь, что запись началась': 'Prüfen Sie, ob die Aufzeichnung läuft',
  'На экране «Главная» статус должен измениться на «Подключено». Ниже находятся заряд батареи, состояние связи, график ЭКГ и показатель ЧСС.':
      'Auf dem Startbildschirm muss der Status zu „Verbunden“ wechseln. Darunter werden Akkustand, Verbindung, EKG-Kurve und Herzfrequenz angezeigt.',
  'Если график отсутствует или появляется ошибка электродов, повторно прижмите электроды к коже.':
      'Wenn keine Kurve erscheint oder ein Elektrodenfehler gemeldet wird, drücken Sie die Elektroden erneut an die Haut.',
  'Отмечайте изменения самочувствия': 'Veränderungen des Befindens festhalten',
  'На главном экране нажмите «Отметить событие», выберите тип, дату и время. Для необычного симптома выберите «Другое» и опишите произошедшее. Все записи находятся на экране «События».':
      'Tippen Sie auf dem Startbildschirm auf „Ereignis hinzufügen“ und wählen Sie Typ, Datum und Uhrzeit. Wählen Sie bei ungewöhnlichen Symptomen „Sonstiges“ und beschreiben Sie das Ereignis. Alle Einträge finden Sie unter „Ereignisse“.',
  'Для изменения события удерживайте его карточку: откроется форма редактирования даты, времени и заметки.':
      'Halten Sie eine Ereigniskarte gedrückt, um Datum, Uhrzeit und Notiz zu bearbeiten.',
  'Разделы приложения': 'Bereiche der App',
  'Где находятся данные': 'Wo Sie Ihre Daten finden',
  '«Главная» — подключение и текущая ЭКГ. «События» — симптомы и заметки. «Профиль» — данные пациента. «Инструкция» — эта памятка. «Настройки» — язык, тема, крупный шрифт и данные пациента.':
      'Start enthält Verbindung und aktuelles EKG. Ereignisse enthält Symptome und Notizen. Profil enthält Patientendaten. Anleitung ist diese Einführung. Einstellungen enthält Sprache, Design, große Schrift und Patientendaten.',
  'Перед началом измерения проверьте заряд устройства, качество контакта электродов и статус подключения.':
      'Prüfen Sie vor der Messung Akkustand, Elektrodenkontakt und Verbindungsstatus.',
  'Выберите раздел инструкции': 'Wählen Sie einen Anleitungsbereich',
  'Сначала подготовьте тело, затем подготовьте и установите патч.':
      'Bereiten Sie zuerst die Haut vor, dann den Patch und seine Platzierung.',
  'Подготовка тела к наклейке': 'Körpervorbereitung vor dem Aufkleben',
  'Очистка кожи, проверка места установки и подготовка к электродам.':
      'Haut reinigen, Anbringungsstelle prüfen und für Elektroden vorbereiten.',
  'Заряд, установка патча, контроль электродов и действия при отклеивании.':
      'Laden, Patch anbringen, Elektroden prüfen und Vorgehen beim Ablösen.',
  'Подготовка тела': 'Körpervorbereitung',
  'Выберите место наклейки': 'Wählen Sie die Klebestelle',
  'Осмотрите кожу в местах крепления электродов. Она должна быть целой: без раздражения, ранок, выраженного покраснения и повреждений.':
      'Prüfen Sie die Haut an den Elektrodenstellen. Sie sollte intakt sein: ohne Reizung, Wunden, starke Rötung oder Schäden.',
  'Если кожа раздражена или повреждена, не наклеивайте электроды на этот участок.':
      'Wenn die Haut gereizt oder beschädigt ist, kleben Sie dort keine Elektroden auf.',
  'Удалите волосы при необходимости': 'Entfernen Sie Haare bei Bedarf',
  'Если волосы мешают плотному контакту электрода с кожей, аккуратно удалите их в зоне приклеивания.':
      'Wenn Haare den festen Kontakt der Elektrode mit der Haut stören, entfernen Sie sie vorsichtig im Klebebereich.',
  'Не используйте агрессивные средства перед наклейкой: они могут вызвать раздражение кожи.':
      'Verwenden Sie vor dem Aufkleben keine aggressiven Mittel: Sie können die Haut reizen.',
  'Очистите и высушите кожу': 'Reinigen und trocknen Sie die Haut',
  'Протрите место установки сухой чистой салфеткой. На коже не должно быть крема, пота, влаги или масла.':
      'Wischen Sie die Stelle mit einem sauberen trockenen Tuch ab. Auf der Haut dürfen kein Creme, Schweiß, Feuchtigkeit oder Öl sein.',
  'Хорошо высушенная кожа помогает электродам держаться стабильнее и улучшает качество сигнала.':
      'Gut getrocknete Haut hilft den Elektroden stabiler zu haften und verbessert die Signalqualität.',
  'Проверьте готовность': 'Bereitschaft prüfen',
  'Перед наклейкой убедитесь, что кожа сухая, а все зоны контакта электродов подготовлены.':
      'Stellen Sie vor dem Aufkleben sicher, dass die Haut trocken und alle Kontaktzonen vorbereitet sind.',
  'После подготовки лучше сразу переходить к установке патча, чтобы кожа не успела вспотеть.':
      'Nach der Vorbereitung sollte der Patch direkt angebracht werden, damit die Haut nicht schwitzt.',
  'Проверьте заряд устройства': 'Prüfen Sie den Akkustand',
  'Перед началом мониторирования убедитесь, что устройство заряжено и готово к работе.':
      'Stellen Sie vor dem Monitoring sicher, dass das Gerät geladen und einsatzbereit ist.',
  'При низком заряде заранее подключите устройство к зарядному устройству.':
      'Bei niedrigem Akkustand schließen Sie das Gerät rechtzeitig an das Ladegerät an.',
  'Подключите зарядное устройство': 'Schließen Sie das Ladegerät an',
  'Если заряд низкий, подключите кабель питания и дождитесь достаточного уровня заряда.':
      'Wenn der Akkustand niedrig ist, schließen Sie das Kabel an und warten Sie auf ausreichende Ladung.',
  'Используйте только рекомендованный зарядный кабель.':
      'Verwenden Sie nur das empfohlene Ladekabel.',
  'Плотно закрепите электроды': 'Befestigen Sie die Elektroden fest',
  'Плотно прижмите каждый электрод к коже и удерживайте 10–15 секунд, чтобы контакт был надёжным.':
      'Drücken Sie jede Elektrode fest auf die Haut und halten Sie sie 10–15 Sekunden für sicheren Kontakt.',
  'Убедитесь, что края электродов полностью прилегают к коже.':
      'Achten Sie darauf, dass die Elektrodenkanten vollständig an der Haut anliegen.',
  'Продолжайте мониторирование': 'Monitoring fortsetzen',
  'После установки не отсоединяйте электроды во время записи и следите за статусом подключения на главном экране.':
      'Nach dem Anbringen die Elektroden während der Aufzeichnung nicht lösen und den Verbindungsstatus auf dem Startbildschirm beachten.',
  'Не отключайте устройство и электроды во время записи.':
      'Trennen Sie Gerät und Elektroden während der Aufzeichnung nicht.',
  'Если электрод отклеился': 'Wenn sich eine Elektrode löst',
  'Остановите движение, проверьте место крепления и при необходимости снова прижмите электрод к коже.':
      'Halten Sie kurz inne, prüfen Sie die Stelle und drücken Sie die Elektrode bei Bedarf wieder auf die Haut.',
  'Не снимайте все электроды сразу: сначала попробуйте восстановить контакт проблемного электрода.':
      'Entfernen Sie nicht alle Elektroden zugleich: Versuchen Sie zuerst, den Kontakt der problematischen Elektrode wiederherzustellen.',
  "Выберите необходимую инструкцию": "Wählen Sie die benötigte Anleitung",
  "Основные инструкции": "Hauptanleitungen",
  "Отклеился электрод": "Elektrode hat sich gelöst",
  "Посмотреть инструкцию по установке": "Anleitung zur Platzierung ansehen",
  "Что делать при низком заряде": "Was bei niedrigem Akkustand zu tun ist",
  "Закончилась память прибора": "Gerätespeicher ist voll",
  "Что делать при заполнении памяти устройства":
      "Was bei vollem Gerätespeicher zu tun ist",
  "Потеря сигнала": "Signalverlust",
  "Что делать при потере сигнала": "Was bei Signalverlust zu tun ist",
  "Обнаружено отклеивание электрода": "Gelöste Elektrode erkannt",
  "Во время мониторирования приложение обнаружило нарушение контакта одного из электродов с кожей.":
      "Während des Monitorings hat die App einen schlechten Kontakt einer Elektrode mit der Haut erkannt.",
  "Не снимайте остальные электроды.":
      "Entfernen Sie die übrigen Elektroden nicht.",
  "Проверьте место крепления": "Befestigungsstelle prüfen",
  "Осмотрите места крепления электродов, убедитесь, что патч не повреждён.":
      "Prüfen Sie die Elektrodenstellen und stellen Sie sicher, dass der Patch nicht beschädigt ist.",
  "Проверьте отсутствие загрязнений и влаги вблизи и под электродами.":
      "Prüfen Sie, dass sich kein Schmutz und keine Feuchtigkeit nahe oder unter den Elektroden befindet.",
  "Подготовьте кожу": "Haut vorbereiten",
  "При необходимости очистите и высушите участок кожи перед повторным креплением электрода.":
      "Reinigen und trocknen Sie bei Bedarf die Hautstelle, bevor Sie die Elektrode erneut befestigen.",
  "Не используйте жирные кремы и лосьоны.":
      "Verwenden Sie keine fettigen Cremes oder Lotionen.",
  "Закрепите электрод": "Elektrode befestigen",
  "Плотно прижмите электрод к коже и удерживайте на протяжении 5–10 секунд.":
      "Drücken Sie die Elektrode fest auf die Haut und halten Sie sie 5-10 Sekunden.",
  "Схема расположения электродов": "Elektrodenplatzierung",
  "Если электрод был снят полностью, установите его согласно схеме размещения.":
      "Wenn die Elektrode vollständig entfernt wurde, bringen Sie sie gemäß dem Schema wieder an.",
  "Соблюдайте исходное расположение всех электродов.":
      "Behalten Sie die ursprüngliche Position aller Elektroden bei.",
  "Потерян сигнал": "Signal verloren",
  "Приложение не получает данные от устройства мониторирования.":
      "Die App erhält keine Daten vom Monitoring-Gerät.",
  "Сохраняйте спокойствие и выполните следующие действия.":
      "Bleiben Sie ruhig und führen Sie die folgenden Schritte aus.",
  "Проверьте расстояние": "Abstand prüfen",
  "Убедитесь, что смартфон находится рядом с устройством.":
      "Stellen Sie sicher, dass sich das Smartphone in der Nähe des Geräts befindet.",
  "Рекомендуемое расстояние — до 10 метров.":
      "Empfohlener Abstand: bis zu 10 Meter.",
  "Проверьте Bluetooth": "Bluetooth prüfen",
  "Убедитесь, что Bluetooth включён на смартфоне.":
      "Stellen Sie sicher, dass Bluetooth auf dem Smartphone aktiviert ist.",
  "Не отключайте Bluetooth во время мониторирования.":
      "Schalten Sie Bluetooth während des Monitorings nicht aus.",
  "Проверьте электроды": "Elektroden prüfen",
  "Потеря сигнала может быть связана с нарушением контакта электродов.":
      "Signalverlust kann durch schlechten Elektrodenkontakt verursacht werden.",
  "При необходимости воспользуйтесь инструкцией «Отклеился электрод».":
      "Nutzen Sie bei Bedarf die Anleitung „Elektrode hat sich gelöst“.",
  "Повторное подключение": "Erneut verbinden",
  "Перейдите на экран подключения и выполните повторное соединение с устройством.":
      "Öffnen Sie den Verbindungsbildschirm und verbinden Sie das Gerät erneut.",
  "Дождитесь сообщения об успешном подключении.":
      "Warten Sie auf die Meldung über die erfolgreiche Verbindung.",
  "Низкий уровень заряда": "Niedriger Ladezustand",
  "Заряд аккумулятора устройства приближается к критическому уровню.":
      "Der Akkustand des Geräts nähert sich einem kritischen Niveau.",
  "Подготовьте зарядное устройство заранее.":
      "Bereiten Sie das Ladegerät rechtzeitig vor.",
  "Подключите прибор к комплектному зарядному устройству.":
      "Schließen Sie das Gerät an das mitgelieferte Ladegerät an.",
  "Используйте только рекомендованный адаптер питания.":
      "Verwenden Sie nur den empfohlenen Netzadapter.",
  "Во время зарядки устройство может продолжать регистрацию данных.":
      "Während des Ladens kann das Gerät weiter Daten aufzeichnen.",
  "Не отключайте электроды во время зарядки.":
      "Trennen Sie die Elektroden während des Ladens nicht.",
  "Контроль заряда": "Ladekontrolle",
  "После подключения убедитесь, что индикатор зарядки отображается корректно.":
      "Stellen Sie nach dem Anschließen sicher, dass die Ladeanzeige korrekt angezeigt wird.",
  "При отсутствии индикации проверьте кабель и источник питания.":
      "Wenn keine Anzeige erscheint, prüfen Sie Kabel und Stromquelle.",
  "Память устройства заполнена": "Gerätespeicher ist voll",
  "Свободное место для записи данных отсутствует. Для продолжения записи необходимо освободить память.":
      "Es ist kein freier Speicherplatz für Daten vorhanden. Zum Fortsetzen der Aufzeichnung muss Speicher freigegeben werden.",
  "Не отключайте прибор до завершения передачи данных.":
      "Trennen Sie das Gerät nicht, bevor die Datenübertragung abgeschlossen ist.",
  "Выполните передачу данных": "Daten übertragen",
  "Подключите устройство к приложению и начните передачу сохранённых записей.":
      "Verbinden Sie das Gerät mit der App und starten Sie die Übertragung gespeicherter Aufzeichnungen.",
  "Убедитесь в стабильном Bluetooth-соединении.":
      "Achten Sie auf eine stabile Bluetooth-Verbindung.",
  "Очистка памяти": "Speicher bereinigen",
  "После успешной передачи данных память устройства может быть очищена автоматически.":
      "Nach erfolgreicher Datenübertragung kann der Gerätespeicher automatisch gelöscht werden.",
  "Проверьте сохранение записи перед удалением.":
      "Prüfen Sie vor dem Löschen, dass die Aufzeichnung gespeichert wurde.",
  "Возобновление работы": "Betrieb fortsetzen",
  "После освобождения памяти устройство готово к дальнейшей регистрации сигнала.":
      "Nach dem Freigeben des Speichers ist das Gerät bereit, die Signalaufzeichnung fortzusetzen.",
  "Проверьте доступный объём памяти в приложении.":
      "Prüfen Sie den verfügbaren Speicher in der App.",
  "Низкий заряд аккумулятора": "Niedriger Geräteakku",
  "Заряд устройства менее 20%": "Der Geräteakku liegt unter 20%",
  "Уведомления ЭКГ": "EKG-Benachrichtigungen",
  "Асистолия": "Asystolie",
  "Нет R-пиков 4 секунды или более.":
      "Keine R-Zacken seit 4 Sekunden oder länger.",
  "Экстремальная брадикардия": "Extreme Bradykardie",
  "ЧСС ниже 40 уд/мин в течение 5 последовательных ударов.":
      "Herzfrequenz unter 40 bpm über 5 aufeinanderfolgende Schläge.",
  "Экстремальная тахикардия": "Extreme Tachykardie",
  "ЧСС выше 140 уд/мин в течение 17 последовательных ударов.":
      "Herzfrequenz über 140 bpm über 17 aufeinanderfolgende Schläge.",
};

const Map<String, String> _italian = {
  'Настройки': 'Impostazioni',
  'Внешний вид': 'Aspetto',
  'Тема приложения': 'Tema dell’app',
  'Системная': 'Sistema',
  'Светлая': 'Chiaro',
  'Тёмная': 'Scuro',
  'Выберите тему': 'Scegli il tema',
  'Язык': 'Lingua',
  'Язык приложения': 'Lingua dell’app',
  'Выберите язык': 'Scegli la lingua',
  'Язык можно изменить позже в настройках':
      'La lingua può essere modificata in seguito nelle impostazioni',
  'Доступность': 'Accessibilità',
  'Режим для слабовидящих': 'Testo grande',
  'Увеличивает текст во всём приложении': 'Ingrandisce il testo in tutta l’app',
  'Пациент': 'Paziente',
  'ФИО': 'Nome completo',
  'Возраст': 'Età',
  'Не указано': 'Non specificato',
  'Не указан': 'Non specificato',
  'Редактировать данные пациента': 'Modifica i dati del paziente',
  'Данные пациента': 'Dati del paziente',
  'Фамилия': 'Cognome',
  'Имя': 'Nome',
  'Отчество': 'Secondo nome',
  'Сохранить': 'Salva',
  'Отмена': 'Annulla',
  'Продолжить': 'Continua',
  'Главная': 'Home',
  'События': 'Eventi',
  'Профиль': 'Profilo',
  'Инструкция': 'Guida',
  'История записей': 'Cronologia registrazioni',
  'Поиск...': 'Ricerca...',
  'Выбрать устройство': 'Seleziona dispositivo',
  'Статус устройства': 'Stato del dispositivo',
  'Последнее значение ЭКГ': 'Ultimo valore ECG',
  'ИДЕТ ЗАПИСЬ': 'REGISTRAZIONE',
  'Батарея': 'Batteria',
  'Связь': 'Connessione',
  'Подключено': 'Connesso',
  'Повторное подключение...': 'Riconnessione...',
  'Ожидание устройства...': 'In attesa del dispositivo...',
  'Нет связи': 'Disconnesso',
  'ЧСС': 'Frequenza cardiaca',
  'уд/мин': 'bpm',
  'ОТМЕТИТЬ СОБЫТИЕ': 'AGGIUNGI EVENTO',
  'ИСТОРИЯ ЗАПИСЕЙ': 'CRONOLOGIA REGISTRAZIONI',
  'ОТПРАВИТЬ ВРАЧУ': 'INVIA AL MEDICO',
  'Профиль пациента': 'Profilo del paziente',
  'Событий пока нет': 'Nessun evento',
  'Добавить событие': 'Aggiungi evento',
  'Редактировать событие': 'Modifica evento',
  'Тип события': 'Tipo di evento',
  'Физическая активность': 'Attività fisica',
  'Боль в груди': 'Dolore al petto',
  'Приём лекарств': 'Assunzione di farmaci',
  'Головокружение': 'Vertigini',
  'Одышка': 'Fiato corto',
  'Другое': 'Altro',
  'Своё событие': 'Evento personalizzato',
  'Время события': 'Ora dell’evento',
  'Начало': 'Inizio',
  'Конец': 'Fine',
  'Добавить время окончания': 'Aggiungi ora di fine',
  'Комментарий (необязательно)': 'Commento (facoltativo)',
  'Опишите, что вы чувствовали': 'Descrivi come ti sentivi',
  'СОХРАНИТЬ СОБЫТИЕ': 'SALVA EVENTO',
  'СОХРАНИТЬ ИЗМЕНЕНИЯ': 'SALVA MODIFICHE',
  'Удерживайте для редактирования': 'Tieni premuto per modificare',
  'Как работать с оборудованием': 'Come usare l’apparecchiatura',
  'Шаг': 'Passaggio',
  'из': 'di',
  'Назад': 'Indietro',
  'Далее': 'Avanti',
  'Готово': 'Fine',
  'Совет': 'Suggerimento',
  'Уведомления': 'Notifiche',
  'Низкий заряд': 'Batteria scarica',
  'Потеря связи': 'Connessione persa',
  'Потеря контакта электродов': 'Contatto elettrodi perso',
  'Добро пожаловать!': 'Benvenuto!',
  'Логотип приложения': 'Logo dell’app',
  'Данное приложение разработано в рамках прохождения практики в ООО «Компания Нео» студентами СПбГЭТУ «ЛЭТИ»':
      'Questa applicazione è stata sviluppata durante un tirocinio presso OOO “Company Neo” dagli studenti dell’ETU “LETI”.',
  'Подготовка кожи': 'Preparazione della pelle',
  'Подготовьте место установки': 'Prepara l’area di applicazione',
  'Выберите неповреждённый участок кожи. При необходимости аккуратно удалите волосы в местах установки электродов, очистите кожу и полностью высушите её перед приклеиванием.':
      'Scegli un’area di pelle integra. Se necessario, rimuovi delicatamente i peli nei punti degli elettrodi, pulisci la pelle e asciugala completamente prima dell’applicazione.',
  'Не устанавливайте электроды на раздражённую или повреждённую кожу. При появлении выраженного раздражения прекратите использование.':
      'Non applicare gli elettrodi su pelle irritata o lesionata. Interrompi l’uso in caso di irritazione significativa.',
  'Установка патча': 'Applicazione del patch',
  'Наклейте патч на грудь': 'Applica il patch sul torace',
  'Разместите электроды как на картинке: правый — под правой ключицей, левый — под левой, средний — с правой стороны рёбер ниже грудных мышц. Плотно прижмите каждый электрод на 10–15 секунд.':
      'Posiziona gli elettrodi come illustrato: destro sotto la clavicola destra, sinistro sotto la sinistra e centrale sul lato destro sotto i muscoli pettorali. Premi ogni elettrodo per 10–15 secondi.',
  'Кожа должна быть чистой и сухой. Крем или влага ухудшают контакт электродов.':
      'La pelle deve essere pulita e asciutta. Crema o umidità riducono il contatto degli elettrodi.',
  'Включение устройства': 'Accensione del dispositivo',
  'Включите ЭКГ-регистратор': 'Accendi il registratore ECG',
  'Убедитесь, что центральный модуль закреплён на патче. Нажмите и удерживайте кнопку питания, пока индикатор не загорится или не начнёт мигать.':
      'Assicurati che il modulo centrale sia fissato al patch. Tieni premuto il pulsante di accensione finché l’indicatore non si accende o lampeggia.',
  'Перед длительной записью проверьте заряд устройства. Его уровень отображается на главном экране.':
      'Controlla la batteria prima di una registrazione prolungata. Il livello è mostrato nella schermata Home.',
  'Подготовка телефона': 'Preparazione del telefono',
  'Включите Bluetooth': 'Attiva il Bluetooth',
  'Включите Bluetooth на телефоне. При первом запуске разрешите приложению поиск устройств поблизости. На Android также может потребоваться разрешение на геолокацию.':
      'Attiva il Bluetooth sul telefono. Al primo avvio consenti all’app di cercare dispositivi vicini. Su Android potrebbe essere richiesta anche la posizione.',
  'Держите телефон рядом с устройством во время первого подключения.':
      'Tieni il telefono vicino al dispositivo durante la prima connessione.',
  'Подключение': 'Connessione',
  'Откройте экран «Главная» и нажмите «Выбрать устройство». Дождитесь окончания поиска, затем нажмите на название вашего ЭКГ-регистратора в появившемся списке.':
      'Apri la schermata Home e premi “Seleziona dispositivo”. Attendi la fine della ricerca, quindi scegli il registratore ECG dall’elenco.',
  'Если устройство не найдено, убедитесь, что оно включено, и запустите поиск повторно.':
      'Se il dispositivo non viene trovato, verifica che sia acceso e ripeti la ricerca.',
  'Проверка сигнала': 'Controllo del segnale',
  'Убедитесь, что запись началась':
      'Verifica che la registrazione sia iniziata',
  'На экране «Главная» статус должен измениться на «Подключено». Ниже находятся заряд батареи, состояние связи, график ЭКГ и показатель ЧСС.':
      'Nella schermata Home lo stato deve diventare “Connesso”. Sotto sono mostrati batteria, connessione, grafico ECG e frequenza cardiaca.',
  'Если график отсутствует или появляется ошибка электродов, повторно прижмите электроды к коже.':
      'Se il grafico non appare o viene segnalato un errore degli elettrodi, premili nuovamente sulla pelle.',
  'Отмечайте изменения самочувствия': 'Registra i cambiamenti del tuo stato',
  'На главном экране нажмите «Отметить событие», выберите тип, дату и время. Для необычного симптома выберите «Другое» и опишите произошедшее. Все записи находятся на экране «События».':
      'Nella schermata Home premi “Aggiungi evento” e scegli tipo, data e ora. Per un sintomo insolito scegli “Altro” e descrivilo. Tutte le voci sono nella schermata Eventi.',
  'Для изменения события удерживайте его карточку: откроется форма редактирования даты, времени и заметки.':
      'Tieni premuta la scheda di un evento per modificarne data, ora e nota.',
  'Разделы приложения': 'Sezioni dell’app',
  'Где находятся данные': 'Dove trovare i dati',
  '«Главная» — подключение и текущая ЭКГ. «События» — симптомы и заметки. «Профиль» — данные пациента. «Инструкция» — эта памятка. «Настройки» — язык, тема, крупный шрифт и данные пациента.':
      'Home contiene connessione ed ECG corrente. Eventi contiene sintomi e note. Profilo contiene i dati del paziente. Guida è questa procedura. Impostazioni contiene lingua, tema, testo grande e dati del paziente.',
  'Перед началом измерения проверьте заряд устройства, качество контакта электродов и статус подключения.':
      'Prima della misurazione controlla batteria, contatto degli elettrodi e stato della connessione.',
  'Выберите раздел инструкции': 'Scegli una sezione della guida',
  'Сначала подготовьте тело, затем подготовьте и установите патч.':
      'Prepara prima la pelle, poi prepara e applica il patch.',
  'Подготовка тела к наклейке':
      'Preparazione del corpo prima dell’applicazione',
  'Очистка кожи, проверка места установки и подготовка к электродам.':
      'Pulizia della pelle, controllo dell’area e preparazione agli elettrodi.',
  'Заряд, установка патча, контроль электродов и действия при отклеивании.':
      'Ricarica, applicazione del patch, controllo elettrodi e cosa fare se si staccano.',
  'Подготовка тела': 'Preparazione del corpo',
  'Выберите место наклейки': 'Scegli il punto di applicazione',
  'Осмотрите кожу в местах крепления электродов. Она должна быть целой: без раздражения, ранок, выраженного покраснения и повреждений.':
      'Controlla la pelle nei punti degli elettrodi. Deve essere integra: senza irritazioni, ferite, arrossamenti marcati o lesioni.',
  'Если кожа раздражена или повреждена, не наклеивайте электроды на этот участок.':
      'Se la pelle è irritata o danneggiata, non applicare gli elettrodi in quel punto.',
  'Удалите волосы при необходимости': 'Rimuovi i peli se necessario',
  'Если волосы мешают плотному контакту электрода с кожей, аккуратно удалите их в зоне приклеивания.':
      'Se i peli impediscono un buon contatto dell’elettrodo con la pelle, rimuovili con cautela nella zona di applicazione.',
  'Не используйте агрессивные средства перед наклейкой: они могут вызвать раздражение кожи.':
      'Non usare prodotti aggressivi prima dell’applicazione: possono irritare la pelle.',
  'Очистите и высушите кожу': 'Pulisci e asciuga la pelle',
  'Протрите место установки сухой чистой салфеткой. На коже не должно быть крема, пота, влаги или масла.':
      'Pulisci l’area con una salvietta pulita e asciutta. Sulla pelle non devono esserci crema, sudore, umidità o olio.',
  'Хорошо высушенная кожа помогает электродам держаться стабильнее и улучшает качество сигнала.':
      'La pelle ben asciutta aiuta gli elettrodi ad aderire meglio e migliora la qualità del segnale.',
  'Проверьте готовность': 'Controlla che sia tutto pronto',
  'Перед наклейкой убедитесь, что кожа сухая, а все зоны контакта электродов подготовлены.':
      'Prima dell’applicazione verifica che la pelle sia asciutta e che tutte le zone di contatto siano preparate.',
  'После подготовки лучше сразу переходить к установке патча, чтобы кожа не успела вспотеть.':
      'Dopo la preparazione è meglio applicare subito il patch, prima che la pelle sudi.',
  'Проверьте заряд устройства': 'Controlla la carica del dispositivo',
  'Перед началом мониторирования убедитесь, что устройство заряжено и готово к работе.':
      'Prima del monitoraggio verifica che il dispositivo sia carico e pronto.',
  'При низком заряде заранее подключите устройство к зарядному устройству.':
      'Se la carica è bassa, collega in anticipo il dispositivo al caricatore.',
  'Подключите зарядное устройство': 'Collega il caricatore',
  'Если заряд низкий, подключите кабель питания и дождитесь достаточного уровня заряда.':
      'Se la carica è bassa, collega il cavo e attendi un livello sufficiente.',
  'Используйте только рекомендованный зарядный кабель.':
      'Usa solo il cavo di ricarica consigliato.',
  'Плотно закрепите электроды': 'Fissa bene gli elettrodi',
  'Плотно прижмите каждый электрод к коже и удерживайте 10–15 секунд, чтобы контакт был надёжным.':
      'Premi ogni elettrodo saldamente sulla pelle e tienilo per 10–15 secondi per un contatto affidabile.',
  'Убедитесь, что края электродов полностью прилегают к коже.':
      'Assicurati che i bordi degli elettrodi aderiscano completamente alla pelle.',
  'Продолжайте мониторирование': 'Continua il monitoraggio',
  'После установки не отсоединяйте электроды во время записи и следите за статусом подключения на главном экране.':
      'Dopo l’applicazione non staccare gli elettrodi durante la registrazione e controlla lo stato nella schermata Home.',
  'Не отключайте устройство и электроды во время записи.':
      'Non scollegare il dispositivo o gli elettrodi durante la registrazione.',
  'Если электрод отклеился': 'Se un elettrodo si stacca',
  'Остановите движение, проверьте место крепления и при необходимости снова прижмите электрод к коже.':
      'Fermati, controlla il punto di fissaggio e, se necessario, premi di nuovo l’elettrodo sulla pelle.',
  'Не снимайте все электроды сразу: сначала попробуйте восстановить контакт проблемного электрода.':
      'Non rimuovere tutti gli elettrodi insieme: prova prima a ripristinare il contatto dell’elettrodo problematico.',
  "Выберите необходимую инструкцию": "Scegli l’istruzione necessaria",
  "Основные инструкции": "Istruzioni principali",
  "Отклеился электрод": "Elettrodo staccato",
  "Посмотреть инструкцию по установке": "Vedi istruzioni di applicazione",
  "Что делать при низком заряде": "Cosa fare con batteria scarica",
  "Закончилась память прибора": "Memoria del dispositivo piena",
  "Что делать при заполнении памяти устройства":
      "Cosa fare quando la memoria è piena",
  "Потеря сигнала": "Perdita del segnale",
  "Что делать при потере сигнала": "Cosa fare in caso di perdita del segnale",
  "Обнаружено отклеивание электрода": "Rilevato elettrodo staccato",
  "Во время мониторирования приложение обнаружило нарушение контакта одного из электродов с кожей.":
      "Durante il monitoraggio l’app ha rilevato un contatto insufficiente tra un elettrodo e la pelle.",
  "Не снимайте остальные электроды.": "Non rimuovere gli altri elettrodi.",
  "Проверьте место крепления": "Controlla il punto di fissaggio",
  "Осмотрите места крепления электродов, убедитесь, что патч не повреждён.":
      "Controlla i punti di fissaggio degli elettrodi e verifica che il patch non sia danneggiato.",
  "Проверьте отсутствие загрязнений и влаги вблизи и под электродами.":
      "Verifica che non ci siano sporco o umidità vicino o sotto gli elettrodi.",
  "Подготовьте кожу": "Prepara la pelle",
  "При необходимости очистите и высушите участок кожи перед повторным креплением электрода.":
      "Se necessario, pulisci e asciuga la pelle prima di riapplicare l’elettrodo.",
  "Не используйте жирные кремы и лосьоны.": "Non usare creme o lozioni oleose.",
  "Закрепите электрод": "Fissa l’elettrodo",
  "Плотно прижмите электрод к коже и удерживайте на протяжении 5–10 секунд.":
      "Premi saldamente l’elettrodo sulla pelle e tienilo per 5-10 secondi.",
  "Схема расположения электродов": "Schema di posizionamento degli elettrodi",
  "Если электрод был снят полностью, установите его согласно схеме размещения.":
      "Se l’elettrodo è stato rimosso completamente, posizionalo secondo lo schema.",
  "Соблюдайте исходное расположение всех электродов.":
      "Mantieni la posizione originale di tutti gli elettrodi.",
  "Потерян сигнал": "Segnale perso",
  "Приложение не получает данные от устройства мониторирования.":
      "L’app non riceve dati dal dispositivo di monitoraggio.",
  "Сохраняйте спокойствие и выполните следующие действия.":
      "Mantieni la calma e segui questi passaggi.",
  "Проверьте расстояние": "Controlla la distanza",
  "Убедитесь, что смартфон находится рядом с устройством.":
      "Assicurati che lo smartphone sia vicino al dispositivo.",
  "Рекомендуемое расстояние — до 10 метров.":
      "Distanza consigliata: fino a 10 metri.",
  "Проверьте Bluetooth": "Controlla il Bluetooth",
  "Убедитесь, что Bluetooth включён на смартфоне.":
      "Assicurati che il Bluetooth sia attivo sullo smartphone.",
  "Не отключайте Bluetooth во время мониторирования.":
      "Non disattivare il Bluetooth durante il monitoraggio.",
  "Проверьте электроды": "Controlla gli elettrodi",
  "Потеря сигнала может быть связана с нарушением контакта электродов.":
      "La perdita del segnale può dipendere da un contatto insufficiente degli elettrodi.",
  "При необходимости воспользуйтесь инструкцией «Отклеился электрод».":
      "Se necessario, usa l’istruzione “Elettrodo staccato”.",
  "Повторное подключение": "Riconnessione",
  "Перейдите на экран подключения и выполните повторное соединение с устройством.":
      "Apri la schermata di connessione e riconnetti il dispositivo.",
  "Дождитесь сообщения об успешном подключении.":
      "Attendi il messaggio di connessione riuscita.",
  "Низкий уровень заряда": "Livello batteria basso",
  "Заряд аккумулятора устройства приближается к критическому уровню.":
      "La batteria del dispositivo si sta avvicinando a un livello critico.",
  "Подготовьте зарядное устройство заранее.":
      "Prepara il caricatore in anticipo.",
  "Подключите прибор к комплектному зарядному устройству.":
      "Collega il dispositivo al caricatore in dotazione.",
  "Используйте только рекомендованный адаптер питания.":
      "Usa solo l’adattatore di alimentazione consigliato.",
  "Во время зарядки устройство может продолжать регистрацию данных.":
      "Durante la ricarica il dispositivo può continuare a registrare i dati.",
  "Не отключайте электроды во время зарядки.":
      "Non scollegare gli elettrodi durante la ricarica.",
  "Контроль заряда": "Controllo della carica",
  "После подключения убедитесь, что индикатор зарядки отображается корректно.":
      "Dopo il collegamento verifica che l’indicatore di ricarica sia visualizzato correttamente.",
  "При отсутствии индикации проверьте кабель и источник питания.":
      "Se manca l’indicazione, controlla il cavo e la fonte di alimentazione.",
  "Память устройства заполнена": "Memoria dispositivo piena",
  "Свободное место для записи данных отсутствует. Для продолжения записи необходимо освободить память.":
      "Non c’è spazio libero per registrare dati. Per continuare la registrazione è necessario liberare memoria.",
  "Не отключайте прибор до завершения передачи данных.":
      "Non scollegare il dispositivo finché il trasferimento dati non è completato.",
  "Выполните передачу данных": "Trasferisci i dati",
  "Подключите устройство к приложению и начните передачу сохранённых записей.":
      "Collega il dispositivo all’app e avvia il trasferimento delle registrazioni salvate.",
  "Убедитесь в стабильном Bluetooth-соединении.":
      "Assicurati che la connessione Bluetooth sia stabile.",
  "Очистка памяти": "Pulizia memoria",
  "После успешной передачи данных память устройства может быть очищена автоматически.":
      "Dopo il trasferimento riuscito, la memoria del dispositivo può essere cancellata automaticamente.",
  "Проверьте сохранение записи перед удалением.":
      "Verifica che la registrazione sia salvata prima dell’eliminazione.",
  "Возобновление работы": "Ripresa del lavoro",
  "После освобождения памяти устройство готово к дальнейшей регистрации сигнала.":
      "Dopo aver liberato memoria, il dispositivo è pronto a continuare la registrazione del segnale.",
  "Проверьте доступный объём памяти в приложении.":
      "Controlla la memoria disponibile nell’app.",
  "Низкий заряд аккумулятора": "Batteria dispositivo scarica",
  "Заряд устройства менее 20%": "La batteria del dispositivo è sotto il 20%",
  "Уведомления ЭКГ": "Notifiche ECG",
  "Асистолия": "Asistolia",
  "Нет R-пиков 4 секунды или более.": "Nessun picco R per 4 secondi o più.",
  "Экстремальная брадикардия": "Bradicardia estrema",
  "ЧСС ниже 40 уд/мин в течение 5 последовательных ударов.":
      "Frequenza cardiaca sotto 40 bpm per 5 battiti consecutivi.",
  "Экстремальная тахикардия": "Tachicardia estrema",
  "ЧСС выше 140 уд/мин в течение 17 последовательных ударов.":
      "Frequenza cardiaca sopra 140 bpm per 17 battiti consecutivi.",
};

const Map<String, String> _serbian = {
  'Настройки': 'Подешавања',
  'Внешний вид': 'Изглед',
  'Тема приложения': 'Тема апликације',
  'Системная': 'Системска',
  'Светлая': 'Светла',
  'Тёмная': 'Тамна',
  'Выберите тему': 'Изаберите тему',
  'Язык': 'Језик',
  'Язык приложения': 'Језик апликације',
  'Выберите язык': 'Изаберите језик',
  'Язык можно изменить позже в настройках':
      'Језик можете касније променити у подешавањима',
  'Доступность': 'Приступачност',
  'Режим для слабовидящих': 'Велики текст',
  'Увеличивает текст во всём приложении': 'Увећава текст у целој апликацији',
  'Пациент': 'Пацијент',
  'ФИО': 'Име и презиме',
  'Возраст': 'Старост',
  'Не указано': 'Није наведено',
  'Не указан': 'Није наведено',
  'Редактировать данные пациента': 'Измени податке пацијента',
  'Данные пациента': 'Подаци пацијента',
  'Фамилия': 'Презиме',
  'Имя': 'Име',
  'Отчество': 'Средње име',
  'Сохранить': 'Сачувај',
  'Отмена': 'Откажи',
  'Продолжить': 'Настави',
  'Главная': 'Почетна',
  'События': 'Догађаји',
  'Профиль': 'Профил',
  'Инструкция': 'Упутство',
  'История записей': 'Историја снимања',
  'Поиск...': 'Претрага...',
  'Выбрать устройство': 'Изаберите уређај',
  'Статус устройства': 'Статус уређаја',
  'Последнее значение ЭКГ': 'Последња ЕКГ вредност',
  'ИДЕТ ЗАПИСЬ': 'СНИМАЊЕ',
  'Батарея': 'Батерија',
  'Связь': 'Веза',
  'Подключено': 'Повезано',
  'Повторное подключение...': 'Поновно повезивање...',
  'Ожидание устройства...': 'Чекање уређаја...',
  'Нет связи': 'Нема везе',
  'ЧСС': 'Пулс',
  'уд/мин': 'отк/мин',
  'ОТМЕТИТЬ СОБЫТИЕ': 'ДОДАЈ ДОГАЂАЈ',
  'ИСТОРИЯ ЗАПИСЕЙ': 'ИСТОРИЈА СНИМАЊА',
  'ОТПРАВИТЬ ВРАЧУ': 'ПОШАЉИ ЛЕКАРУ',
  'Профиль пациента': 'Профил пацијента',
  'Событий пока нет': 'Још нема догађаја',
  'Добавить событие': 'Додај догађај',
  'Редактировать событие': 'Измени догађај',
  'Тип события': 'Врста догађаја',
  'Физическая активность': 'Физичка активност',
  'Боль в груди': 'Бол у грудима',
  'Приём лекарств': 'Узимање лекова',
  'Головокружение': 'Вртоглавица',
  'Одышка': 'Кратак дах',
  'Другое': 'Друго',
  'Своё событие': 'Прилагођени догађај',
  'Время события': 'Време догађаја',
  'Начало': 'Почетак',
  'Конец': 'Крај',
  'Добавить время окончания': 'Додај време завршетка',
  'Комментарий (необязательно)': 'Коментар (опционо)',
  'Опишите, что вы чувствовали': 'Опишите како сте се осећали',
  'СОХРАНИТЬ СОБЫТИЕ': 'САЧУВАЈ ДОГАЂАЈ',
  'СОХРАНИТЬ ИЗМЕНЕНИЯ': 'САЧУВАЈ ИЗМЕНЕ',
  'Удерживайте для редактирования': 'Задржите за измену',
  'Как работать с оборудованием': 'Како се користи опрема',
  'Шаг': 'Корак',
  'из': 'од',
  'Назад': 'Назад',
  'Далее': 'Даље',
  'Готово': 'Готово',
  'Совет': 'Савет',
  'Уведомления': 'Обавештења',
  'Низкий заряд': 'Низак ниво батерије',
  'Потеря связи': 'Веза је изгубљена',
  'Потеря контакта электродов': 'Изгубљен контакт електрода',
  'Добро пожаловать!': 'Добро дошли!',
  'Логотип приложения': 'Лого апликације',
  'Данное приложение разработано в рамках прохождения практики в ООО «Компания Нео» студентами СПбГЭТУ «ЛЭТИ»':
      'Ову апликацију су током праксе у компанији OOO „Company Neo“ развили студенти ETU „LETI“.',
  'Подготовка кожи': 'Припрема коже',
  'Подготовьте место установки': 'Припремите место постављања',
  'Выберите неповреждённый участок кожи. При необходимости аккуратно удалите волосы в местах установки электродов, очистите кожу и полностью высушите её перед приклеиванием.':
      'Изаберите неоштећен део коже. По потреби пажљиво уклоните длаке на местима електрода, очистите кожу и потпуно је осушите пре лепљења.',
  'Не устанавливайте электроды на раздражённую или повреждённую кожу. При появлении выраженного раздражения прекратите использование.':
      'Не постављајте електроде на надражену или оштећену кожу. Прекините употребу ако се појави јача иритација.',
  'Установка патча': 'Постављање патча',
  'Наклейте патч на грудь': 'Залепите патч на груди',
  'Разместите электроды как на картинке: правый — под правой ключицей, левый — под левой, средний — с правой стороны рёбер ниже грудных мышц. Плотно прижмите каждый электрод на 10–15 секунд.':
      'Поставите електроде као на слици: десни испод десне кључне кости, леви испод леве, а средњи са десне стране испод грудних мишића. Чврсто притисните сваки електрод 10–15 секунди.',
  'Кожа должна быть чистой и сухой. Крем или влага ухудшают контакт электродов.':
      'Кожа мора бити чиста и сува. Крема или влага погоршавају контакт електрода.',
  'Включение устройства': 'Укључивање уређаја',
  'Включите ЭКГ-регистратор': 'Укључите ЕКГ снимач',
  'Убедитесь, что центральный модуль закреплён на патче. Нажмите и удерживайте кнопку питания, пока индикатор не загорится или не начнёт мигать.':
      'Проверите да ли је централни модул причвршћен за патч. Држите дугме за напајање док индикатор не засветли или почне да трепће.',
  'Перед длительной записью проверьте заряд устройства. Его уровень отображается на главном экране.':
      'Пре дужег снимања проверите батерију. Њен ниво је приказан на почетном екрану.',
  'Подготовка телефона': 'Припрема телефона',
  'Включите Bluetooth': 'Укључите Bluetooth',
  'Включите Bluetooth на телефоне. При первом запуске разрешите приложению поиск устройств поблизости. На Android также может потребоваться разрешение на геолокацию.':
      'Укључите Bluetooth на телефону. При првом покретању дозволите апликацији да тражи оближње уређаје. На Android-у може бити потребна и дозвола за локацију.',
  'Держите телефон рядом с устройством во время первого подключения.':
      'Држите телефон близу уређаја током првог повезивања.',
  'Подключение': 'Повезивање',
  'Откройте экран «Главная» и нажмите «Выбрать устройство». Дождитесь окончания поиска, затем нажмите на название вашего ЭКГ-регистратора в появившемся списке.':
      'Отворите Почетну и притисните „Изаберите уређај“. Сачекајте крај претраге, а затим изаберите свој ЕКГ снимач са листе.',
  'Если устройство не найдено, убедитесь, что оно включено, и запустите поиск повторно.':
      'Ако уређај није пронађен, проверите да ли је укључен и поновите претрагу.',
  'Проверка сигнала': 'Провера сигнала',
  'Убедитесь, что запись началась': 'Проверите да ли је снимање почело',
  'На экране «Главная» статус должен измениться на «Подключено». Ниже находятся заряд батареи, состояние связи, график ЭКГ и показатель ЧСС.':
      'На Почетној статус треба да постане „Повезано“. Испод су приказани батерија, веза, ЕКГ график и пулс.',
  'Если график отсутствует или появляется ошибка электродов, повторно прижмите электроды к коже.':
      'Ако нема графика или се појави грешка електрода, поново притисните електроде уз кожу.',
  'Отмечайте изменения самочувствия': 'Бележите промене у самопочувању',
  'На главном экране нажмите «Отметить событие», выберите тип, дату и время. Для необычного симптома выберите «Другое» и опишите произошедшее. Все записи находятся на экране «События».':
      'На Почетној притисните „Додај догађај“ и изаберите врсту, датум и време. За необичан симптом изаберите „Друго“ и опишите га. Сви уноси су на екрану Догађаји.',
  'Для изменения события удерживайте его карточку: откроется форма редактирования даты, времени и заметки.':
      'Задржите картицу догађаја да бисте изменили датум, време и белешку.',
  'Разделы приложения': 'Одељци апликације',
  'Где находятся данные': 'Где се налазе подаци',
  '«Главная» — подключение и текущая ЭКГ. «События» — симптомы и заметки. «Профиль» — данные пациента. «Инструкция» — эта памятка. «Настройки» — язык, тема, крупный шрифт и данные пациента.':
      'Почетна садржи везу и тренутни ЕКГ. Догађаји садрже симптоме и белешке. Профил садржи податке пацијента. Упутство је овај водич. Подешавања садрже језик, тему, велики текст и податке пацијента.',
  'Перед началом измерения проверьте заряд устройства, качество контакта электродов и статус подключения.':
      'Пре мерења проверите батерију, контакт електрода и статус везе.',
  'Выберите раздел инструкции': 'Изаберите одељак упутства',
  'Сначала подготовьте тело, затем подготовьте и установите патч.':
      'Прво припремите кожу, затим припремите и поставите патч.',
  'Подготовка тела к наклейке': 'Припрема тела пре лепљења',
  'Очистка кожи, проверка места установки и подготовка к электродам.':
      'Чишћење коже, провера места постављања и припрема за електроде.',
  'Заряд, установка патча, контроль электродов и действия при отклеивании.':
      'Пуњење, постављање патча, контрола електрода и поступак ако се одлепе.',
  'Подготовка тела': 'Припрема тела',
  'Выберите место наклейки': 'Изаберите место лепљења',
  'Осмотрите кожу в местах крепления электродов. Она должна быть целой: без раздражения, ранок, выраженного покраснения и повреждений.':
      'Прегледајте кожу на местима електрода. Треба да буде цела: без иритације, рана, јаког црвенила или оштећења.',
  'Если кожа раздражена или повреждена, не наклеивайте электроды на этот участок.':
      'Ако је кожа надражена или оштећена, не лепите електроде на то место.',
  'Удалите волосы при необходимости': 'Уклоните длаке ако је потребно',
  'Если волосы мешают плотному контакту электрода с кожей, аккуратно удалите их в зоне приклеивания.':
      'Ако длаке ометају добар контакт електроде са кожом, пажљиво их уклоните у зони лепљења.',
  'Не используйте агрессивные средства перед наклейкой: они могут вызвать раздражение кожи.':
      'Не користите агресивна средства пре лепљења: могу надражити кожу.',
  'Очистите и высушите кожу': 'Очистите и осушите кожу',
  'Протрите место установки сухой чистой салфеткой. На коже не должно быть крема, пота, влаги или масла.':
      'Обришите место чистом сувом марамицом. На кожи не сме бити креме, зноја, влаге или уља.',
  'Хорошо высушенная кожа помогает электродам держаться стабильнее и улучшает качество сигнала.':
      'Добро осушена кожа помаже електродама да стабилније стоје и побољшава квалитет сигнала.',
  'Проверьте готовность': 'Проверите спремност',
  'Перед наклейкой убедитесь, что кожа сухая, а все зоны контакта электродов подготовлены.':
      'Пре лепљења проверите да је кожа сува и да су све контактне зоне припремљене.',
  'После подготовки лучше сразу переходить к установке патча, чтобы кожа не успела вспотеть.':
      'После припреме је боље одмах поставити патч, да се кожа не озноји.',
  'Проверьте заряд устройства': 'Проверите напуњеност уређаја',
  'Перед началом мониторирования убедитесь, что устройство заряжено и готово к работе.':
      'Пре мониторинга проверите да је уређај напуњен и спреман за рад.',
  'При низком заряде заранее подключите устройство к зарядному устройству.':
      'Ако је батерија слаба, унапред прикључите уређај на пуњач.',
  'Подключите зарядное устройство': 'Прикључите пуњач',
  'Если заряд низкий, подключите кабель питания и дождитесь достаточного уровня заряда.':
      'Ако је батерија слаба, прикључите кабл и сачекајте довољан ниво пуњења.',
  'Используйте только рекомендованный зарядный кабель.':
      'Користите само препоручени кабл за пуњење.',
  'Плотно закрепите электроды': 'Чврсто причврстите електроде',
  'Плотно прижмите каждый электрод к коже и удерживайте 10–15 секунд, чтобы контакт был надёжным.':
      'Чврсто притисните сваку електроду уз кожу и држите 10–15 секунди за поуздан контакт.',
  'Убедитесь, что края электродов полностью прилегают к коже.':
      'Проверите да ивице електрода потпуно пријањају уз кожу.',
  'Продолжайте мониторирование': 'Наставите мониторинг',
  'После установки не отсоединяйте электроды во время записи и следите за статусом подключения на главном экране.':
      'После постављања не одвајајте електроде током снимања и пратите статус везе на почетном екрану.',
  'Не отключайте устройство и электроды во время записи.':
      'Не искључујте уређај и електроде током снимања.',
  'Если электрод отклеился': 'Ако се електрода одлепила',
  'Остановите движение, проверьте место крепления и при необходимости снова прижмите электрод к коже.':
      'Зауставите кретање, проверите место причвршћивања и по потреби поново притисните електроду уз кожу.',
  'Не снимайте все электроды сразу: сначала попробуйте восстановить контакт проблемного электрода.':
      'Не скидајте све електроде одједном: прво покушајте да вратите контакт проблематичне електроде.',
  "Выберите необходимую инструкцию": "Изаберите потребно упутство",
  "Основные инструкции": "Основна упутства",
  "Отклеился электрод": "Електрода се одлепила",
  "Посмотреть инструкцию по установке": "Погледајте упутство за постављање",
  "Что делать при низком заряде": "Шта радити када је батерија слаба",
  "Закончилась память прибора": "Меморија уређаја је пуна",
  "Что делать при заполнении памяти устройства":
      "Шта радити када је меморија уређаја пуна",
  "Потеря сигнала": "Губитак сигнала",
  "Что делать при потере сигнала": "Шта радити при губитку сигнала",
  "Обнаружено отклеивание электрода": "Откривена је одлепљена електрода",
  "Во время мониторирования приложение обнаружило нарушение контакта одного из электродов с кожей.":
      "Током мониторинга апликација је открила лош контакт једне електроде са кожом.",
  "Не снимайте остальные электроды.": "Не скидајте остале електроде.",
  "Проверьте место крепления": "Проверите место причвршћивања",
  "Осмотрите места крепления электродов, убедитесь, что патч не повреждён.":
      "Прегледајте места причвршћивања електрода и уверите се да патч није оштећен.",
  "Проверьте отсутствие загрязнений и влаги вблизи и под электродами.":
      "Проверите да нема прљавштине и влаге близу или испод електрода.",
  "Подготовьте кожу": "Припремите кожу",
  "При необходимости очистите и высушите участок кожи перед повторным креплением электрода.":
      "По потреби очистите и осушите кожу пре поновног причвршћивања електроде.",
  "Не используйте жирные кремы и лосьоны.":
      "Не користите масне креме и лосионе.",
  "Закрепите электрод": "Причврстите електроду",
  "Плотно прижмите электрод к коже и удерживайте на протяжении 5–10 секунд.":
      "Чврсто притисните електроду уз кожу и држите 5-10 секунди.",
  "Схема расположения электродов": "Шема распореда електрода",
  "Если электрод был снят полностью, установите его согласно схеме размещения.":
      "Ако је електрода потпуно скинута, поставите је према шеми.",
  "Соблюдайте исходное расположение всех электродов.":
      "Задржите почетни распоред свих електрода.",
  "Потерян сигнал": "Сигнал је изгубљен",
  "Приложение не получает данные от устройства мониторирования.":
      "Апликација не добија податке од уређаја за мониторинг.",
  "Сохраняйте спокойствие и выполните следующие действия.":
      "Останите мирни и урадите следеће кораке.",
  "Проверьте расстояние": "Проверите удаљеност",
  "Убедитесь, что смартфон находится рядом с устройством.":
      "Уверите се да је паметни телефон близу уређаја.",
  "Рекомендуемое расстояние — до 10 метров.":
      "Препоручена удаљеност је до 10 метара.",
  "Проверьте Bluetooth": "Проверите Bluetooth",
  "Убедитесь, что Bluetooth включён на смартфоне.":
      "Уверите се да је Bluetooth укључен на телефону.",
  "Не отключайте Bluetooth во время мониторирования.":
      "Не искључујте Bluetooth током мониторинга.",
  "Проверьте электроды": "Проверите електроде",
  "Потеря сигнала может быть связана с нарушением контакта электродов.":
      "Губитак сигнала може бити повезан са лошим контактом електрода.",
  "При необходимости воспользуйтесь инструкцией «Отклеился электрод».":
      "По потреби користите упутство „Електрода се одлепила“.",
  "Повторное подключение": "Поновно повезивање",
  "Перейдите на экран подключения и выполните повторное соединение с устройством.":
      "Идите на екран повезивања и поново повежите уређај.",
  "Дождитесь сообщения об успешном подключении.":
      "Сачекајте поруку о успешном повезивању.",
  "Низкий уровень заряда": "Низак ниво батерије",
  "Заряд аккумулятора устройства приближается к критическому уровню.":
      "Батерија уређаја се приближава критичном нивоу.",
  "Подготовьте зарядное устройство заранее.": "Припремите пуњач унапред.",
  "Подключите прибор к комплектному зарядному устройству.":
      "Прикључите уређај на приложени пуњач.",
  "Используйте только рекомендованный адаптер питания.":
      "Користите само препоручени адаптер за напајање.",
  "Во время зарядки устройство может продолжать регистрацию данных.":
      "Током пуњења уређај може наставити снимање података.",
  "Не отключайте электроды во время зарядки.":
      "Не одвајајте електроде током пуњења.",
  "Контроль заряда": "Контрола пуњења",
  "После подключения убедитесь, что индикатор зарядки отображается корректно.":
      "После прикључивања проверите да ли се индикатор пуњења правилно приказује.",
  "При отсутствии индикации проверьте кабель и источник питания.":
      "Ако нема индикације, проверите кабл и извор напајања.",
  "Память устройства заполнена": "Меморија уређаја је пуна",
  "Свободное место для записи данных отсутствует. Для продолжения записи необходимо освободить память.":
      "Нема слободног простора за снимање података. За наставак снимања потребно је ослободити меморију.",
  "Не отключайте прибор до завершения передачи данных.":
      "Не искључујте уређај док се пренос података не заврши.",
  "Выполните передачу данных": "Пренесите податке",
  "Подключите устройство к приложению и начните передачу сохранённых записей.":
      "Повежите уређај са апликацијом и започните пренос сачуваних снимака.",
  "Убедитесь в стабильном Bluetooth-соединении.":
      "Уверите се да је Bluetooth веза стабилна.",
  "Очистка памяти": "Чишћење меморије",
  "После успешной передачи данных память устройства может быть очищена автоматически.":
      "После успешног преноса података меморија уређаја може бити аутоматски очишћена.",
  "Проверьте сохранение записи перед удалением.":
      "Проверите да ли је запис сачуван пре брисања.",
  "Возобновление работы": "Наставак рада",
  "После освобождения памяти устройство готово к дальнейшей регистрации сигнала.":
      "После ослобађања меморије уређај је спреман за даље снимање сигнала.",
  "Проверьте доступный объём памяти в приложении.":
      "Проверите доступну меморију у апликацији.",
  "Низкий заряд аккумулятора": "Низак ниво батерије уређаја",
  "Заряд устройства менее 20%": "Батерија уређаја је испод 20%",
  "Уведомления ЭКГ": "ЕКГ обавештења",
  "Асистолия": "Асистолија",
  "Нет R-пиков 4 секунды или более.": "Нема R-пикова 4 секунде или дуже.",
  "Экстремальная брадикардия": "Екстремна брадикардија",
  "ЧСС ниже 40 уд/мин в течение 5 последовательных ударов.":
      "Пулс испод 40 откуцаја/мин током 5 узастопних откуцаја.",
  "Экстремальная тахикардия": "Екстремна тахикардија",
  "ЧСС выше 140 уд/мин в течение 17 последовательных ударов.":
      "Пулс изнад 140 откуцаја/мин током 17 узастопних откуцаја.",
};

String tr(String russian) {
  final language = AppSettingsController.instance.languageCode;
  if (language == 'ru') return russian;
  final translations = switch (language) {
    'de' => _german,
    'it' => _italian,
    'sr' => _serbian,
    _ => _english,
  };
  return translations[russian] ?? _english[russian] ?? russian;
}

String trStatus(String value) {
  final language = AppSettingsController.instance.languageCode;
  if (language == 'ru') return value;
  if (value.startsWith('Подключение к ')) {
    final prefix = switch (language) {
      'de' => 'Verbindung mit ',
      'it' => 'Connessione a ',
      'sr' => 'Повезивање са ',
      _ => 'Connecting to ',
    };
    return value.replaceFirst('Подключение к ', prefix);
  }
  if (value.startsWith('Подключено к ')) {
    final prefix = switch (language) {
      'de' => 'Verbunden mit ',
      'it' => 'Connesso a ',
      'sr' => 'Повезано са ',
      _ => 'Connected to ',
    };
    return value.replaceFirst('Подключено к ', prefix);
  }
  return tr(value);
}
