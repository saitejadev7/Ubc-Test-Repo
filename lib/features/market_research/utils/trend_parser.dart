import 'dart:convert';
import 'dart:math';
import '../models/chat.dart';

class JsonExtractResult {
  final String jsonStr;
  final int endIndex;

  JsonExtractResult({required this.jsonStr, required this.endIndex});
}

JsonExtractResult? extractFirstJsonObject(String str) {
  final startIndex = str.indexOf('{');
  if (startIndex == -1) return null;

  int braceCount = 0;
  bool inString = false;
  bool escape = false;

  for (int i = startIndex; i < str.length; i++) {
    final char = str[i];
    if (escape) {
      escape = false;
      continue;
    }
    if (char == r'\') {
      escape = true;
      continue;
    }
    if (char == '"') {
      inString = !inString;
      continue;
    }
    if (!inString) {
      if (char == '{') {
        braceCount++;
      } else if (char == '}') {
        braceCount--;
        if (braceCount == 0) {
          return JsonExtractResult(
            jsonStr: str.substring(startIndex, i + 1),
            endIndex: i + 1,
          );
        }
      }
    }
  }
  return null;
}

const List<String> monthNames = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String cleanDateLabel(dynamic raw) {
  if (raw == null) return '';
  final s = raw.toString().trim();

  final isoMatch = RegExp(r'^(\d{4})-(\d{1,2})').firstMatch(s);
  if (isoMatch != null) {
    final year = isoMatch.group(1)!;
    final yearShort = year.length >= 2 ? year.substring(year.length - 2) : year;
    final monthNum = int.tryParse(isoMatch.group(2)!) ?? 1;
    final monthIndex = (monthNum - 1).clamp(0, 11);
    final monthName = monthNames[monthIndex];
    return "$monthName '$yearShort";
  }

  for (final m in monthNames) {
    if (s.toLowerCase().contains(m.toLowerCase())) {
      final yearMatch = RegExp(r'\d{2,4}').firstMatch(s);
      String yr = '';
      if (yearMatch != null) {
        final matched = yearMatch.group(0)!;
        yr = "'${matched.length >= 2 ? matched.substring(matched.length - 2) : matched}";
      }
      return '$m $yr'.trim();
    }
  }

  return s.length > 7 ? s.substring(0, 7) : s;
}

String cleanMarkdown(String text) {
  if (text.isEmpty) return '';
  return text
      .replaceAll(RegExp(r'```(?:json|javascript|trend_data)?\s*\{[\s\S]*?\}\s*```', caseSensitive: false), '')
      .replaceAll(RegExp(r'```[a-zA-Z]*'), '')
      .replaceAll('```', '')
      .replaceAll(RegExp(r'^\s*\d{1,3}\s*[-+|].*$', multiLine: true), '')
      .replaceAll(RegExp(r'^\s*[-+_|]{3,}\s*$', multiLine: true), '')
      .trim();
}

class TableTrendResult {
  final String keyword;
  final List<double> values;
  final List<String> dates;
  final String beforeText;
  final String afterText;

  TableTrendResult({
    required this.keyword,
    required this.values,
    required this.dates,
    required this.beforeText,
    required this.afterText,
  });
}

