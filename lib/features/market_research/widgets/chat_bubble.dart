import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:markdown/markdown.dart' as md;
import '../constants/colors.dart';
import '../models/chat.dart';
import '../utils/trend_parser.dart';
import 'trend_chart.dart';

class MarkdownChunk {
  final bool isTable;
  final String content;

  MarkdownChunk({required this.isTable, required this.content});
}

List<MarkdownChunk> splitMarkdownByTables(String raw) {
  final lines = raw.split('\n');
  final List<MarkdownChunk> chunks = [];
  List<String> currentLines = [];
  bool inTable = false;

  for (final line in lines) {
    final trimmed = line.trim();
    final isTableLine = trimmed.startsWith('|');

    if (isTableLine != inTable) {
      if (currentLines.isNotEmpty) {
        chunks.add(MarkdownChunk(
          isTable: inTable,
          content: currentLines.join('\n'),
        ));
        currentLines = [];
      }
      inTable = isTableLine;
    }
    currentLines.add(line);
  }

  if (currentLines.isNotEmpty) {
    chunks.add(MarkdownChunk(
      isTable: inTable,
      content: currentLines.join('\n'),
    ));
  }

  return chunks;
}

class ChatBubble extends StatelessWidget {
  final Message message;

  const ChatBubble({
    super.key,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == 'user';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar
          Container(
            width: 28,
            height: 28,
            margin: const EdgeInsets.only(right: 8, top: 2),
            decoration: BoxDecoration(
              color: isUser ? AppColors.cardFillHover : AppColors.primaryVariant,
              shape: BoxShape.circle,
              border: Border.all(
                color: isUser ? AppColors.borderSubtle : AppColors.primary,
                width: 1,
              ),
            ),
            child: Center(
              child: isUser
                  ? const Icon(
                      Icons.person_outline,
                      size: 16,
                      color: AppColors.textWhite,
                    )
                  : const Icon(
                      Icons.auto_awesome,
                      size: 15,
                      color: AppColors.buttonText,
                    ),
            ),
          ),

          // Bubble Container
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
              decoration: BoxDecoration(
                color: isUser ? AppColors.primary : AppColors.cardFill,
                borderRadius: BorderRadius.circular(8),
                border: isUser
                    ? null
                    : Border.all(
                        color: AppColors.border,
                        width: 1,
                      ),
              ),
              child: _buildContent(context, isUser),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, bool isUser) {
    if (isUser) {
      return Text(
        message.content,
        style: const TextStyle(
          color: AppColors.buttonText,
          fontSize: 13,
          fontWeight: FontWeight.w500,
          height: 1.4,
        ),
      );
    }

    // 1. Process full message to repair tables
    final cleanContent = fixMarkdownTables(message.content);

    // 2. Parse TREND_DATA tag or table if present
    final parsed = parseTrendData(cleanContent);

    if (!parsed.hasTrend) {
      return _buildFormattedMarkdown(cleanContent);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (parsed.beforeText.isNotEmpty)
          _buildFormattedMarkdown(fixMarkdownTables(parsed.beforeText)),
        if (parsed.chartData != null && parsed.keyword != null)
          TrendChart(
            keyword: parsed.keyword!,
            average: parsed.average,
            peak: parsed.peak,
            data: parsed.chartData!,
          ),
        if (parsed.afterText.isNotEmpty)
          _buildFormattedMarkdown(fixMarkdownTables(parsed.afterText)),
      ],
    );
  }

  Widget _buildFormattedMarkdown(String text) {
    final chunks = splitMarkdownByTables(text);
    if (chunks.length == 1 && !chunks[0].isTable) {
      return _buildMarkdownBody(chunks[0].content);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: chunks.map((chunk) {
        if (chunk.isTable) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: _buildMarkdownBody(fixMarkdownTables(chunk.content)),
                ),
                const Padding(
                  padding: EdgeInsets.only(top: 3, right: 2),
                  child: Text(
                    'swipe table horizontally →',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: 9.5,
                      color: AppColors.textSubtle,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ],
            ),
          );
        }
        return _buildMarkdownBody(chunk.content);
      }).toList(),
    );
  }

  Widget _buildMarkdownBody(String data) {
    return MarkdownBody(
      data: data,
      selectable: true,
      extensionSet: md.ExtensionSet.gitHubFlavored,
      styleSheet: MarkdownStyleSheet(
        p: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 12.5,
          height: 1.4,
        ),
        h1: const TextStyle(
          color: AppColors.textWhite,
          fontSize: 15,
          fontWeight: FontWeight.w700,
          height: 1.3,
        ),
        h2: const TextStyle(
          color: AppColors.textWhite,
          fontSize: 14,
          fontWeight: FontWeight.w700,
          height: 1.3,
        ),
        h3: const TextStyle(
          color: AppColors.textWhite,
          fontSize: 13,
          fontWeight: FontWeight.w600,
          height: 1.3,
        ),
        code: const TextStyle(
          color: AppColors.primary,
          backgroundColor: AppColors.cardFillHover,
          fontFamily: 'monospace',
          fontSize: 11,
        ),
        codeblockDecoration: BoxDecoration(
          color: AppColors.cardFillHover,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: AppColors.border,
            width: 1,
          ),
        ),
        codeblockPadding: const EdgeInsets.all(8),
        blockquote: const TextStyle(
          color: AppColors.textMuted,
          fontStyle: FontStyle.italic,
          fontSize: 12,
        ),
        blockquoteDecoration: const BoxDecoration(
          border: Border(
            left: BorderSide(
              color: AppColors.borderSubtle,
              width: 3,
            ),
          ),
        ),
        blockquotePadding: const EdgeInsets.only(left: 8, top: 2, bottom: 2),
        horizontalRuleDecoration: const BoxDecoration(
          border: Border(
            top: BorderSide(
              color: AppColors.border,
              width: 1,
            ),
          ),
        ),
        tableHead: const TextStyle(
          color: AppColors.textWhite,
          fontWeight: FontWeight.w700,
          fontSize: 11,
        ),
        tableBody: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 11,
          height: 1.3,
        ),
        tableBorder: TableBorder.all(
          color: AppColors.border,
          width: 1,
          borderRadius: BorderRadius.circular(6),
        ),
        tableHeadAlign: TextAlign.left,
        tableCellsPadding: const EdgeInsets.symmetric(vertical: 5, horizontal: 8),
        tableColumnWidth: const IntrinsicColumnWidth(),
        listBullet: const TextStyle(
          color: AppColors.primary,
          fontSize: 12.5,
        ),
      ),
    );
  }
}
