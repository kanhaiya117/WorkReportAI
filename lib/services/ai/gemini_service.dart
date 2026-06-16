import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/errors/exceptions.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/helpers.dart';
import 'ai_service.dart';

class GeminiService implements AiService {
  GeminiService({
    http.Client? client,
    String? apiKey,
    String? proxyUrl,
    String? model,
  }) : _client = client ?? http.Client(),
       _apiKey = apiKey ?? const String.fromEnvironment('GEMINI_API_KEY'),
       _proxyUrl = proxyUrl ?? const String.fromEnvironment('GEMINI_PROXY_URL'),
       _model =
           model ??
           const String.fromEnvironment(
             'GEMINI_MODEL',
             defaultValue: 'gemini-flash-latest',
           );

  final http.Client _client;
  final String _apiKey;
  final String _proxyUrl;
  final String _model;

  bool get _hasRemoteConfig => _proxyUrl.isNotEmpty || _apiKey.isNotEmpty;

  @override
  Future<AiReportResult> generateDailyReport({
    required String rawInput,
    required String employeeName,
    String? language,
    DateTime? date,
  }) async {
    final options = await generateDailyReportOptions(
      rawInput: rawInput,
      employeeName: employeeName,
      language: language,
      date: date,
    );
    return options.first;
  }

  @override
  Future<List<AiReportResult>> generateDailyReportOptions({
    required String rawInput,
    required String employeeName,
    String? language,
    DateTime? date,
  }) async {
    final detectedLang = language ?? detectLanguage(rawInput);
    if (!_hasRemoteConfig) {
      return _localFallbackOptions(rawInput, employeeName, detectedLang, date);
    }

    final prompt =
        '''
You are a professional work report generator for Indian field staff.
Parse casual Hindi, Gujarati, English, or mixed Hinglish/Gujlish input.

Important extraction rules:
- completed/done/complete/ho gaye/poora means completedTasks.
- pending/baaki/baki means pendingTasks.
- If input says "2 client ke kaam complete ho gaye aur 4 pending hai", then completedTasks=2, pendingTasks=4, clientVisits=6.
- If input says "18 tak document submit karenge", set pendingFollowUp accordingly and nextFollowUpDate to the 18th of the current/next month.
- Do not return zero counts when the user gave counts.
- Always return exactly 2 report options so the employee can choose.

Return JSON only:
{
  "options": [
    {
      "clientVisits": 0,
      "ordersReceived": 0,
      "totalSales": 0,
      "totalExpenses": 0,
      "completedTasks": 0,
      "pendingTasks": 0,
      "nextFollowUpDate": "YYYY-MM-DD or empty string",
      "workSummary": "brief professional summary",
      "pendingFollowUp": "specific pending work and date",
      "professionalReport": "full formatted report",
      "expenseItems": [{"description": "", "amount": 0}],
      "visitDetails": [{"clientName": "", "location": "", "outcome": ""}]
    },
    {
      "clientVisits": 0,
      "ordersReceived": 0,
      "totalSales": 0,
      "totalExpenses": 0,
      "completedTasks": 0,
      "pendingTasks": 0,
      "nextFollowUpDate": "YYYY-MM-DD or empty string",
      "workSummary": "alternate brief summary",
      "pendingFollowUp": "alternate pending wording",
      "professionalReport": "alternate formatted report",
      "expenseItems": [{"description": "", "amount": 0}],
      "visitDetails": [{"clientName": "", "location": "", "outcome": ""}]
    }
  ]
}

Employee: $employeeName
Date: ${AppDateUtils.formatDate(date ?? DateTime.now())}
Input: $rawInput
Language detected: $detectedLang
''';

    try {
      final content = await _generateText(prompt, jsonOnly: true);
      final parsed = jsonDecode(_cleanJson(content)) as Map<String, dynamic>;
      final rawOptions = parsed['options'] as List<dynamic>? ?? [parsed];
      final options = rawOptions
          .take(2)
          .map(
            (item) => _resultFromParsed(
              Map<String, dynamic>.from(item as Map),
              detectedLang,
            ),
          )
          .toList();
      if (options.length == 2) return options;
      return [
        ...options,
        ..._localFallbackOptions(rawInput, employeeName, detectedLang, date),
      ].take(2).toList();
    } catch (_) {
      return _localFallbackOptions(rawInput, employeeName, detectedLang, date);
    }
  }

