import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../domain/connections.dart';
import 'phone_calendar.dart';

/// Choices and the calendar mark stay on this device.
class SharingStorage implements SharingStore, CalendarMarkStore {
  const SharingStorage();
  static const _storage = FlutterSecureStorage(
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.unlocked_this_device,
    ),
  );
  static const _holder = 'dd.sharing.v1.holder', _mark = 'dd.sharing.v1.mark';
  static String _key(String owner) => 'dd.sharing.v1.owner.$owner';

  @override
  Future<Sharing> read(String owner) async =>
      decodeSharing(await _storage.read(key: _key(owner)));
  @override
  Future<void> write(String owner, Sharing sharing) =>
      _storage.write(key: _key(owner), value: encodeSharing(sharing));
  @override
  Future<String?> holder() => _storage.read(key: _holder);
  @override
  Future<void> hold(String? owner) =>
      _storage.write(key: _holder, value: owner);

  @override
  Future<CalendarMark?> readMark() async {
    final text = await _storage.read(key: _mark);
    if (text == null) return null;
    final data = jsonDecode(text) as Map<String, dynamic>;
    return (id: data['id'] as String, own: data['own'] as bool);
  }

  @override
  Future<void> writeMark(CalendarMark? mark) => _storage.write(
    key: _mark,
    value: mark == null ? null : jsonEncode({'id': mark.id, 'own': mark.own}),
  );
}

String encodeSharing(Sharing value) => jsonEncode({
  'calendar': value.calendar.name,
  if (value.target case final target?)
    'target': {'id': target.id, 'name': target.name, 'account': target.account},
  'calendarNames': value.calendarNames,
  'small': value.small,
  'medium': value.medium,
  'widgetNames': value.widgetNames,
});

/// Unreadable data falls back to the defaults, which show no names.
Sharing decodeSharing(String? text) {
  if (text == null) return defaultSharing;
  try {
    final data = jsonDecode(text) as Map<String, dynamic>;
    final target = data['target'] as Map<String, dynamic>?;
    return (
      calendar: CalendarMode.values.byName(data['calendar']),
      target: target == null
          ? null
          : (
              id: target['id'] as String,
              name: target['name'] as String,
              account: target['account'] as String,
            ),
      calendarNames: data['calendarNames'] as bool,
      small: data['small'] as bool,
      medium: data['medium'] as bool,
      widgetNames: data['widgetNames'] as bool,
    );
  } catch (_) {
    return defaultSharing;
  }
}
