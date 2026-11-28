import 'dart:convert';

import '../calendar/calendar_service.dart';
import '../core/db/app_database.dart';
import 'litellm_client.dart';
import 'model_registry.dart';

/// Tool function name for the "read" calendar tool.
const String _checkAvailabilityTool = 'check_calendar_availability';

/// Tool function name for the "write" calendar tool.
const String _createEventTool = 'create_calendar_event';

/// Month abbreviations used for the human-readable `calendarActionsTaken`
/// log entries (no `intl` dependency in this project).
const List<String> _monthAbbrev = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// Result of an agentic reply-drafting run: the drafted reply text plus a
/// human-readable log of any calendar tool calls that were executed while
/// producing it (empty if the model didn't need the calendar).
class ReplyDraftResult {
  final String draftText;
  final List<String> calendarActionsTaken;

  const ReplyDraftResult({
    required this.draftText,
    required this.calendarActionsTaken,
  });

  @override
  String toString() =>
      'ReplyDraftResult(draftText: $draftText, '
      'calendarActionsTaken: $calendarActionsTaken)';
}

/// Agentic AI reply drafting.
///
/// Prompts the configured LLM to draft a reply to an email, exposing two
/// OpenAI-style tools backed by [CalendarService] so the model can check
/// availability or create an event when the reply is about scheduling.
/// Runs at most one round of tool calls (execute everything the model asked
/// for, feed the results back, take the model's next text response as the
/// final draft) which is enough for the "check/propose/confirm a meeting
/// time" shape of replies this app needs.
class ReplyAgent {
  final LiteLlmClient _liteLlmClient;
  final CalendarService _calendarService;
  final AppDatabase _db;

  /// [db] is needed to look up the account's default model via
  /// [ModelRegistryRepository]; it isn't part of the primary
  /// `LiteLlmClient` + `CalendarService` collaborator pair this class is
  /// built around, but both of those are still fully injectable and default
  /// to real implementations when omitted.
  ReplyAgent({
    LiteLlmClient? liteLlmClient,
    CalendarService? calendarService,
    AppDatabase? db,
  })  : _liteLlmClient = liteLlmClient ?? LiteLlmClient(),
        _calendarService = calendarService ?? CalendarService(),
        _db = db ?? AppDatabase();

  /// OpenAI-style tool schemas offered to the model on every draft call.
  static final List<Map<String, dynamic>> toolSchemas = [
    {
      'type': 'function',
      'function': {
        'name': _checkAvailabilityTool,
        'description':
            'Check what calendar events already exist in a given time '
            'range, so a scheduling-related reply can be availability-aware '
            '(e.g. confirm a proposed meeting time is actually free).',
        'parameters': {
          'type': 'object',
          'properties': {
            'startIso': {
              'type': 'string',
              'description': 'Start of the range to check, ISO8601.',
            },
            'endIso': {
              'type': 'string',
              'description': 'End of the range to check, ISO8601.',
            },
          },
          'required': ['startIso', 'endIso'],
        },
      },
    },
    {
      'type': 'function',
      'function': {
        'name': _createEventTool,
        'description':
            'Create a new calendar event, e.g. to confirm a meeting time '
            'being proposed or accepted in the reply.',
        'parameters': {
          'type': 'object',
          'properties': {
            'title': {
              'type': 'string',
              'description': 'Event title.',
            },
            'startIso': {
              'type': 'string',
              'description': 'Event start time, ISO8601.',
            },
            'endIso': {
              'type': 'string',
              'description': 'Event end time, ISO8601.',
            },
            'description': {
              'type': 'string',
              'description': 'Optional free-text event description.',
            },
          },
          'required': ['title', 'startIso', 'endIso'],
        },
      },
    },
  ];