  AiReportResult _resultFromParsed(Map<String, dynamic> parsed, String lang) {
    return AiReportResult(
      clientVisits: (parsed['clientVisits'] as num?)?.toInt() ?? 0,
      ordersReceived: (parsed['ordersReceived'] as num?)?.toInt() ?? 0,
      totalSales: (parsed['totalSales'] as num?)?.toDouble() ?? 0,
      totalExpenses: (parsed['totalExpenses'] as num?)?.toDouble() ?? 0,
      completedTasks: (parsed['completedTasks'] as num?)?.toInt() ?? 0,
      pendingTasks: (parsed['pendingTasks'] as num?)?.toInt() ?? 0,
      nextFollowUpDate: _parseAiDate(parsed['nextFollowUpDate']),
      workSummary: parsed['workSummary'] as String? ?? '',
      pendingFollowUp: parsed['pendingFollowUp'] as String? ?? '',
      professionalReport: parsed['professionalReport'] as String? ?? '',
      detectedLanguage: lang,
      expenseItems:
          (parsed['expenseItems'] as List<dynamic>?)
              ?.map((e) => Map<String, dynamic>.from(e as Map))
              .toList() ??
          [],
      visitDetails:
          (parsed['visitDetails'] as List<dynamic>?)
              ?.map((e) => Map<String, dynamic>.from(e as Map))
              .toList() ??
          [],
    );
  }

  @override
  Future<String> generateWeeklySummary({
    required List<Map<String, dynamic>> reports,
    required String companyName,
  }) async {
    if (!_hasRemoteConfig) {
      return _localSummary('Weekly', reports, companyName);
    }
    return _generateText(
      'Generate a professional weekly summary for $companyName based on: ${jsonEncode(reports)}',
    );
  }

  @override
  Future<String> generateMonthlyAnalysis({
    required List<Map<String, dynamic>> reports,
    required String companyName,
  }) async {
    if (!_hasRemoteConfig) {
      return _localSummary('Monthly', reports, companyName);
    }
    return _generateText(
      'Generate a professional monthly analysis for $companyName based on: ${jsonEncode(reports)}',
    );
  }