TableTrendResult? extractTrendFromTable(String rawText) {
  final lines = rawText.split('\n');
  int tableHeaderIdx = -1;
  int tableEndIdx = -1;
  String keyword = '';
  final List<double> extractedValues = [];
  final List<String> extractedDates = [];

  for (int i = 0; i < lines.length; i++) {
    final line = lines[i].trim();

    if (line.startsWith('|') &&
        (line.toLowerCase().contains('charging') ||
            line.toLowerCase().contains('station') ||
            line.toLowerCase().contains('interest') ||
            line.toLowerCase().contains('trend') ||
            line.toLowerCase().contains('search') ||
            line.contains('"'))) {
      int k = i + 1;
      if (k < lines.length && RegExp(r'^\|[\s\-:|]+\|$').hasMatch(lines[k].trim())) {
        k++;
      }

      final List<double> tempVals = [];
      final List<String> tempDates = [];

      while (k < lines.length && lines[k].trim().startsWith('|')) {
        final row = lines[k].trim();
        final cells = row
            .split('|')
            .map((c) => c.trim())
            .where((c) => c.isNotEmpty)
            .toList();

        final dateCellIndex = cells.indexWhere((c) => RegExp(r'[A-Za-z]+\s*\d+|\d{4}-\d{2}').hasMatch(c));
        int numCellIndex = -1;
        if (dateCellIndex != -1) {
          // If date exists, pick the value cell (preferably after the date, or the last numeric cell)
          numCellIndex = cells.lastIndexWhere((c) => RegExp(r'^\d{1,3}$').hasMatch(c));
          if (numCellIndex == dateCellIndex) numCellIndex = -1;
        } else {
          numCellIndex = cells.indexWhere((c) => RegExp(r'^\d{1,3}$').hasMatch(c));
        }

        if (numCellIndex != -1) {
          final val = double.tryParse(cells[numCellIndex]) ?? 0;
          tempVals.add(val);
          tempDates.add(dateCellIndex != -1 ? cells[dateCellIndex] : '');
        } else {
          break;
        }
        k++;
      }

      if (tempVals.length >= 4) {
        tableHeaderIdx = i;
        tableEndIdx = k;

        final headerCells = line
            .split('|')
            .map((c) => c.trim().replaceAll(RegExp(r'^["\x27]|["\x27]$'), ''))
            .where((c) =>
                c.isNotEmpty &&
                !c.toLowerCase().contains('month') &&
                !c.toLowerCase().contains('date') &&
                !c.toLowerCase().contains('week') &&
                !c.toLowerCase().contains('index') &&
                c != '#')
            .toList();

        keyword = headerCells.isNotEmpty ? headerCells[0] : 'Search Interest';
        extractedValues.addAll(tempVals);
        extractedDates.addAll(tempDates);
        break;
      }
    }
  }

  if (extractedValues.length >= 4) {
    int cutStart = tableHeaderIdx;
    if (cutStart > 0 && lines[cutStart - 1].trim().isNotEmpty) {
      final prev = lines[cutStart - 1].trim().toLowerCase();
      if (prev.contains('google trends') ||
          prev.contains('historical trend') ||
          prev.contains('search interest')) {
        cutStart = cutStart - 1;
      }
    }

    final before = lines.sublist(0, cutStart).join('\n').trim();
    final after = lines.sublist(tableEndIdx).join('\n').trim();

    return TableTrendResult(
      keyword: keyword,
      values: extractedValues,
      dates: extractedDates,
      beforeText: before,
      afterText: after,
    );
  }

  return null;
}

