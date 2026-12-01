import 'dart:async';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../core/theme/app_colors.dart';
import '../widgets/primitives.dart';

class ChatMessage {
  final String id;
  final String role; // 'user' or 'assistant'
  final String text;

  const ChatMessage({
    required this.id,
    required this.role,
    required this.text,
  });
}

class ChatScreen extends StatefulWidget {
  final VoidCallback onOpenHub;
  final VoidCallback onOpenEcosystem;
  final bool isDark;

  const ChatScreen({
    super.key,
    required this.onOpenHub,
    required this.onOpenEcosystem,
    this.isDark = true,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> with TickerProviderStateMixin {
  final List<ChatMessage> _messages = [];
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isWebSearch = false;
  bool _isListening = false;
  bool _isBusy = false;

  late AnimationController _orbitController;

  @override
  void initState() {
    super.initState();
    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat();
  }

  @override
  void dispose() {
    _orbitController.dispose();
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _submit() {
    final text = _textController.text.trim();
    if (text.isEmpty || _isBusy) return;

    final userMsg = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      role: 'user',
      text: text,
    );

    setState(() {
      _messages.add(userMsg);
      _isBusy = true;
      _textController.clear();
    });
    _scrollToBottom();

    // Elly intelligent response generation based on the ElectraWireless workspace knowledge
    Timer(const Duration(milliseconds: 1100), () {
      if (!mounted) return;
      final reply = _generateEllyResponse(text);
      final botMsg = ChatMessage(
        id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
        role: 'assistant',
        text: reply,
      );

      setState(() {
        _messages.add(botMsg);
        _isBusy = false;
      });
      _scrollToBottom();
    });
  }

  String _generateEllyResponse(String input) {
    final lower = input.toLowerCase();
    if (lower.contains('health') || lower.contains('score')) {
      return "Your Business Health Score is 92/100 (Excellent, up 8 points vs last week). Operating cash flow and retention are strong, though expense growth warrants observation.";
    }
    if (lower.contains('revenue') || lower.contains('profit') || lower.contains('financial') || lower.contains('money')) {
      return "Revenue MTD is \$128,540 (+12.4%), with profit at \$32,760 (+8.7%). Cash flow is \$48,920 (+15.3%), and current runway stands healthy at 18 months.";
    }
    if (lower.contains('attention') || lower.contains('alert') || lower.contains('warning') || lower.contains('risk')) {
      return "Key items needing attention:\n• Revenue growth slowing vs last week\n• Expenses rose 18% vs last month\n• 'Website Redesign' deadline is in 5 days\n• Marketing ROI dipped slightly in the last campaign.";
    }
    if (lower.contains('project') || lower.contains('redesign') || lower.contains('website')) {
      return "Current projects progress:\n• Website Redesign: 75% complete (due in 5 days)\n• Mobile App Development: 60% on track\n• Marketing Campaign Q3: 40% complete.";
    }
    if (lower.contains('wireless') || lower.contains('power') || lower.contains('ecosystem') || lower.contains('device')) {
      return "ElectraWireless Wireless Power Ecosystem:\n• Phase 1 (Live): Kitchen Appliances and Utensils (Cooktop, Kettle, Blender, Smart Pan)\n• Coming soon: E-bike, Robotics, IoT Devices, and EV Charging.";
    }
    if (lower.contains('hello') || lower.contains('hi') || lower.contains('hey')) {
      return "Hello! I'm Elly, your ElectraWireless intelligent business assistant. How can I help you check your financials, projects, or wireless power devices today?";
    }
    return "I've checked your ElectraWireless workspace. Your business health score is currently 92/100 with \$128,540 MTD revenue. Let me know if you'd like a deep dive into finance, projects, or ecosystem management!";
  }

  @override
  Widget build(BuildContext context) {
    final empty = _messages.isEmpty;
    final colors = ThemeColors(widget.isDark);

    return Stack(
      children: [
        // Center top ambient glow (left-1/2 top-1/3)
        Positioned(
          left: 0,
          right: 0,
          top: 60,
          child: Center(
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.primary.withValues(alpha: widget.isDark ? 0.22 : 0.14),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ),
        Column(
          children: [
            // Header with Elly Logo (pt-12 pb-4)
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.only(top: 48.0, bottom: 16.0),
                child: Center(child: EllyLogo(fontSize: 24, isDark: widget.isDark)),
              ),
            ),

            // Main Chat Area
            Expanded(
              child: empty
                  ? _buildEmptyState()
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                      itemCount: _messages.length + (_isBusy ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == _messages.length && _isBusy) {
                          return _buildThinkingIndicator();
                        }
                        final msg = _messages[index];
                        final isUser = msg.role == 'user';
                        return _buildMessageBubble(msg.text, isUser);
                      },
                    ),
            ),

            // Bottom Input Bar
            SafeArea(
              top: false,
              child: _buildInputBar(colors),
            ),
          ],
        ),

        // Left drawer button for ELLY HUB (top-1/2 -translate-y-1/2 h-32 w-8)
        Positioned(
          left: 0,
          top: 0,
          bottom: 0,
          child: Center(
            child: GestureDetector(
              onTap: widget.onOpenHub,
              child: Container(
                height: 128,
                width: 32,
                decoration: BoxDecoration(
                  color: colors.card.withValues(alpha: 0.80),
                  borderRadius: const BorderRadius.horizontal(right: Radius.circular(16)),
                  border: Border(
                    top: BorderSide(color: colors.border),
                    right: BorderSide(color: colors.border),
                    bottom: BorderSide(color: colors.border),
                  ),
                ),
                child: Center(
                  child: Icon(LucideIcons.chevronLeft, color: colors.foreground, size: 16),
                ),
              ),
            ),
          ),
        ),

        // Right drawer button for Wireless Power Ecosystem
        Positioned(
          right: 0,
          top: 0,
          bottom: 0,
          child: Center(
            child: GestureDetector(
              onTap: widget.onOpenEcosystem,
              child: Container(
                height: 128,
                width: 32,
                decoration: BoxDecoration(
                  color: colors.card.withValues(alpha: 0.80),
                  borderRadius: const BorderRadius.horizontal(left: Radius.circular(16)),
                  border: Border(
                    top: BorderSide(color: colors.border),
                    left: BorderSide(color: colors.border),
                    bottom: BorderSide(color: colors.border),
                  ),
                ),
                child: Center(
                  child: Icon(LucideIcons.chevronRight, color: colors.foreground, size: 16),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      padding: const EdgeInsets.only(top: 16.0, left: 20.0, right: 20.0, bottom: 12.0),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Hello there',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'How can I help you today ?',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.primary.withValues(alpha: 0.8),
              ),
            ),
            const SizedBox(height: 56),

            // Central Orbit Ring with Radio Tower Orb (size-44 = 176px)
            SizedBox(
              width: 176,
              height: 176,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Outer ring 1 (inset-0)
                  Container(
                    width: 176,
                    height: 176,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.25),
                        width: 1,
                      ),
                    ),
                  ),
                  // Outer ring 2 (inset-4 = 176 - 32 = 144)
                  Container(
                    width: 144,
                    height: 144,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.30),
                        width: 1,
                      ),
                    ),
                  ),
                  // Pulsing orbit ring (inset-6 = 176 - 48 = 128)
                  AnimatedBuilder(
                    animation: _orbitController,
                    builder: (context, child) {
                      final scale = 0.85 + 0.5 * _orbitController.value;
                      final opacity = (0.7 * (1.0 - _orbitController.value)).clamp(0.0, 0.7);
                      return Transform.scale(
                        scale: scale,
                        child: Container(
                          width: 128,
                          height: 128,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.primary.withValues(alpha: opacity),
                              width: 1.5,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  // Center Tower Orb (size-26 = 104px, icon size-12 = 48px)
                  TowerOrb(size: 104, iconSize: 48, isDark: widget.isDark),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageBubble(String text, bool isUser) {
    final colors = ThemeColors(widget.isDark);
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          gradient: isUser ? AppColors.userBubbleGradient : null,
          color: isUser ? null : colors.card.withValues(alpha: 0.85),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isUser ? 18 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 18),
          ),
          border: isUser ? null : Border.all(color: colors.border, width: 1),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isUser ? Colors.white : colors.foreground,
            fontSize: 14,
            height: 1.45,
          ),
        ),
      ),
    );
  }

  Widget _buildThinkingIndicator() {
    final colors = ThemeColors(widget.isDark);
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: colors.card.withValues(alpha: 0.85),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(18),
            topRight: Radius.circular(18),
            bottomLeft: Radius.circular(4),
            bottomRight: Radius.circular(18),
          ),
          border: Border.all(color: colors.border, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary,
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildInputBar(ThemeColors colors) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: colors.card.withValues(alpha: 0.80),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: colors.border, width: 1),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 24,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          // Attachment Plus button
          GestureDetector(
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Attachments coming soon')),
              );
            },
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: colors.border, width: 1),
              ),
              child: Icon(LucideIcons.plus, color: colors.mutedForeground, size: 16),
            ),
          ),
          const SizedBox(width: 8),

          // Web Search toggle
          GestureDetector(
            onTap: () => setState(() => _isWebSearch = !_isWebSearch),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _isWebSearch ? AppColors.primary.withValues(alpha: 0.20) : Colors.transparent,
                border: Border.all(
                  color: _isWebSearch ? AppColors.primary : colors.border,
                  width: 1,
                ),
              ),
              child: Icon(
                LucideIcons.globe,
                color: _isWebSearch ? AppColors.primary : colors.mutedForeground,
                size: 16,
              ),
            ),
          ),
          const SizedBox(width: 8),

          // Text Field
          Expanded(
            child: TextField(
              controller: _textController,
              onSubmitted: (_) => _submit(),
              style: TextStyle(color: colors.foreground, fontSize: 14),
              decoration: InputDecoration(
                hintText: _isListening ? 'Listening...' : 'Ask Elly...',
                hintStyle: TextStyle(
                  color: colors.mutedForeground.withValues(alpha: 0.7),
                  fontSize: 14,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              ),
            ),
          ),
          const SizedBox(width: 8),

          // Voice toggle
          GestureDetector(
            onTap: () => setState(() => _isListening = !_isListening),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _isListening ? colors.danger.withValues(alpha: 0.2) : Colors.transparent,
                border: Border.all(
                  color: _isListening ? colors.danger : colors.border,
                  width: 1,
                ),
              ),
              child: Icon(
                LucideIcons.mic,
                color: _isListening ? colors.danger : colors.mutedForeground,
                size: 16,
              ),
            ),
          ),
          const SizedBox(width: 8),

          // Send button with RadioTower icon
          GestureDetector(
            onTap: _submit,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColors.primaryGradient,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.7),
                    blurRadius: 18,
                  ),
                ],
              ),
              child: const Center(
                child: Icon(LucideIcons.radioTower, color: Colors.white, size: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
