import 'dart:async';
import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'patient_screen.dart';
import 'profile_screen.dart';
import 'events_screen.dart';
import 'settings_screen.dart';
import 'app_settings.dart';
import 'app_bottom_navigation.dart';
import 'ecg_event.dart';
import 'event_editor_sheet.dart';
import 'heart_monitor.dart';
import 'instruction_screen.dart';
import 'onboarding_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Инициализация уведомлений
  await initNotifications();

  await AppSettingsController.instance.load();

  runApp(const EcgApp());
}

// Глобальный экземпляр уведомлений
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

// Инициализация уведомлений для Android
Future<void> initNotifications() async {
  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  final InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
  );

  await flutterLocalNotificationsPlugin.initialize(initializationSettings);
}

enum _StartDestination { onboarding, patient, main }

class EcgApp extends StatefulWidget {
  const EcgApp({super.key});

  @override
  State<EcgApp> createState() => _EcgAppState();
}

class _EcgAppState extends State<EcgApp> {
  late final Future<_StartDestination> _startDestination = _resolveStart();

  Future<_StartDestination> _resolveStart() async {
    final prefs = await SharedPreferences.getInstance();
    final surname = prefs.getString('surname');
    if (surname != null && surname.isNotEmpty) {
      await prefs.setBool('onboardingComplete', true);
      return _StartDestination.main;
    }
    if (prefs.getBool('onboardingComplete') ?? false) {
      return _StartDestination.patient;
    }
    return _StartDestination.onboarding;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppSettingsController.instance,
      builder: (context, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'ЭКГ И ТОЧКА',
        locale: Locale(AppSettingsController.instance.languageCode),
        supportedLocales: const [
          Locale('ru'),
          Locale('en'),
          Locale('de'),
          Locale('it'),
          Locale('sr'),
        ],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        themeMode: AppSettingsController.instance.themeMode,
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: Color(0xFF3478F6),
          brightness: Brightness.light,
          scaffoldBackgroundColor: Color(0xFFF3F5F9),
          cardColor: Colors.white,
        ),
        darkTheme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: Color(0xFF3478F6),
          brightness: Brightness.dark,
        ),
        builder: (context, child) {
          final media = MediaQuery.of(context);
          return MediaQuery(
            data: media.copyWith(
              textScaler: TextScaler.linear(
                AppSettingsController.instance.largeFontMode ? 1.28 : 1.0,
              ),
            ),
            child: child!,
          );
        },
        home: FutureBuilder<_StartDestination>(
          future: _startDestination,
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            return switch (snapshot.data) {
              _StartDestination.main => const MainScreen(),
              _StartDestination.patient => const PatientScreen(),
              _ => const OnboardingScreen(),
            };
          },
        ),
      ),
    );
  }
}

class RecordingInfo {
  final String fileName;
  final DateTime startTime;
  final DateTime endTime;
  final bool bluetooth;

  RecordingInfo({
    required this.fileName,
    required this.startTime,
    required this.endTime,
    required this.bluetooth,
  });

  Map<String, dynamic> toJson() => {
    'fileName': fileName,
    'startTime': startTime.toIso8601String(),
    'endTime': endTime.toIso8601String(),
    'bluetooth': bluetooth,
  };

  factory RecordingInfo.fromJson(Map<String, dynamic> json) {
    return RecordingInfo(
      fileName: json['fileName'],
      startTime: DateTime.parse(json['startTime']),
      endTime: DateTime.parse(json['endTime']),
      bluetooth: json['bluetooth'],
    );
  }
}

class RecordingSession {
  final DateTime startTime;
  DateTime? endTime;
  final List<int> ecgData;
  final bool bluetoothConnected;

  RecordingSession({
    required this.startTime,
    required this.ecgData,
    required this.bluetoothConnected,
    this.endTime,
  });

  Duration get duration {
    if (endTime == null) return Duration.zero;
    return endTime!.difference(startTime);
  }

  String get formattedDuration {
    final english = AppSettingsController.instance.languageCode == 'en';
    if (endTime == null) return english ? 'In progress' : 'В процессе';
    final diff = duration;
    final hours = diff.inHours;
    final minutes = diff.inMinutes.remainder(60);
    final seconds = diff.inSeconds.remainder(60);

    if (hours > 0) {
      return english
          ? '$hours h ${minutes.toString().padLeft(2, '0')} min'
          : '$hours ч ${minutes.toString().padLeft(2, '0')} мин';
    } else if (minutes > 0) {
      return english
          ? '$minutes min ${seconds.toString().padLeft(2, '0')} sec'
          : '$minutes мин ${seconds.toString().padLeft(2, '0')} сек';
    } else {
      return english ? '$seconds sec' : '$seconds сек';
    }
  }