ParsedTrendResult parseTrendData(String rawText) {
  if (rawText.isEmpty) {
    return ParsedTrendResult(beforeText: '', afterText: '', hasTrend: false);
  }

  // CASE 1: Structured TREND_DATA block
  if (rawText.contains('TREND_DATA:')) {
    try {
      final parts = rawText.split('TREND_DATA:');
      final beforeText = parts[0].trim();
      final chartSection = parts.sublist(1).join('TREND_DATA:').trim();

      final extracted = extractFirstJsonObject(chartSection);
      if (extracted != null) {
        final jsonStr = extracted.jsonStr;
        final endIndex = extracted.endIndex;
        final afterText = chartSection.substring(endIndex).trim();

        final parsedData = json.decode(jsonStr) as Map<String, dynamic>;
        final List<dynamic> rawDates = (parsedData['dates'] as List<dynamic>?) ?? [];
        final dates = rawDates.map((e) => e.toString()).toList();
        parsedData.remove('dates');

        final keys = parsedData.keys.toList();
        if (keys.isNotEmpty) {
          final firstKeyword = keys[0];
          final series = parsedData[firstKeyword] as Map<String, dynamic>?;
          final List<dynamic> rawValues = (series?['values'] as List<dynamic>?) ?? [];
          final totalPoints = rawValues.length;

          final step = max((totalPoints / 4).floor(), 1);
          final targetIndices = <int>{
            (step * 0.4).floor(),
            (step * 1.4).floor(),
            (step * 2.4).floor(),
            min((step * 3.4).floor(), max(totalPoints - 2, 0)),
          };

          final List<TrendDataPoint> chartData = [];
          for (int idx = 0; idx < rawValues.length; idx++) {
            final val = double.tryParse(rawValues[idx].toString()) ?? 0.0;
            final dateStr = idx < dates.length ? dates[idx] : '';
            chartData.add(TrendDataPoint(
              value: val,
              label: targetIndices.contains(idx) ? cleanDateLabel(dateStr) : '',
            ));
          }

          return ParsedTrendResult(
            beforeText: cleanMarkdown(beforeText),
            afterText: cleanMarkdown(afterText),
            hasTrend: chartData.isNotEmpty,
            keyword: firstKeyword,
            average: series?['average'],
            peak: series?['peak'],
            chartData: chartData,
          );
        }
      }
    } catch (err) {
      // Ignore and fallback
    }
  }

  // CASE 2: Fallback for Google Trends Tables
  final tableTrend = extractTrendFromTable(rawText);
  if (tableTrend != null) {
    final keyword = tableTrend.keyword;
    final values = tableTrend.values;
    final dates = tableTrend.dates;
    final totalPoints = values.length;

    final step = max((totalPoints / 4).floor(), 1);
    final targetIndices = <int>{
      (step * 0.4).floor(),
      (step * 1.4).floor(),
      (step * 2.4).floor(),
      min((step * 3.4).floor(), max(totalPoints - 2, 0)),
    };

    const fallbackMonths = ["Oct '25", "Jan '26", "Apr '26", "Jul '26"];
    int fallbackIdx = 0;

    final List<TrendDataPoint> chartData = [];
    for (int idx = 0; idx < values.length; idx++) {
      String label = '';
      if (targetIndices.contains(idx)) {
        if (idx < dates.length && dates[idx].isNotEmpty) {
          label = cleanDateLabel(dates[idx]);
        } else if (fallbackIdx < fallbackMonths.length) {
          label = fallbackMonths[fallbackIdx++];
        }
      }
      chartData.add(TrendDataPoint(
        value: values[idx],
        label: label,
      ));
    }

    final double avg = values.isNotEmpty
        ? (values.reduce((a, b) => a + b) / values.length).roundToDouble()
        : 0;
    final double peak = values.isNotEmpty
        ? values.reduce(max)
        : 0;

    return ParsedTrendResult(
      beforeText: cleanMarkdown(tableTrend.beforeText),
      afterText: cleanMarkdown(tableTrend.afterText),
      hasTrend: true,
      keyword: keyword.isNotEmpty ? keyword : 'EV Charging Station',
      average: avg.toInt(),
      peak: peak.toInt(),
      chartData: chartData,
    );
  }

  return ParsedTrendResult(
    beforeText: cleanMarkdown(rawText),
    afterText: '',
    hasTrend: false,
  );
}

String fixMarkdownTables(String text) {
  if (text.isEmpty) return '';

  final clean = text
      .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), ' ')
      .replaceAll(RegExp(r'&nbsp;', caseSensitive: false), ' ')
      .replaceAll('\r\n', '\n');

  final lines = clean.split('\n');
  final List<String> result = [];
  List<String> tableBuffer = [];

  void flushTable() {
    if (tableBuffer.isEmpty) return;

    final dataLines = tableBuffer.where((l) {
      final trimmed = l.trim();
      return trimmed.startsWith('|') &&
          !RegExp(r'^\|[\s\u2014\u2013\-_|:]+\|$').hasMatch(trimmed);
    }).toList();

    if (dataLines.isNotEmpty) {
      final header = dataLines[0].trim();
      final pipeMatches = RegExp(r'\|').allMatches(header).length;
      final colCount = max(pipeMatches - 1, 1);
      final separatorRow = '|${List.filled(colCount, ' --- |').join()}';

      result.add(header);
      result.add(separatorRow);

      for (int k = 1; k < dataLines.length; k++) {
        result.add(dataLines[k].trim());
      }
    } else {
      result.addAll(tableBuffer);
    }
    tableBuffer = [];
  }

  for (int i = 0; i < lines.length; i++) {
    final line = lines[i];
    final trimmed = line.trim();

    if (trimmed.startsWith('|')) {
      tableBuffer.add(trimmed);
    } else if (trimmed.isEmpty && tableBuffer.isNotEmpty) {
      bool hasMoreRows = false;
      for (int j = i + 1; j < lines.length; j++) {
        final nextTrim = lines[j].trim();
        if (nextTrim.isEmpty) continue;
        if (nextTrim.startsWith('|')) {
          hasMoreRows = true;
        }
        break;
      }

      if (hasMoreRows) {
        continue;
      } else {
        flushTable();
        result.add(line);
      }
    } else {
      flushTable();
      result.add(line);
    }
  }

  flushTable();
  return result.join('\n');
}
