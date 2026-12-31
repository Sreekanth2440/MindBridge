import 'package:mindbridge/features/companion/models/chat_message.dart';
import 'package:mindbridge/features/profile/models/user_profile.dart';

/// Mock conversational service for the AI Emotional Support Companion.
///
/// Generates empathetic, student-oriented replies tailored to the user's
/// preferred support style and screens messages for crisis keywords to
/// surface supportive helpline guidance. Will later connect to Django + NLP.
class MockCompanionService {
  MockCompanionService._();

  static final MockCompanionService instance = MockCompanionService._();

  static const List<String> starterPrompts = [
    'I’m feeling overwhelmed with exams & deadlines',
    'Help me calm down right now',
    'I had trouble sleeping last night',
    'I just want to talk through my day',
  ];

  static final List<String> _crisisKeywords = [
    'suicide',
    'kill myself',
    'end my life',
    'self harm',
    'self-harm',
    'hurt myself',
    'want to die',
    'hopeless',
  ];

  /// Creates an initial warm greeting tailored to the user's profile and mood.
  ChatMessage createWelcomeMessage({
    required UserProfile profile,
    String? currentMood,
  }) {
    final String firstName = profile.fullName.trim().split(' ').first;
    final String moodNote = currentMood != null
        ? ' I noticed you checked in feeling $currentMood today.'
        : '';

    return ChatMessage(
      id: 'ai-welcome-${DateTime.now().microsecondsSinceEpoch}',
      sender: ChatSender.companion,
      text:
          'Hi $firstName, I’m glad you’re here.$moodNote This is a quiet, '
          'judgment-free space whenever you want to talk things through.',
      timestamp: DateTime.now(),
    );
  }

  /// Simulates generating an AI reply via `POST /api/companion/chat/`.
  Future<ChatMessage> generateReply({
    required String userMessage,
    required UserProfile profile,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 850));

    final String lower = userMessage.toLowerCase();

    if (_containsCrisisSignal(lower)) {
      return ChatMessage(
        id: 'ai-${DateTime.now().microsecondsSinceEpoch}',
        sender: ChatSender.companion,
        text:
            'I’m really sorry you’re carrying something this heavy right now. '
            'You don’t have to go through it alone. While MindBridge can offer '
            'everyday emotional support, please consider reaching out to a '
            'trusted person, counselor, or a trained crisis helpline right now.',
        timestamp: DateTime.now(),
        showSafetyResources: true,
      );
    }

    final String replyText = _buildSupportiveReply(
      lower: lower,
      supportStyle: profile.supportStyle,
    );

    return ChatMessage(
      id: 'ai-${DateTime.now().microsecondsSinceEpoch}',
      sender: ChatSender.companion,
      text: replyText,
      timestamp: DateTime.now(),
    );
  }

  bool _containsCrisisSignal(String lowerText) {
    return _crisisKeywords.any((String keyword) => lowerText.contains(keyword));
  }

  String _buildSupportiveReply({
    required String lower,
    required String supportStyle,
  }) {
    if (lower.contains('exam') ||
        lower.contains('deadline') ||
        lower.contains('overwhelm') ||
        lower.contains('project') ||
        lower.contains('stress')) {
      return _styleReply(
        supportStyle: supportStyle,
        gentle:
            'Academic pressure can feel exhausting, especially when everything piles up at once. You’re doing your best—even small steady steps count.',
        practical:
            'Let’s lighten the load: pick just one 15-minute task to tackle first, set everything else aside temporarily, and take a 2-minute stretch after.',
        reflective:
            'When deadlines build up, what feels like the heaviest piece right now—getting started, or worrying about how much is left?',
      );
    }

    if (lower.contains('calm') ||
        lower.contains('anxious') ||
        lower.contains('anxiety') ||
        lower.contains('panic')) {
      return _styleReply(
        supportStyle: supportStyle,
        gentle:
            'Take one slow breath with me—in for 4 seconds, out for 6. Nothing has to be solved in this exact minute; you are safe to slow down.',
        practical:
            'Try the 5-4-3-2-1 grounding check: notice 5 things you can see around you, 4 you can touch, and 3 you can hear right now.',
        reflective:
            'Where in your body are you noticing that tension most right now, and what usually helps it soften even a little?',
      );
    }

    if (lower.contains('sleep') || lower.contains('tired')) {
      return _styleReply(
        supportStyle: supportStyle,
        gentle:
            'Running on poor sleep makes everything feel harder emotionally. Be extra gentle with yourself today and keep expectations light.',
        practical:
            'Tonight, try writing down tomorrow’s to-dos an hour before bed so your mind doesn’t have to hold onto them overnight.',
        reflective:
            'What tends to keep your thoughts active when you’re trying to wind down at night?',
      );
    }

    return _styleReply(
      supportStyle: supportStyle,
      gentle:
          'Thank you for sharing that with me. Whatever today brought, it’s completely okay to feel how you feel—I’m here to listen.',
      practical:
          'If it helps, we can break what’s on your mind into one thing within your control today and one thing you can let rest for now.',
      reflective:
          'As you look back on today, what moment stood out the most—either good or draining?',
    );
  }

  String _styleReply({
    required String supportStyle,
    required String gentle,
    required String practical,
    required String reflective,
  }) {
    switch (supportStyle) {
      case 'Practical Tips':
        return practical;
      case 'Reflective Questions':
        return reflective;
      default:
        return gentle;
    }
  }
}