  String get formattedTimeRange {
    final startStr =
        '${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')}:${startTime.second.toString().padLeft(2, '0')}';
    if (endTime == null) return '$startStr - ...';
    final endStr =
        '${endTime!.hour.toString().padLeft(2, '0')}:${endTime!.minute.toString().padLeft(2, '0')}:${endTime!.second.toString().padLeft(2, '0')}';
    return '$startStr - $endStr';
  }
}

class _ParsedEcgSample {
  const _ParsedEcgSample(this.value, {this.timeSeconds});

  final int value;
  final double? timeSeconds;
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  static const double _ecgSampleRate = 250.0;

  String deviceStatus = "Устройство не выбрано";
  List<double> ecgPoints = [];
  List<int> ecgRecord = [];
  int heartRate = 0;
  late final HeartMonitor _heartMonitor = HeartMonitor(_ecgSampleRate);
  final List<int> _normalizationBuffer = [];
  final List<int> _displayNormalizationBuffer = [];
  String _bleTextBuffer = '';
  double _lastDisplayValue = 0.0;
  DateTime? _lastSampleAt;
  Timer? _signalWatchdog;
  bool _signalLossAlarm = false;
  final Set<String> _activeNotificationKeys = {};

  // Переменные состояния для батареи
  int batteryLevel = 100;
  bool lowBatteryShown = false;

  // Переменные для проверки электродов
  List<int> electrodeCheckBuffer = [];
  bool electrodeDisconnected = false;

  // Сессии записи
  List<RecordingInfo> recordingSessions = [];
  List<RecordingSession> offlineSessions = [];
  RecordingSession? currentSession;

  BluetoothDevice? device;
  BluetoothCharacteristic? characteristic;
  List<ScanResult> availableDevices = [];

  StreamSubscription<List<ScanResult>>? _scanSubscription;
  StreamSubscription<BluetoothConnectionState>? _connectionSubscription;
  StreamSubscription<List<int>>? _valueSubscription;
  Timer? _reconnectTimer;
  bool _isScanning = false;
  bool _isConnecting = false;
  bool _isConfiguringConnection = false;
  bool _autoReconnectEnabled = true;
  bool _hasConnectedBluetoothDevice = false;
  bool _isBluetoothConnected = false;

  // Детали уведомления
  late AndroidNotificationDetails androidNotificationDetails;
  late NotificationDetails notificationDetails;