  /// Drafts a reply to the email described by the `original*` fields.
  ///
  /// [userIntent] is optional free-text guidance from the user about what
  /// the reply should say (e.g. "accept, propose Tuesday afternoon
  /// instead"). If the model calls a calendar tool, the call is executed
  /// against [CalendarService] and the result is fed back to the model as a
  /// `role: "tool"` message before taking its final text as the draft.
  Future<ReplyDraftResult> draftReply({
    required String originalFromName,
    required String originalFromAddress,
    required String originalSubject,
    required String originalSnippet,
    String? userIntent,
  }) async {
    final modelRegistry = ModelRegistryRepository(_db);
    final defaultModel = await modelRegistry.getDefaultModel();
    if (defaultModel == null) {
      throw StateError('No default LLM model configured in LlmModels table');
    }

    final systemPrompt = _buildSystemPrompt(
      originalFromName: originalFromName,
      originalFromAddress: originalFromAddress,
      originalSubject: originalSubject,
      originalSnippet: originalSnippet,
      userIntent: userIntent,
    );

    final messages = <Map<String, dynamic>>[
      {'role': 'system', 'content': systemPrompt},
      {
        'role': 'user',
        'content': 'Draft the reply now. Use a calendar tool first if, and '
            'only if, the reply needs to check or book a meeting time.',
      },
    ];

    final firstResponse = await _liteLlmClient.chatCompletionRaw(
      model: defaultModel.modelId,
      messages: messages,
      tools: toolSchemas,
    );

    final firstMessage = _extractMessage(firstResponse);
    final toolCalls = firstMessage['tool_calls'] as List<dynamic>?;

    if (toolCalls == null || toolCalls.isEmpty) {
      return ReplyDraftResult(
        draftText: _textContent(firstMessage),
        calendarActionsTaken: const [],
      );
    }

    final calendarActionsTaken = <String>[];
    final hasPermissions = await _calendarService.hasPermissions();

    final toolResultMessages = <Map<String, dynamic>>[];
    for (final rawCall in toolCalls) {
      final call = rawCall as Map<String, dynamic>;
      final toolCallId = call['id'] as String?;
      final function = call['function'] as Map<String, dynamic>?;
      final name = function?['name'] as String?;
      final argsRaw = function?['arguments'] as String?;

      final resultContent = await _runToolCall(
        name: name,
        argsRaw: argsRaw,
        hasPermissions: hasPermissions,
        calendarActionsTaken: calendarActionsTaken,
      );

      toolResultMessages.add({
        'role': 'tool',
        'tool_call_id': toolCallId,
        'content': resultContent,
      });
    }

    // Append the assistant's tool-call message, then each tool result,
    // matching the OpenAI tool-calling conversation shape:
    // [..., {role: assistant, tool_calls: [...]}, {role: tool, tool_call_id, content}, ...]
    messages.add(firstMessage);
    messages.addAll(toolResultMessages);

    final finalResponse = await _liteLlmClient.chatCompletionRaw(
      model: defaultModel.modelId,
      messages: messages,
      tools: toolSchemas,
    );

    final finalMessage = _extractMessage(finalResponse);
    var draftText = _textContent(finalMessage);
    if (draftText.isEmpty) {
      draftText =
          'Unable to draft a reply automatically; please write one manually.';
    }

    return ReplyDraftResult(
      draftText: draftText,
      calendarActionsTaken: calendarActionsTaken,
    );
  }

  /// Executes a single tool call against [CalendarService], appending a
  /// human-readable entry to [calendarActionsTaken], and returns the string
  /// to send back to the model as that tool call's result content.
  Future<String> _runToolCall({
    required String? name,
    required String? argsRaw,
    required bool hasPermissions,
    required List<String> calendarActionsTaken,
  }) async {
    if (!hasPermissions) {
      calendarActionsTaken.add('Calendar access not granted');
      return 'Calendar access not granted; unable to execute this tool call.';
    }

    if (name == null) {
      return 'Unknown tool call (missing function name).';
    }

    Map<String, dynamic> args;
    try {
      args = argsRaw == null
          ? <String, dynamic>{}
          : jsonDecode(argsRaw) as Map<String, dynamic>;
    } catch (e) {
      return 'Could not parse tool call arguments: $argsRaw';
    }

    try {
      switch (name) {
        case _checkAvailabilityTool:
          return await _checkAvailability(args, calendarActionsTaken);
        case _createEventTool:
          return await _createEvent(args, calendarActionsTaken);
        default:
          return 'Unknown tool "$name"; no action taken.';
      }
    } on CalendarServiceException catch (e) {
      calendarActionsTaken.add('Calendar action "$name" failed: ${e.message}');
      return 'Calendar action failed: ${e.message}';
    } catch (e) {
      calendarActionsTaken.add('Calendar action "$name" failed: $e');
      return 'Calendar action failed: $e';
    }
  }

  Future<String> _checkAvailability(
    Map<String, dynamic> args,
    List<String> calendarActionsTaken,
  ) async {
    final startIso = args['startIso'] as String?;
    final endIso = args['endIso'] as String?;
    if (startIso == null || endIso == null) {
      return 'Missing startIso/endIso for $_checkAvailabilityTool.';
    }

    final start = DateTime.parse(startIso);
    final end = DateTime.parse(endIso);

    final calendarId = await _defaultCalendarId();
    if (calendarId == null) {
      calendarActionsTaken.add('No calendar available to check availability');
      return 'No calendar is available on this device.';
    }

    final events = await _calendarService.getEvents(
      calendarId: calendarId,
      start: start,
      end: end,
    );

    calendarActionsTaken.add(
      'Checked availability ${_formatRange(start, end)}',
    );

    if (events.isEmpty) {
      return 'No existing events between $startIso and $endIso; the slot is free.';
    }

    final titles = events.map((e) => e.title ?? '(untitled event)').join(', ');
    return 'Found ${events.length} existing event(s) between $startIso and '
        '$endIso: $titles.';
  }

