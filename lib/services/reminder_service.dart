import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

import '../data/database/app_database.dart';
import '../utils/formatters.dart';

/// Recordatorios de compromisos como notificaciones del teléfono.
///
/// Las notificaciones las programa Android: llegan aunque la app esté
/// cerrada y se conservan al reiniciar el teléfono. La app no queda
/// corriendo en segundo plano (no gasta batería).
class ReminderService {
  ReminderService(this._prefs);

  final SharedPreferences _prefs;
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  static const _askedExactKey = 'asked_exact_alarms';

  /// Solo Android (en la web no hay notificaciones programadas).
  bool get _supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  Future<void> init() async {
    if (_ready || !_supported) return;
    // Las fechas se envían como instante exacto (UTC): no hace falta
    // cargar la base de zonas horarias, y la hora local se respeta.
    tz.setLocalLocation(tz.UTC);
    await _plugin.initialize(const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    ));
    _ready = true;
  }

  /// Pide permiso de notificaciones (Android 13+) y, una sola vez, el de
  /// alarmas exactas para que el recordatorio llegue a la hora justa.
  Future<void> ensurePermissions() async {
    if (!_supported) return;
    await init();
    await _android?.requestNotificationsPermission();
    final exact = await _android?.canScheduleExactNotifications() ?? false;
    if (!exact && !(_prefs.getBool(_askedExactKey) ?? false)) {
      await _prefs.setBool(_askedExactKey, true);
      await _android?.requestExactAlarmsPermission();
    }
  }

  /// Momento en que debe sonar el recordatorio (null = sin recordatorio).
  static DateTime? reminderTime(Commitment c) {
    final minutes = c.reminderMinutes;
    if (minutes == null) return null;
    final start = c.startsAt.toLocal();
    // Sin hora: se toma como referencia las 8:00 a. m. de ese día.
    final base = c.hasTime ? start : DateTime(start.year, start.month, start.day, 8);
    return base.subtract(Duration(minutes: minutes));
  }

  Future<void> schedule(Commitment c) async {
    if (!_supported) return;
    await init();
    await _plugin.cancel(c.id);
    final when = reminderTime(c);
    if (c.isDone || when == null || !when.isAfter(DateTime.now())) return;

    final exact = await _android?.canScheduleExactNotifications() ?? false;
    await _plugin.zonedSchedule(
      c.id,
      c.title,
      _body(c),
      tz.TZDateTime.from(when, tz.UTC),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'compromisos',
          'Compromisos',
          channelDescription: 'Recordatorios de tus compromisos',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: exact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  Future<void> cancel(int id) async {
    if (!_supported) return;
    await init();
    await _plugin.cancel(id);
  }

  /// Vuelve a programar todo (al abrir la app). Son pocos: es instantáneo.
  Future<void> syncAll(List<Commitment> commitments) async {
    if (!_supported) return;
    for (final c in commitments) {
      await schedule(c);
    }
  }

  /// "Hoy, 3:00 p. m." / "8 oct 2026 · Todo el día"
  static String _body(Commitment c) {
    final start = c.startsAt.toLocal();
    final today = dateOnly(DateTime.now());
    final day = dateOnly(start);
    final dayLabel = day == today
        ? 'Hoy'
        : day == today.add(const Duration(days: 1))
            ? 'Mañana'
            : formatDate(start);
    return c.hasTime ? '$dayLabel, ${formatTime(start)}' : '$dayLabel · Todo el día';
  }
}