  @override
  void initState() {
    super.initState();
    _setupNotificationDetails();
    _initBluetooth();
    _loadSessions();
    _signalWatchdog = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _checkSignalTimeout(),
    );
  }

  void _setupNotificationDetails() {
    androidNotificationDetails = const AndroidNotificationDetails(
      'ecg_alerts_channel',
      'Уведомления ЭКГ',
      channelDescription:
          'Уведомления о состоянии устройства, сигнала и сердечного ритма',
      importance: Importance.high,
      priority: Priority.high,
    );
    notificationDetails = NotificationDetails(
      android: androidNotificationDetails,
    );
  }

  @override
  void dispose() {
    _autoReconnectEnabled = false;
    _signalWatchdog?.cancel();
    _reconnectTimer?.cancel();
    _scanSubscription?.cancel();
    _connectionSubscription?.cancel();
    _valueSubscription?.cancel();
    FlutterBluePlus.stopScan();
    _saveSessions();
    super.dispose();
  }

  Future<String> _saveRecordingToFile(RecordingSession session) async {
    final dir = await getApplicationDocumentsDirectory();
    final fileName = "ecg_${session.startTime.millisecondsSinceEpoch}.csv";
    final file = File("${dir.path}/$fileName");
    await file.writeAsString(session.ecgData.join("\n"));
    return fileName;
  }

  Future<void> _loadSessions() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList('recordings') ?? [];

    setState(() {
      recordingSessions = list
          .map((e) => RecordingInfo.fromJson(jsonDecode(e)))
          .toList();
    });
  }

  Future<void> _saveSessions() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = recordingSessions
        .map((e) => jsonEncode(e.toJson()))
        .toList();
    await prefs.setStringList('recordings', jsonList);
  }

  Future<void> _initBluetooth() async {
    await [
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.location,
      Permission.notification,
    ].request();

    final prefs = await SharedPreferences.getInstance();
    final savedDeviceId = prefs.getString('lastBluetoothDeviceId');
    if (!mounted) return;

    if (savedDeviceId == null || savedDeviceId.isEmpty) {
      setState(() {
        deviceStatus = "Нажмите 'Выбрать устройство'";
      });
      return;
    }

    final savedDevice = BluetoothDevice.fromId(savedDeviceId);
    await _connectToDevice(savedDevice, restored: true);
  }

  Future<void> _startRecordingSession() async {
    _heartMonitor.reset();
    _normalizationBuffer.clear();
    _displayNormalizationBuffer.clear();
    _bleTextBuffer = '';
    _lastDisplayValue = 0.0;
    _lastSampleAt = null;
    heartRate = 0;

    currentSession = RecordingSession(
      startTime: DateTime.now(),
      bluetoothConnected: true,
      ecgData: [],
    );

    setState(() {});
    print("📊 Начата запись сессии в ${currentSession!.startTime}");
  }

  Future<void> _endRecordingSession() async {
    if (currentSession == null) return;

    currentSession!.endTime = DateTime.now();

    final fileName = await _saveRecordingToFile(currentSession!);

    recordingSessions.insert(
      0,
      RecordingInfo(
        fileName: fileName,
        startTime: currentSession!.startTime,
        endTime: currentSession!.endTime!,
        bluetooth: true,
      ),
    );

    await _saveSessions();

    currentSession = null;

    setState(() {});
  }

  Future<void> _showAppNotification(int id, String title, String body) async {
    await flutterLocalNotificationsPlugin.show(
      id,
      tr(title),
      tr(body),
      notificationDetails,
    );
  }

  Future<bool> _isNotificationAllowed(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return switch (key) {
      'signal_loss' => prefs.getBool('connectionNotification') ?? true,
      'electrode' => prefs.getBool('electrodeNotification') ?? true,
      _ => true,
    };
  }

  Future<void> _setNotificationAlert({
    required String key,
    required bool active,
    required int notificationId,
    required String title,
    required String body,
  }) async {
    if (active) {
      final allowed = await _isNotificationAllowed(key);
      if (!allowed) return;
      if (_activeNotificationKeys.add(key)) {
        _showAppNotification(notificationId, title, body);
      }
    } else {
      _activeNotificationKeys.remove(key);
    }
  }

  // Функция отображения уведомления
  Future<void> showLowBatteryNotification() async {
    final prefs = await SharedPreferences.getInstance();
    final allowed = prefs.getBool('lowBatteryNotification') ?? true;
    if (!allowed) return;

    await _showAppNotification(
      1,
      'Низкий заряд аккумулятора',
      'Заряд устройства менее 20%',
    );
  }

  void _checkElectrodes() {
    if (electrodeCheckBuffer.length < 300) return;

    int minVal = electrodeCheckBuffer.reduce((a, b) => a < b ? a : b);
    int maxVal = electrodeCheckBuffer.reduce((a, b) => a > b ? a : b);

    int amplitude = maxVal - minVal;

    if (amplitude < 20) {
      if (!electrodeDisconnected) {
        electrodeDisconnected = true;
        _setNotificationAlert(
          key: 'electrode',
          active: true,
          notificationId: 2,
          title: 'Ошибка электродов',
          body: 'Возможно один или несколько электродов отключены.',
        );
        _showElectrodeError();
      }
    } else {
      electrodeDisconnected = false;
      _setNotificationAlert(
        key: 'electrode',
        active: false,
        notificationId: 2,
        title: 'Ошибка электродов',
        body: 'Возможно один или несколько электродов отключены.',
      );
    }
  }

  void _showElectrodeError() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(tr("Ошибка электродов")),
        content: Text(tr("Возможно один или несколько электродов отключены.")),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  double _normalizeEcgSample(int ecgValue) {
    _normalizationBuffer.add(ecgValue);
    if (_normalizationBuffer.length > 500) {
      _normalizationBuffer.removeAt(0);
    }

    final minVal = _normalizationBuffer.reduce((a, b) => a < b ? a : b);
    final maxVal = _normalizationBuffer.reduce((a, b) => a > b ? a : b);
    final amplitude = maxVal - minVal;

    if (amplitude < 1) return 0.0;

    final normalized = (ecgValue - minVal) / amplitude;
    // Keep the detector in the expected "normal signal ~1, R peak ~1.2"
    // domain while avoiding occasional outliers.
    return (normalized * 1.2).clamp(0.0, 1.2);
  }

  bool _looksLikeTextEcgPacket(List<int> value) {
    if (_bleTextBuffer.isNotEmpty) return true;
    return value.any((byte) => byte == 44 || byte == 10 || byte == 13);
  }

  _ParsedEcgSample? _parseTextEcgLine(String line) {
    final trimmed = line.trim();
    if (trimmed.isEmpty) return null;

    final parts = trimmed.split(',');
    if (parts.length >= 2) {
      final timestampMs = int.tryParse(parts[0].trim());
      final ecgValue = int.tryParse(parts[1].trim());
      if (ecgValue == null) return null;

      return _ParsedEcgSample(
        ecgValue,
        timeSeconds: timestampMs == null ? null : timestampMs / 1000.0,
      );
    }

    final ecgValue = int.tryParse(trimmed);
    if (ecgValue == null) return null;
    return _ParsedEcgSample(ecgValue);
  }

  _ParsedEcgSample _parseBinaryEcgValue(List<int> value) {
    if (value.length >= 2) {
      return _ParsedEcgSample(value[0] | (value[1] << 8));
    }
    return _ParsedEcgSample(value[0]);
  }

  List<_ParsedEcgSample> _extractEcgValues(List<int> value) {
    if (_looksLikeTextEcgPacket(value)) {
      _bleTextBuffer += utf8.decode(value, allowMalformed: true);
      final lines = _bleTextBuffer.split(RegExp(r'\r?\n'));
      _bleTextBuffer = lines.removeLast();

      return [
        for (final line in lines)
          if (_parseTextEcgLine(line) != null) _parseTextEcgLine(line)!,
      ];
    }

    return [_parseBinaryEcgValue(value)];
  }

  double _normalizeEcgForChart(int ecgValue) {
    _displayNormalizationBuffer.add(ecgValue);
    if (_displayNormalizationBuffer.length > 300) {
      _displayNormalizationBuffer.removeAt(0);
    }

    final minVal = _displayNormalizationBuffer.reduce((a, b) => a < b ? a : b);
    final maxVal = _displayNormalizationBuffer.reduce((a, b) => a > b ? a : b);
    final amplitude = (maxVal - minVal) / 2.0;

    if (amplitude < 1) {
      _lastDisplayValue *= 0.92;
      return _lastDisplayValue;
    }

    final center = (maxVal + minVal) / 2.0;
    final centered = ((ecgValue - center) / amplitude).clamp(-1.4, 1.4);
    final smoothed = _lastDisplayValue * 0.55 + centered * 0.45;
    _lastDisplayValue = smoothed;
    return smoothed;
  }

  void _processHeartSample(int ecgValue, {double? timeSeconds}) {
    final normalizedSample = _normalizeEcgSample(ecgValue);
    _heartMonitor.processSample(normalizedSample, time: timeSeconds);
    _syncHeartMonitorAlarms();
  }

  void _syncHeartMonitorAlarms() {
    heartRate = _heartMonitor.heartRate;

    _setNotificationAlert(
      key: 'asystole',
      active: _heartMonitor.asystoleAlarm,
      notificationId: 10,
      title: 'Асистолия',
      body: 'Нет R-пиков 4 секунды или более.',
    );
    _setNotificationAlert(
      key: 'bradycardia',
      active: _heartMonitor.bradycardiaAlarm,
      notificationId: 11,
      title: 'Экстремальная брадикардия',
      body: 'ЧСС ниже 40 уд/мин в течение 5 последовательных ударов.',
    );
    _setNotificationAlert(
      key: 'tachycardia',
      active: _heartMonitor.tachycardiaAlarm,
      notificationId: 12,
      title: 'Экстремальная тахикардия',
      body: 'ЧСС выше 140 уд/мин в течение 17 последовательных ударов.',
    );
  }

  void _checkSignalTimeout() {
    final lastSampleAt = _lastSampleAt;
    final shouldAlarm =
        _hasConnectedBluetoothDevice &&
        currentSession != null &&
        lastSampleAt != null &&
        DateTime.now().difference(lastSampleAt) >= const Duration(seconds: 3);

    if (_signalLossAlarm != shouldAlarm) {
      _signalLossAlarm = shouldAlarm;
      _setNotificationAlert(
        key: 'signal_loss',
        active: shouldAlarm,
        notificationId: 3,
        title: 'Потеря сигнала',
        body: 'Приложение не получает данные от устройства мониторирования.',
      );
    }
  }

  Future<void> addEvent() async {
    final event = await showEventEditor(context);
    if (event != null) await EventStore.add(event);
  }

  Future<void> _showDeviceSelectionDialog() async {
    await FlutterBluePlus.stopScan();
    _scanSubscription?.cancel();

    setState(() {
      availableDevices.clear();
      _isScanning = true;
      deviceStatus = "Поиск устройств...";
    });

    _scanSubscription = FlutterBluePlus.scanResults.listen((results) {
      print("RESULTS COUNT = ${results.length}");

      setState(() {
        for (final result in results) {
          print(
            "DEVICE: ${result.device.platformName} "
            "${result.device.remoteId}",
          );

          final exists = availableDevices.any(
            (e) => e.device.remoteId == result.device.remoteId,
          );
          if (!exists) {
            availableDevices.add(result);
          }
        }
      });
    });

    await FlutterBluePlus.startScan(
      timeout: const Duration(seconds: 10),
      androidUsesFineLocation: true,
    );

    Future.delayed(const Duration(seconds: 10), () {
      if (mounted) {
        setState(() {
          _isScanning = false;
        });
        _showDevicesListDialog();
      }
    });
  }

  Future<void> _showDevicesListDialog() async {
    if (availableDevices.isEmpty) {
      setState(() {
        deviceStatus = "Устройства не найдены";
      });

      await showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(tr("Устройства не найдены")),
          content: Text(tr("Попробуйте повторить поиск")),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _showDeviceSelectionDialog();
              },
              child: Text(tr("Повторить")),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(tr("Закрыть")),
            ),
          ],
        ),
      );
      return;
    }

    BluetoothDevice? selectedDevice = await showDialog<BluetoothDevice>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr("Выберите устройство")),
        content: SizedBox(
          width: double.maxFinite,
          height: 400,
          child: ListView.builder(
            itemCount: availableDevices.length,
            itemBuilder: (context, index) {
              final result = availableDevices[index];

              return ListTile(
                leading: const Icon(Icons.bluetooth),
                title: Text(
                  result.device.platformName.isEmpty
                      ? tr("Без имени")
                      : result.device.platformName,
                ),
                subtitle: Text(result.device.remoteId.toString()),
                trailing: Text("${result.rssi} dBm"),
                onTap: () => Navigator.pop(context, result.device),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(tr("Отмена")),
          ),
        ],
      ),
    );

    if (selectedDevice != null) {
      await _connectToDevice(selectedDevice);
    }
  }

  Future<void> _connectToDevice(
    BluetoothDevice targetDevice, {
    bool restored = false,
  }) async {
    if (_isConnecting) return;
    _isConnecting = true;

    try {
      await FlutterBluePlus.stopScan();
      _scanSubscription?.cancel();
      _autoReconnectEnabled = true;

      final previousDevice = device;
      if (previousDevice != null && previousDevice != targetDevice) {
        _autoReconnectEnabled = false;
        await _connectionSubscription?.cancel();
        await _valueSubscription?.cancel();
        try {
          await previousDevice.disconnect();
        } catch (_) {}
        _autoReconnectEnabled = true;
      }

      await _connectionSubscription?.cancel();
      await _valueSubscription?.cancel();

      if (!mounted) return;
      setState(() {
        deviceStatus = restored
            ? "Повторное подключение..."
            : "Подключение к ${targetDevice.platformName}...";
        device = targetDevice;
        characteristic = null;
        _isBluetoothConnected = false;
      });

      _connectionSubscription = targetDevice.connectionState.listen(
        (state) => _handleConnectionState(targetDevice, state),
      );

      if (restored) {
        await targetDevice.connect(autoConnect: true, mtu: null);
      } else {
        await targetDevice.connect(timeout: const Duration(seconds: 15));
        // Register Android/iOS native auto-connect for future signal loss.
        await targetDevice.connect(autoConnect: true, mtu: null);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          deviceStatus = restored
              ? "Ожидание устройства..."
              : "Ошибка подключения";
          device = targetDevice;
          _isBluetoothConnected = false;
        });
      }

      // Keep native auto-connect active even if the immediate attempt failed.
      if (_autoReconnectEnabled) {
        try {
          await targetDevice.connect(autoConnect: true, mtu: null);
        } catch (_) {}
      }
    } finally {
      _isConnecting = false;
    }
  }

  Future<void> _handleConnectionState(
    BluetoothDevice targetDevice,
    BluetoothConnectionState state,
  ) async {
    if (!mounted || device != targetDevice) return;

    if (state == BluetoothConnectionState.disconnected) {
      final shouldNotifyDisconnect =
          _hasConnectedBluetoothDevice && _autoReconnectEnabled;
      _signalLossAlarm = shouldNotifyDisconnect;
      _setNotificationAlert(
        key: 'signal_loss',
        active: shouldNotifyDisconnect,
        notificationId: 3,
        title: 'Потеря сигнала',
        body: 'Приложение не получает данные от устройства мониторирования.',
      );
      await _valueSubscription?.cancel();
      _valueSubscription = null;
      characteristic = null;
      await _endRecordingSession();
      if (!mounted || device != targetDevice) return;
      setState(() {
        _isBluetoothConnected = false;
        deviceStatus = _autoReconnectEnabled
            ? "Повторное подключение..."
            : "Устройство отключено";
      });
      if (_autoReconnectEnabled) {
        _scheduleReconnect(targetDevice);
      }
      return;
    }

    if (state == BluetoothConnectionState.connected) {
      await _configureDeviceConnection(targetDevice);
    }
  }

  void _scheduleReconnect(BluetoothDevice targetDevice) {
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(const Duration(seconds: 2), () async {
      if (!mounted ||
          !_autoReconnectEnabled ||
          device != targetDevice ||
          _isBluetoothConnected) {
        return;
      }

      await _connectToDevice(targetDevice, restored: true);
    });
  }

  Future<void> _configureDeviceConnection(BluetoothDevice targetDevice) async {
    if (_isConfiguringConnection || device != targetDevice) return;
    _isConfiguringConnection = true;
    try {
      await _endRecordingSession();
      if (!mounted || device != targetDevice || targetDevice.isDisconnected) {
        return;
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('lastBluetoothDeviceId', targetDevice.remoteId.str);
      _reconnectTimer?.cancel();
      setState(() {
        _hasConnectedBluetoothDevice = true;
        _isBluetoothConnected = true;
        final name = targetDevice.platformName.isEmpty
            ? targetDevice.remoteId.str
            : targetDevice.platformName;
        deviceStatus = "Подключено к $name";
      });
      await discoverServices();
    } finally {
      _isConfiguringConnection = false;
    }
  }

  Future<void> discoverServices() async {
    if (device == null) return;

    try {
      List<BluetoothService> services = await device!.discoverServices();

      for (BluetoothService service in services) {
        for (BluetoothCharacteristic c in service.characteristics) {
          if (c.properties.notify) {
            characteristic = c;
            await _setupCharacteristic();
            return;
          }
        }
      }

      setState(() {
        deviceStatus = "Не найдена характеристика для данных";
      });
    } catch (e) {
      setState(() {
        deviceStatus = "Ошибка сервисов";
      });
    }
  }

  Future<void> _setupCharacteristic() async {
    if (characteristic == null) return;

    try {
      await characteristic!.setNotifyValue(true);

      await _valueSubscription?.cancel();
      _valueSubscription = characteristic!.lastValueStream.listen((value) {
        if (value.isNotEmpty) {
          final isTextPacket = _looksLikeTextEcgPacket(value);
          final ecgValues = _extractEcgValues(value);
          if (ecgValues.isEmpty) return;

          _lastSampleAt = DateTime.now();
          if (_signalLossAlarm) {
            _signalLossAlarm = false;
            _setNotificationAlert(
              key: 'signal_loss',
              active: false,
              notificationId: 3,
              title: 'Потеря сигнала',
              body:
                  'Приложение не получает данные от устройства мониторирования.',
            );
          }

          // Извлечение уровня заряда батареи (первый байт пакета)
          // Предполагаем, что data[0] содержит уровень батареи
          if (!isTextPacket && value.isNotEmpty) {
            final newBatteryLevel = value[0];

            setState(() {
              batteryLevel = newBatteryLevel;
            });

            // Проверка уровня батареи
            if (batteryLevel <= 20 && !lowBatteryShown) {
              lowBatteryShown = true;
              showLowBatteryNotification();
            }

            if (batteryLevel > 25) {
              lowBatteryShown = false;
            }
          }

          for (final ecgSample in ecgValues) {
            final ecgValue = ecgSample.value;
            final displayValue = _normalizeEcgForChart(ecgValue);

            // Сохраняем данные в сессию, если она активна
            if (currentSession != null) {
              currentSession!.ecgData.add(ecgValue);
            }

            _processHeartSample(ecgValue, timeSeconds: ecgSample.timeSeconds);

            setState(() {
              ecgPoints.add(displayValue);
              ecgRecord.add(ecgValue);

              electrodeCheckBuffer.add(ecgValue);

              if (electrodeCheckBuffer.length > 300) {
                electrodeCheckBuffer.removeAt(0);
              }

              _checkElectrodes();

              if (ecgPoints.length > 220) {
                ecgPoints.removeAt(0);
              }
            });
          }
        }
      });
      device?.cancelWhenDisconnected(_valueSubscription!);

      setState(() {
        deviceStatus = "Получение данных...";
      });

      // Начинаем запись сессии
      await _startRecordingSession();
    } catch (e) {
      setState(() {
        deviceStatus = "Ошибка настройки данных";
      });
    }
  }

  Future<void> _disconnectBluetoothSafely() async {
    final targetDevice = device;
    if (targetDevice == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(tr('Отключить Bluetooth-устройство?')),
        content: Text(
          tr('Вы уверены, что хотите безопасно отключить устройство?'),
        ),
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

    if (confirmed != true) return;

    _autoReconnectEnabled = false;
    _reconnectTimer?.cancel();
    await _valueSubscription?.cancel();
    await _connectionSubscription?.cancel();
    _valueSubscription = null;
    _connectionSubscription = null;
    await _endRecordingSession();

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('lastBluetoothDeviceId');

    _setNotificationAlert(
      key: 'signal_loss',
      active: false,
      notificationId: 3,
      title: 'Потеря сигнала',
      body: 'Приложение не получает данные от устройства мониторирования.',
    );

    if (mounted) {
      setState(() {
        device = null;
        characteristic = null;
        _lastSampleAt = null;
        _signalLossAlarm = false;
        _hasConnectedBluetoothDevice = false;
        _isBluetoothConnected = false;
        deviceStatus = 'Устройство отключено';
      });
    }

    try {
      if (!targetDevice.isDisconnected) {
        await targetDevice.disconnect();
      }
    } catch (_) {}
  }

  // Recording history is retained internally for possible future use.
  // ignore: unused_element
  void _showHistoryDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.8,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) {
          return Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  tr('История записей'),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF3478F6),
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    children: [
                      // Записи BLE
                      if (recordingSessions.isNotEmpty) ...[
                        Text(
                          tr('Записи BLE'),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Divider(color: Color(0xFF3478F6), thickness: 2),
                        ...recordingSessions.map(
                          (session) => Card(
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            child: ListTile(
                              leading: Icon(
                                Icons.bluetooth,
                                color: session.bluetooth
                                    ? Colors.blue
                                    : Colors.grey,
                              ),
                              title: Text(
                                '${session.startTime.hour.toString().padLeft(2, '0')}:${session.startTime.minute.toString().padLeft(2, '0')}:${session.startTime.second.toString().padLeft(2, '0')} - ${session.endTime.hour.toString().padLeft(2, '0')}:${session.endTime.minute.toString().padLeft(2, '0')}:${session.endTime.second.toString().padLeft(2, '0')}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('${tr('Файл')}: ${session.fileName}'),
                                ],
                              ),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () {
                                Navigator.pop(context);
                                _showSessionInfo(session);
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Записи без Bluetooth
                      if (offlineSessions.isNotEmpty) ...[
                        Text(
                          tr('Записи без Bluetooth'),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Divider(color: Color(0xFF3478F6), thickness: 2),
                        ...offlineSessions.map(
                          (session) => Card(
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            child: ListTile(
                              leading: const Icon(
                                Icons.sd_storage,
                                color: Colors.grey,
                              ),
                              title: Text(
                                session.formattedTimeRange,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${tr('Длительность')}: ${session.formattedDuration}',
                                  ),
                                  Text(
                                    '${tr('Точек данных')}: ${session.ecgData.length}',
                                  ),
                                ],
                              ),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () {
                                Navigator.pop(context);
                                _showSessionDetails(session);
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      if (recordingSessions.isEmpty && offlineSessions.isEmpty)
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.all(32),
                            child: Text(
                              tr('Нет записей'),
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showSessionInfo(RecordingInfo info) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr('Информация о записи')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${tr('Начало')}: ${info.startTime}'),
            const SizedBox(height: 8),
            Text('${tr('Конец')}: ${info.endTime}'),
            const SizedBox(height: 8),
            Text('${tr('Файл')}: ${info.fileName}'),
            const SizedBox(height: 8),
            Text(
              '${tr('Тип')}: ${tr(info.bluetooth ? "Bluetooth" : "Оффлайн")}',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(tr('Закрыть')),
          ),
        ],
      ),
    );
  }

  void _showSessionDetails(RecordingSession session) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr('Детали записи')),
        content: Container(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${tr('Начало')}: ${session.startTime}'),
              const SizedBox(height: 8),
              Text(
                '${tr('Конец')}: ${session.endTime?.toString() ?? tr("Не завершена")}',
              ),
              const SizedBox(height: 8),
              Text('${tr('Длительность')}: ${session.formattedDuration}'),
              const SizedBox(height: 8),
              Text(
                '${tr('Тип')}: ${tr(session.bluetoothConnected ? "Bluetooth" : "Оффлайн")}',
              ),
              const SizedBox(height: 8),
              Text('${tr('Количество точек')}: ${session.ecgData.length}'),
              const SizedBox(height: 16),
              if (session.ecgData.isNotEmpty) ...[
                Text(
                  '${tr('Мин')}: ${session.ecgData.reduce((a, b) => a < b ? a : b)}',
                ),
                Text(
                  '${tr('Макс')}: ${session.ecgData.reduce((a, b) => a > b ? a : b)}',
                ),
                Text(
                  '${tr('Среднее')}: ${(session.ecgData.reduce((a, b) => a + b) / session.ecgData.length).toStringAsFixed(2)}',
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(tr('Закрыть')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ЭКГ И ТОЧКА'),
        centerTitle: true,
        backgroundColor: Color(0xFF3478F6),
        foregroundColor: Colors.white,
        actions: [
          if (_isBluetoothConnected)
            IconButton(
              tooltip: tr('Безопасно отключить Bluetooth'),
              onPressed: _disconnectBluetoothSafely,
              icon: const Icon(Icons.bluetooth_disabled),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isScanning ? null : _showDeviceSelectionDialog,
                icon: _isScanning
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : const Icon(Icons.bluetooth_searching),
                label: Text(
                  tr(_isScanning ? "Поиск..." : "Выбрать устройство"),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF3478F6),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            _buildInfoCard(
              title: tr("Статус устройства"),
              value: trStatus(deviceStatus),
            ),
            const SizedBox(height: 12),

            // Индикатор активной записи
            if (currentSession != null && currentSession!.endTime == null)
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      tr('ИДЕТ ЗАПИСЬ'),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      currentSession!.formattedDuration,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),

            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Color(0xFF3478F6), width: 2),
                borderRadius: BorderRadius.circular(12),
                color: Theme.of(context).colorScheme.surface,
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Column(
                      children: [
                        Text(
                          tr('Батарея'),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF3478F6),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '$batteryLevel%',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: batteryLevel > 20
                                ? Colors.green
                                : batteryLevel > 10
                                ? Color(0xFF3478F6)
                                : Colors.red,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        Text(
                          tr('Связь'),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF3478F6),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          tr(device != null ? 'Подключено' : 'Нет связи'),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: device != null ? Colors.green : Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            Container(
              height: 165,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Color(0xFF3478F6), width: 1),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                child: LineChart(
                  LineChartData(
                    minX: 0,
                    maxX: ecgPoints.length > 1
                        ? (ecgPoints.length - 1).toDouble()
                        : 220.0,
                    minY: -1.5,
                    maxY: 1.5,
                    clipData: const FlClipData.all(),
                    titlesData: const FlTitlesData(show: false),
                    lineTouchData: const LineTouchData(enabled: false),
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: true,
                      horizontalInterval: 0.5,
                      verticalInterval: 25,
                      getDrawingHorizontalLine: (value) => FlLine(
                        color: Color(0xFF3478F6).withValues(alpha: 0.10),
                        strokeWidth: 1,
                      ),
                      getDrawingVerticalLine: (value) => FlLine(
                        color: Color(0xFF3478F6).withValues(alpha: 0.06),
                        strokeWidth: 1,
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    lineBarsData: [
                      LineChartBarData(
                        isCurved: true,
                        curveSmoothness: 0.18,
                        barWidth: 2.4,
                        isStrokeCapRound: true,
                        dotData: const FlDotData(show: false),
                        color: Color(0xFF3478F6),
                        belowBarData: BarAreaData(
                          show: true,
                          color: Color(0xFF3478F6).withValues(alpha: 0.08),
                        ),
                        spots: List.generate(
                          ecgPoints.length,
                          (index) => FlSpot(index.toDouble(), ecgPoints[index]),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                border: Border.all(color: Color(0xFF3478F6), width: 2),
                borderRadius: BorderRadius.circular(12),
                color: Theme.of(context).colorScheme.surface,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      tr('ЧСС'),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF3478F6),
                      ),
                    ),
                    const SizedBox(width: 24),
                    Text(
                      heartRate.toString(),
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(tr('уд/мин'), style: const TextStyle(fontSize: 15)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: addEvent,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF3478F6),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  tr('ОТМЕТИТЬ СОБЫТИЕ'),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  foregroundColor: Color(0xFF3478F6),
                  side: const BorderSide(color: Color(0xFF3478F6), width: 2),
                  padding: const EdgeInsets.all(16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  tr('ОТПРАВИТЬ ВРАЧУ'),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: 0,
        onSelected: (index) {
          if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const EventsScreen()),
            );
          }
          if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const InstructionScreen(),
              ),
            );
          }
          if (index == 3) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ProfileScreen()),
            );
          }
          if (index == 4) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const SettingsScreen()),
            );
          }
        },
      ),
    );
  }

  Widget _buildInfoCard({required String title, required String value}) {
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
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF3478F6),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              value,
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
