import 'package:device_calendar/device_calendar.dart';

/// Thrown when the underlying `device_calendar` plugin reports errors for
/// an operation (permission denial, invalid arguments, platform failure).
class CalendarServiceException implements Exception {
  final String message;

  CalendarServiceException(this.message);

  @override
  String toString() => 'CalendarServiceException: $message';
}

/// Wraps the `device_calendar` plugin (Android `CalendarContract` provider)
/// so the agentic AI-reply feature (`lib/llm/calendar_tool.dart` ->
/// `reply_agent.dart`) can check availability and create events without
/// touching the plugin's `Result<T>` wrapper directly.
class CalendarService {
  final DeviceCalendarPlugin _plugin;

  CalendarService({DeviceCalendarPlugin? plugin})
      : _plugin = plugin ?? DeviceCalendarPlugin();

  /// Requests calendar read/write permission from the user.
  ///
  /// Returns whether permission was granted. Does not throw on denial -
  /// callers should treat `false` as "no calendar access" and degrade
  /// gracefully (e.g. skip calendar tools in the reply agent).
  Future<bool> requestPermissions() async {
    final result = await _plugin.requestPermissions();
    return result.isSuccess && (result.data ?? false);
  }

  /// Checks whether calendar read/write permission is currently granted,
  /// without prompting the user.
  Future<bool> hasPermissions() async {
    final result = await _plugin.hasPermissions();
    return result.isSuccess && (result.data ?? false);
  }

  /// Retrieves all calendars available on the device.
  Future<List<Calendar>> listCalendars() async {
    final result = await _plugin.retrieveCalendars();
    if (!result.isSuccess || result.data == null) {
      throw CalendarServiceException(_errorMessage(result.errors));
    }
    return result.data!.toList();
  }

  /// Retrieves events in `[start, end]` for the given calendar.
  Future<List<Event>> getEvents({
    required String calendarId,
    required DateTime start,
    required DateTime end,
  }) async {
    final result = await _plugin.retrieveEvents(
      calendarId,
      RetrieveEventsParams(startDate: start, endDate: end),
    );
    if (!result.isSuccess || result.data == null) {
      throw CalendarServiceException(_errorMessage(result.errors));
    }
    return result.data!.toList();
  }

  /// Creates a new event on the given calendar.
  ///
  /// Returns the new event's id, or `null` if the plugin reported failure.
  Future<String?> createEvent({
    required String calendarId,
    required String title,
    required DateTime start,
    required DateTime end,
    String? description,
    String? location,
  }) async {
    final event = Event(
      calendarId,
      title: title,
      start: TZDateTime.from(start, local),
      end: TZDateTime.from(end, local),
      description: description,
      location: location,
    );

    final result = await _plugin.createOrUpdateEvent(event);
    if (result == null || !result.isSuccess) {
      return null;
    }
    return result.data;
  }

  String _errorMessage(List<ResultError> errors) {
    if (errors.isEmpty) return 'Unknown device_calendar error';
    return errors.map((e) => e.errorMessage).join('; ');
  }
}