  Future<String> _createEvent(
    Map<String, dynamic> args,
    List<String> calendarActionsTaken,
  ) async {
    final title = args['title'] as String?;
    final startIso = args['startIso'] as String?;
    final endIso = args['endIso'] as String?;
    final description = args['description'] as String?;
    if (title == null || startIso == null || endIso == null) {
      return 'Missing title/startIso/endIso for $_createEventTool.';
    }

    final start = DateTime.parse(startIso);
    final end = DateTime.parse(endIso);

    final calendarId = await _defaultCalendarId();
    if (calendarId == null) {
      calendarActionsTaken.add('No calendar available to create "$title"');
      return 'No calendar is available on this device; event not created.';
    }

    final eventId = await _calendarService.createEvent(
      calendarId: calendarId,
      title: title,
      start: start,
      end: end,
      description: description,
    );

    if (eventId == null) {
      calendarActionsTaken.add('Failed to create event "$title"');
      return 'Failed to create the calendar event "$title".';
    }

    calendarActionsTaken.add(
      'Created event "$title" on ${_formatDate(start)}',
    );
    return 'Created calendar event "$title" (id: $eventId) from $startIso to $endIso.';
  }

  /// Picks the account's default calendar: the first calendar reported by
  /// `listCalendars()` flagged `isDefault`, falling back to the first
  /// calendar overall, or `null` if the device has none.
  Future<String?> _defaultCalendarId() async {
    final calendars = await _calendarService.listCalendars();
    if (calendars.isEmpty) return null;
    for (final calendar in calendars) {
      if (calendar.isDefault == true && calendar.id != null) {
        return calendar.id;
      }
    }
    return calendars.first.id;
  }

  String _buildSystemPrompt({
    required String originalFromName,
    required String originalFromAddress,
    required String originalSubject,
    required String originalSnippet,
    String? userIntent,
  }) {
    final buffer = StringBuffer();
    buffer.writeln(
      'You are an assistant drafting a reply to an email on behalf of the '
      'user. Write only the reply body text (no subject line, no "Dear..." '
      'headers unless natural to the reply itself), in a tone appropriate '
      'to the original message.',
    );
    buffer.writeln();
    buffer.writeln('Original message you are replying to:');
    buffer.writeln('From: $originalFromName <$originalFromAddress>');
    buffer.writeln('Subject: $originalSubject');
    buffer.writeln('Snippet: $originalSnippet');

    if (userIntent != null && userIntent.trim().isNotEmpty) {
      buffer.writeln();
      buffer.writeln('Guidance from the user about what the reply should say:');
      buffer.writeln(userIntent.trim());
    }

    buffer.writeln();
    buffer.writeln(
      'You have calendar tools available ($_checkAvailabilityTool, '
      '$_createEventTool). Use them only if the reply involves scheduling '
      'or confirming a meeting - e.g. check availability before proposing '
      'a time, or create an event once a time is agreed. Do not use them '
      'for replies that have nothing to do with scheduling.',
    );

    return buffer.toString();
  }

  Map<String, dynamic> _extractMessage(Map<String, dynamic> response) {
    final choices = response['choices'] as List<dynamic>?;
    if (choices == null || choices.isEmpty) {
      throw LiteLlmException('LiteLLM response had no choices: $response');
    }
    final message = choices.first['message'] as Map<String, dynamic>?;
    if (message == null) {
      throw LiteLlmException('LiteLLM response had no message: $response');
    }
    return message;
  }

  String _textContent(Map<String, dynamic> message) {
    return (message['content'] as String?) ?? '';
  }

  String _formatRange(DateTime start, DateTime end) {
    return '${_formatDate(start)} ${_formatTime(start)}-${_formatTime(end)}';
  }

  String _formatDate(DateTime dt) {
    return '${_monthAbbrev[dt.month - 1]} ${dt.day} ${dt.year}';
  }

  String _formatTime(DateTime dt) {
    final hour24 = dt.hour;
    final minute = dt.minute.toString().padLeft(2, '0');
    final period = hour24 >= 12 ? 'pm' : 'am';
    var hour12 = hour24 % 12;
    if (hour12 == 0) hour12 = 12;
    return minute == '00' ? '$hour12$period' : '$hour12:$minute$period';
  }
}
