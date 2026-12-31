import 'package:material_ui/material_ui.dart';
import 'package:mindbridge/core/theme/app_colors.dart';
import 'package:mindbridge/features/companion/models/chat_message.dart';
import 'package:mindbridge/features/companion/services/mock_companion_service.dart';
import 'package:mindbridge/features/companion/widgets/chat_bubble.dart';
import 'package:mindbridge/features/companion/widgets/typing_indicator_bubble.dart';
import 'package:mindbridge/features/profile/models/user_profile.dart';

/// Conversational AI Emotional Support Companion screen.
class AiCompanionScreen extends StatefulWidget {
  const AiCompanionScreen({
    super.key,
    required this.profile,
    this.currentMood,
  });

  final UserProfile profile;
  final String? currentMood;

  @override
  State<AiCompanionScreen> createState() => _AiCompanionScreenState();
}

class _AiCompanionScreenState extends State<AiCompanionScreen> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _isTyping = false;

  @override
  void initState() {
    super.initState();
    _resetConversation();
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _resetConversation() {
    setState(() {
      _isTyping = false;
      _messages
        ..clear()
        ..add(
          MockCompanionService.instance.createWelcomeMessage(
            profile: widget.profile,
            currentMood: widget.currentMood,
          ),
        );
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _sendMessage([String? presetText]) async {
    final String text = (presetText ?? _inputController.text).trim();
    if (text.isEmpty || _isTyping) return;

    if (presetText == null) {
      _inputController.clear();
    }

    final ChatMessage userMessage = ChatMessage(
      id: 'user-${DateTime.now().microsecondsSinceEpoch}',
      sender: ChatSender.user,
      text: text,
      timestamp: DateTime.now(),
    );

    setState(() {
      _messages.add(userMessage);
      _isTyping = true;
    });
    _scrollToBottom();

    final ChatMessage reply =
        await MockCompanionService.instance.generateReply(
      userMessage: text,
      profile: widget.profile,
    );

    if (!mounted) return;
    setState(() {
      _isTyping = false;
      _messages.add(reply);
    });
    _scrollToBottom();
  }

  void _showCompanionSafetyInfo() {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text(
            'About AI Companion',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.deepNavy,
            ),
          ),
          content: const Text(
            'MindBridge Companion provides supportive, reflective prompts '
            'for everyday stress and emotional check-ins. It is an AI tool, '
            'not a therapist or emergency service.\n\n'
            'If you are in crisis, please contact Tele-MANAS (14416) or your '
            'local emergency services (112 / 988).',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool showStarters = _messages.length <= 1 && !_isTyping;

    return Container(
      color: const Color(0xFFF3FAF9),
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _CompanionHeader(
                  supportStyle: widget.profile.supportStyle,
                  onResetTap: _resetConversation,
                  onInfoTap: _showCompanionSafetyInfo,
                ),
                Expanded(
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
                    itemCount: _messages.length + (_isTyping ? 1 : 0),
                    itemBuilder: (BuildContext context, int index) {
                      if (index == _messages.length) {
                        return const TypingIndicatorBubble();
                      }
                      return ChatBubble(message: _messages[index]);
                    },
                  ),
                ),
                if (showStarters)
                  _SuggestedStartersStrip(
                    onSelectStarter: (String starter) => _sendMessage(starter),
                  ),
                _MessageComposer(
                  controller: _inputController,
                  isSending: _isTyping,
                  onChanged: () => setState(() {}),
                  onSend: () => _sendMessage(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CompanionHeader extends StatelessWidget {
  const _CompanionHeader({
    required this.supportStyle,
    required this.onResetTap,
    required this.onInfoTap,
  });

  final String supportStyle;
  final VoidCallback onResetTap;
  final VoidCallback onInfoTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 12, 10, 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: const Border(
          bottom: BorderSide(color: AppColors.borderSoft, width: 0.7),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepNavy.withValues(alpha: 0.045),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.teal, AppColors.softPurple],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.teal.withValues(alpha: 0.25),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              size: 20,
              color: AppColors.white,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'MindBridge Companion',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.deepNavy,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.tealSoft,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '$supportStyle • Supportive AI',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.teal,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Safety info',
            onPressed: onInfoTap,
            icon: const Icon(
              Icons.shield_outlined,
              size: 20,
              color: AppColors.textSecondary,
            ),
          ),
          IconButton(
            tooltip: 'New chat',
            onPressed: onResetTap,
            icon: const Icon(
              Icons.refresh_rounded,
              size: 20,
              color: AppColors.deepNavy,
            ),
          ),
        ],
      ),
    );
  }
}

class _SuggestedStartersStrip extends StatelessWidget {
  const _SuggestedStartersStrip({required this.onSelectStarter});

  final ValueChanged<String> onSelectStarter;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 4, 18, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'SUGGESTED STARTERS',
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textMuted,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: MockCompanionService.starterPrompts.map((String text) {
              return ActionChip(
                label: Text(text),
                onPressed: () => onSelectStarter(text),
                backgroundColor: AppColors.white,
                side: const BorderSide(color: AppColors.borderSoft),
                labelStyle: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: AppColors.deepNavy,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _MessageComposer extends StatelessWidget {
  const _MessageComposer({
    required this.controller,
    required this.isSending,
    required this.onChanged,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool isSending;
  final VoidCallback onChanged;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final bool canSend = controller.text.trim().isNotEmpty && !isSending;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: const Border(
          top: BorderSide(color: AppColors.borderSoft, width: 0.7),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepNavy.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFF3FAF9),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: AppColors.tealSoft.withValues(alpha: 0.35),
                ),
              ),
              child: TextField(
                controller: controller,
                minLines: 1,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.send,
                onChanged: (_) => onChanged(),
                onSubmitted: (_) {
                  if (canSend) onSend();
                },
                style: const TextStyle(
                  fontSize: 14.5,
                  color: AppColors.deepNavy,
                ),
                decoration: const InputDecoration(
                  hintText: 'Share what’s on your mind...',
                  hintStyle: TextStyle(
                    fontSize: 14,
                    color: AppColors.textMuted,
                  ),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(vertical: 10),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: canSend
                  ? const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.teal, AppColors.softPurple],
                    )
                  : null,
              color: canSend ? null : AppColors.borderSoft,
              boxShadow: canSend
                  ? [
                      BoxShadow(
                        color: AppColors.teal.withValues(alpha: 0.28),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : [],
            ),
            child: Material(
              color: Colors.transparent,
              shape: const CircleBorder(),
              child: InkWell(
                onTap: canSend ? onSend : null,
                customBorder: const CircleBorder(),
                child: Icon(
                  Icons.arrow_upward_rounded,
                  size: 20,
                  color: canSend ? AppColors.white : AppColors.textMuted,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