  Future<String> _generateText(String prompt, {bool jsonOnly = false}) async {
    final uri = _proxyUrl.isNotEmpty
        ? Uri.parse(_proxyUrl)
        : Uri.parse(
            'https://generativelanguage.googleapis.com/v1beta/models/$_model:generateContent',
          );

    final headers = <String, String>{'Content-Type': 'application/json'};
    if (_proxyUrl.isEmpty) {
      headers['X-goog-api-key'] = _apiKey;
    }

    final body = _proxyUrl.isNotEmpty
        ? {'prompt': prompt, 'jsonOnly': jsonOnly, 'model': _model}
        : {
            'contents': [
              {
                'parts': [
                  {'text': prompt},
                ],
              },
            ],
            if (jsonOnly)
              'generationConfig': {'responseMimeType': 'application/json'},
          };

    final response = await _client.post(
      uri,
      headers: headers,
      body: jsonEncode(body),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AiException('Gemini API error: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (_proxyUrl.isNotEmpty && data['text'] is String) {
      return data['text'] as String;
    }

    final candidates = data['candidates'] as List<dynamic>?;
    final content = candidates?.firstOrNull as Map<String, dynamic>?;
    final parts =
        (content?['content'] as Map<String, dynamic>?)?['parts']
            as List<dynamic>?;
    final firstPart = parts?.firstOrNull as Map<String, dynamic>?;
    return firstPart?['text'] as String? ?? '';
  }

  String _cleanJson(String content) {
    var value = content.trim();
    if (value.startsWith('```')) {
      value = value.replaceFirst(RegExp(r'^```(?:json)?\s*'), '');
      value = value.replaceFirst(RegExp(r'\s*```$'), '');
    }
    return value.trim();
  }

  String _localSummary(
    String type,
    List<Map<String, dynamic>> reports,
    String companyName,
  ) {
    final totalSales = reports.fold<double>(
      0,
      (sum, report) => sum + ((report['totalSales'] as num?)?.toDouble() ?? 0),
    );
    return '$type Summary for $companyName: ${reports.length} reports submitted. Total sales: ${AppDateUtils.formatCurrency(totalSales)}.';
  }

  List<AiReportResult> _localFallbackOptions(
    String input,
    String employeeName,
    String lang,
    DateTime? date,
  ) {
    final first = _localFallback(input, employeeName, lang, date);
    final second = AiReportResult(
      clientVisits: first.clientVisits,
      ordersReceived: first.ordersReceived,
      totalSales: first.totalSales,
      totalExpenses: first.totalExpenses,
      completedTasks: first.completedTasks,
      pendingTasks: first.pendingTasks,
      nextFollowUpDate: first.nextFollowUpDate,
      workSummary:
          'Status update: ${first.completedTasks} completed, ${first.pendingTasks} pending.',
      pendingFollowUp: first.pendingFollowUp,
      professionalReport: first.professionalReport.replaceFirst(
        'DAILY WORK REPORT',
        'DAILY FIELD STATUS REPORT',
      ),
      detectedLanguage: lang,
      expenseItems: first.expenseItems,
      visitDetails: first.visitDetails,
    );
    return [first, second];
  }

  AiReportResult _localFallback(
    String input,
    String employeeName,
    String lang,
    DateTime? date,
  ) {
    final lower = input.toLowerCase();
    final completed = _extractInt(lower, [
      RegExp(
        r'(\d+)\s*(?:client\s*)?(?:ke\s*)?(?:kaam\s*)?(?:complete|completed|done|finish|finished)',
      ),
      RegExp(r'(\d+).*(?:complete|completed|done|ho gaye|ho gaya)'),
      RegExp(r'(\d+).*(?:पूरा|कम्प्लीट|हो गये|हो गए)'),
      RegExp(r'(\d+).*(?:પૂર્ણ|કમ્પ્લીટ)'),
    ]);
    final pending = _extractInt(lower, [
      RegExp(
        r'(\d+)\s*(?:client\s*)?(?:ke\s*)?(?:kaam\s*)?(?:pending|baaki|baki)',
      ),
      RegExp(r'(\d+).*(?:pending|baaki|baki)'),
      RegExp(r'(\d+).*(?:पेंडिंग|बाकी)'),
      RegExp(r'(\d+).*(?:પેન્ડિંગ|બાકી)'),
    ]);
    final visits = _extractInt(lower, [
      RegExp(r'(\d+)\s*client'),
      RegExp(r'(\d+)\s*visit'),
      RegExp(r'(\d+)\s*ग्राहक'),
      RegExp(r'(\d+)\s*મુલાકાત'),
    ], fallback: completed + pending);
    final orders = _extractInt(lower, [
      RegExp(r'(\d+)\s*order'),
      RegExp(r'(\d+)\s*ऑर्डर'),
      RegExp(r'(\d+)\s*ઓર્ડર'),
    ]);
    final sales = _extractAmount(lower, [
      RegExp(r'sales?\s*(\d+)'),
      RegExp(r'(\d+)\s*rupaye'),
      RegExp(r'(\d+)\s*rupee'),
      RegExp(r'(\d+)\s*rs'),
      RegExp(r'बिक्री\s*(\d+)'),
      RegExp(r'વેચાણ\s*(\d+)'),
    ]);
    final expenses = _extractAmount(lower, [
      RegExp(r'expense\s*(\d+)'),
      RegExp(r'(\d+)\s*petrol'),
      RegExp(r'(\d+)\s*खर्च'),
      RegExp(r'(\d+)\s*ખર્ચ'),
    ]);
    final followUpDate = _extractFollowUpDate(lower, date ?? DateTime.now());
    final reportDate = AppDateUtils.formatDate(date ?? DateTime.now());
    final followUpText = followUpDate == null
        ? 'Not specified'
        : AppDateUtils.formatDate(followUpDate);
    final professional =
        '''
DAILY WORK REPORT
=================
Date: $reportDate
Employee: $employeeName

SUMMARY
-------
Client Visits: $visits
Orders Received: $orders
Completed Tasks: $completed
Pending Tasks: $pending
Total Sales: ${AppDateUtils.formatCurrency(sales)}
Total Expenses: ${AppDateUtils.formatCurrency(expenses)}
Next Follow-up: $followUpText

WORK DETAILS
------------
$input

Generated by WorkReport AI
''';

    return AiReportResult(
      clientVisits: visits,
      ordersReceived: orders,
      totalSales: sales,
      totalExpenses: expenses,
      completedTasks: completed,
      pendingTasks: pending,
      nextFollowUpDate: followUpDate,
      workSummary: completed > 0 || pending > 0
          ? '$completed client tasks completed and $pending client tasks pending.'
          : 'Completed $visits client visits, received $orders orders with total sales of ${AppDateUtils.formatCurrency(sales)}.',
      pendingFollowUp: pending > 0
          ? '$pending pending client tasks. ${followUpDate == null ? 'Follow up for document submission.' : 'Expected document submission by ${AppDateUtils.formatDate(followUpDate)}.'}'
          : 'No major pending follow-up captured.',
      professionalReport: professional,
      detectedLanguage: lang,
      expenseItems: expenses > 0
          ? [
              {'description': 'Field expense', 'amount': expenses},
            ]
          : [],
    );
  }

  DateTime? _parseAiDate(dynamic value) {
    if (value is! String || value.trim().isEmpty) return null;
    return DateTime.tryParse(value.trim());
  }

  int _extractInt(String text, List<RegExp> patterns, {int fallback = 0}) {
    for (final pattern in patterns) {
      final match = pattern.firstMatch(text);
      if (match != null) return int.tryParse(match.group(1)!) ?? fallback;
    }
    return fallback;
  }

  double _extractAmount(String text, List<RegExp> patterns) {
    for (final pattern in patterns) {
      final match = pattern.firstMatch(text);
      if (match != null) return double.tryParse(match.group(1)!) ?? 0;
    }
    return 0;
  }

  DateTime? _extractFollowUpDate(String text, DateTime baseDate) {
    final match =
        RegExp(r'(?:by|tak|तक|સુધી)\s*(\d{1,2})').firstMatch(text) ??
        RegExp(r'(\d{1,2})\s*(?:tak|तक|સુધી)').firstMatch(text);
    if (match == null) return null;
    final day = int.tryParse(match.group(1)!);
    if (day == null || day < 1 || day > 31) return null;
    var month = baseDate.month;
    var year = baseDate.year;
    if (day < baseDate.day) {
      month += 1;
      if (month > 12) {
        month = 1;
        year += 1;
      }
    }
    return DateTime(year, month, day);
  }
}
