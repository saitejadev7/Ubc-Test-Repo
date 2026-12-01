import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants/colors.dart';
import '../models/chat.dart';
import '../services/market_api.dart';
import '../widgets/chat_header.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/chat_input_bar.dart';
import '../widgets/suggested_prompts.dart';

class MarketResearchScreen extends StatefulWidget {
  final VoidCallback? onGoBack;

  const MarketResearchScreen({super.key, this.onGoBack});

  @override
  State<MarketResearchScreen> createState() => _MarketResearchScreenState();
}

class _MarketResearchScreenState extends State<MarketResearchScreen> {
  final List<Message> _messages = [];
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _webSearch = false;
  bool _loading = false;

  @override
  void dispose() {
    _inputController.dispose();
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

  Future<void> _handleSend([String? presetText]) async {
    final text = (presetText ?? _inputController.text).trim();
    if (text.isEmpty || _loading) return;

    final userMessage = Message(role: 'user', content: text);
    setState(() {
      _messages.add(userMessage);
      _loading = true;
    });
    _inputController.clear();
    _scrollToBottom();

    try {
      final response = await MarketApiService.sendMarketResearchQuery(
        ResearchRequest(
          prompt: userMessage.content,
          chatHistory: List.from(_messages),
          webSearch: _webSearch,
        ),
      );

      if (mounted) {
        setState(() {
          _messages.add(
            Message(role: 'assistant', content: response.rawResponse),
          );
        });
      }
    } catch (err) {
      final String errorMsg = (err is TimeoutCustomException)
          ? '⚠️ Request timed out. The agent took too long to complete.'
          : '⚠️ Failed to connect to server. Check Wi-Fi isolation, IP address, or firewall.';

      if (mounted) {
        setState(() {
          _messages.add(
            Message(role: 'assistant', content: errorMsg),
          );
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
        _scrollToBottom();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.background,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: AppColors.background,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            children: [
              ChatHeader(
                webSearch: _webSearch,
                onToggleWebSearch: (val) {
                  setState(() {
                    _webSearch = val;
                  });
                },
                onGoBack: widget.onGoBack ?? () => Navigator.of(context).maybePop(),
              ),
              Expanded(
                child: _messages.isEmpty && !_loading
                    ? Center(
                        child: SuggestedPrompts(
                          onSelectPrompt: (prompt) => _handleSend(prompt),
                        ),
                      )
                    : ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.only(
                          left: 12,
                          right: 12,
                          bottom: 12,
                        ),
                        itemCount: _messages.length + (_loading ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index < _messages.length) {
                            return ChatBubble(message: _messages[index]);
                          }
                          // Loading indicator
                          return Container(
                            margin: const EdgeInsets.only(top: 8, left: 36),
                            child: const Row(
                              children: [
                                SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.0,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      AppColors.primary,
                                    ),
                                  ),
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Researching...',
                                  style: TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
              ChatInputBar(
                controller: _inputController,
                loading: _loading,
                onSend: () => _handleSend(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
