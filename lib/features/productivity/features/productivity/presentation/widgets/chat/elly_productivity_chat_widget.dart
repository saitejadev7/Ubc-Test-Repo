import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../data/models/chat_message.dart';
import '../../controllers/goals_controller.dart';
import '../../controllers/productivity_controller.dart';

const List<String> kChatStarters = [
  'Which day was I most productive this week?',
  'Why do I keep missing deadlines?',
  'Plan my day around my energy levels.',
  'What habit is quietly costing me time?',
];

class EllyProductivityChatWidget extends StatefulWidget {
  final ProductivityController controller;
  final GoalsController goalsController;

  const EllyProductivityChatWidget({
    super.key,
    required this.controller,
    required this.goalsController,
  });

  @override
  State<EllyProductivityChatWidget> createState() => _EllyProductivityChatWidgetState();
}

class _EllyProductivityChatWidgetState extends State<EllyProductivityChatWidget> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Listen to controller so responses automatically re-render the UI immediately
    widget.controller.addListener(_onControllerChange);
  }

  @override
  void didUpdateWidget(covariant EllyProductivityChatWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onControllerChange);
      widget.controller.addListener(_onControllerChange);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChange);
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onControllerChange() {
    if (mounted) {
      setState(() {});
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _handleSend(String message) {
    final text = message.trim();
    if (text.isEmpty || widget.controller.isChatSending) return;
    _inputController.clear();
    widget.controller.askElly(text, widget.goalsController);
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final messages = widget.controller.chatMessages;
    final isSending = widget.controller.isChatSending;

    return Container(
      color: AppColors.deepSurface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.border, width: 1.0)),
            ),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [Color(0xFF917FE6), Color(0xFFC7B8EA)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: const Center(
                    child: Icon(LucideIcons.sparkles, size: 14, color: Colors.white),
                  ),
                ),
                const SizedBox(width: 10),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ask Elly',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textWhite),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Productivity & well-being coach',
                      style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Body (Prompt Starter Cards or Messages) without scrollbar
          Expanded(
            child: ScrollConfiguration(
              behavior: const ScrollBehavior().copyWith(scrollbars: false),
              child: messages.isEmpty
                  ? SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 26),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Text(
                            'Ask about your work',
                            style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: AppColors.textWhite),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Elly reads your real task stats and work profile —\nnot generic advice.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 12, color: AppColors.textMuted, height: 1.45),
                          ),
                          const SizedBox(height: 22),

                          // 4 Suggestion Cards
                          ...kChatStarters.map((starter) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10.0),
                              child: InkWell(
                                onTap: isSending ? null : () => _handleSend(starter),
                                borderRadius: BorderRadius.circular(10),
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF2F2156),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: const Color(0xFF402E6E), width: 1.1),
                                  ),
                                  child: Text(
                                    starter,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textWhite,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    )
                  : ListView.builder(
                      controller: _scrollController,
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      itemCount: messages.length,
                      itemBuilder: (context, i) {
                        final msg = messages[i];
                        final isUser = msg.role == MessageRole.user;
                        final isLast = i == messages.length - 1;
                        final isLoadingThis = !isUser && isSending && isLast && msg.text.trim().isEmpty;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12.0),
                          child: Align(
                            alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                            child: Container(
                              constraints: BoxConstraints(
                                maxWidth: MediaQuery.of(context).size.width * 0.78,
                              ),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              decoration: BoxDecoration(
                                color: isUser ? AppColors.buttonBg : const Color(0xFF281C48),
                                borderRadius: BorderRadius.circular(11),
                                border: Border.all(
                                  color: isUser ? Colors.transparent : const Color(0xFF453570),
                                  width: 1.1,
                                ),
                              ),
                              child: isLoadingThis
                                  ? Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: const [
                                        SizedBox(
                                          width: 12,
                                          height: 12,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                        SizedBox(width: 8),
                                        Text(
                                          'Elly is thinking…',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textMuted,
                                            fontStyle: FontStyle.italic,
                                          ),
                                        ),
                                      ],
                                    )
                                  : Text(
                                      msg.text.trim().isEmpty
                                          ? 'Could not generate a response — please check backend connection.'
                                          : msg.text,
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: isUser ? AppColors.buttonText : AppColors.textWhite,
                                        height: 1.45,
                                      ),
                                    ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),

          // Bottom Input Field & Footer
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border, width: 1.0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF1D1338),
                          borderRadius: BorderRadius.circular(9),
                          border: Border.all(color: const Color(0xFF3B2A63), width: 1.1),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                        child: TextField(
                          controller: _inputController,
                          maxLines: 3,
                          minLines: 1,
                          style: const TextStyle(fontSize: 12.5, color: Colors.white),
                          onSubmitted: (val) => _handleSend(val),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            hintText: 'Ask about your productivity... (Enter to send)',
                            hintStyle: TextStyle(fontSize: 12, color: AppColors.textSubtle),
                            isDense: true,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: isSending ? null : () => _handleSend(_inputController.text),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: const Color(0xFF2F2156),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Center(
                          child: isSending
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                                )
                              : const Icon(LucideIcons.send, size: 14, color: AppColors.primary),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Shift+Enter for new line · Uses your task stats · Powered by Llama',
                  style: TextStyle(fontSize: 10, color: AppColors.textSubtle),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}