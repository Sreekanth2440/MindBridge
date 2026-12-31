import 'package:mindbridge/features/mood/models/mood_entry.dart';

/// In-memory mock store for mood check-ins and journal reflections.
///
/// Seeds realistic student wellness entries with mock sentiment tags and will
/// later connect to Django REST + Python NLP (`GET/POST /api/moods/`).
class MockMoodService {
  MockMoodService._();

  static final MockMoodService instance = MockMoodService._();

  final Map<String, List<MoodEntry>> _entriesByUser = {};

  static const List<String> _riskKeywords = [
    'suicide',
    'kill myself',
    'hurt myself',
    'self harm',
    'self-harm',
    'hopeless',
    'want to die',
    'end it all',
  ];

  static const List<String> _stressKeywords = [
    'overwhelmed',
    'anxious',
    'stressed',
    'exhausted',
    'panic',
    'worried',
    'burned out',
    'burnout',
    'restless',
  ];

  static const List<String> _positiveKeywords = [
    'grateful',
    'calm',
    'serene',
    'hopeful',
    'happy',
    'peaceful',
    'recharged',
    'finished',
    'proud',
    'better',
    'relieved',
    'deeper',
  ];

  List<MoodEntry> _seedDemoEntries(String userId) {
    final DateTime now = DateTime.now();
    return [
      MoodEntry(
        id: 'mood-seed-1',
        userId: userId,
        moodLabel: 'Serene',
        intensity: 7,
        factors: const ['Morning walk', 'Quiet tea'],
        journalText:
            'Took twenty minutes outside before opening my laptop. Breathing felt noticeably deeper.',
        createdAt: now.subtract(const Duration(days: 1, hours: 3)),
        sentimentLabel: 'Positive Tone',
      ),
      MoodEntry(
        id: 'mood-seed-2',
        userId: userId,
        moodLabel: 'Restless',
        intensity: 6,
        factors: const ['Deep work'],
        journalText:
            'Felt overwhelmed before the afternoon review, but breathing helped.',
        createdAt: now.subtract(const Duration(days: 2, hours: 6)),
        sentimentLabel: 'Elevated Stress',
      ),
      MoodEntry(
        id: 'mood-seed-3',
        userId: userId,
        moodLabel: 'Hopeful',
        intensity: 8,
        factors: const ['Good sleep', 'Morning walk'],
        journalText: 'Caught up with friends after class and felt recharged.',
        createdAt: now.subtract(const Duration(days: 3, hours: 2)),
        sentimentLabel: 'Positive Tone',
      ),
    ];
  }

  /// Simulates `GET /api/moods/` ordered newest first.
  Future<List<MoodEntry>> getEntries(String userId) async {
    await Future<void>.delayed(const Duration(milliseconds: 220));
    if (!_entriesByUser.containsKey(userId)) {
      _entriesByUser[userId] =
          userId == 'demo-user-001' ? _seedDemoEntries(userId) : <MoodEntry>[];
    }
    return List<MoodEntry>.unmodifiable(_entriesByUser[userId]!);
  }

  /// Simulates `POST /api/moods/` with mock NLP sentiment & risk screening.
  Future<MoodEntry> addEntry({
    required String userId,
    required String moodLabel,
    required int intensity,
    required List<String> factors,
    String journalText = '',
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));

    final List<MoodEntry> current = _entriesByUser.putIfAbsent(
      userId,
      () =>
          userId == 'demo-user-001' ? _seedDemoEntries(userId) : <MoodEntry>[],
    );

    final String trimmedNote = journalText.trim();
    final _SentimentOutcome sentiment = _analyzeMockSentiment(
      moodLabel: moodLabel,
      note: trimmedNote,
    );

    final MoodEntry entry = MoodEntry(
      id: 'mood-${DateTime.now().microsecondsSinceEpoch}',
      userId: userId,
      moodLabel: moodLabel,
      intensity: intensity,
      factors: List<String>.unmodifiable(factors),
      journalText: trimmedNote,
      createdAt: DateTime.now(),
      sentimentLabel: sentiment.label,
      needsSupportGuidance: sentiment.needsSupportGuidance,
    );

    current.insert(0, entry);
    return entry;
  }

  _SentimentOutcome _analyzeMockSentiment({
    required String moodLabel,
    required String note,
  }) {
    if (note.isEmpty) {
      return const _SentimentOutcome(label: null, needsSupportGuidance: false);
    }

    final String lower = note.toLowerCase();
    if (_riskKeywords.any(lower.contains)) {
      return const _SentimentOutcome(
        label: 'High Support Needed',
        needsSupportGuidance: true,
      );
    }
    if (_stressKeywords.any(lower.contains) ||
        moodLabel == 'Restless' ||
        moodLabel == 'Heavy') {
      return const _SentimentOutcome(
        label: 'Elevated Stress',
        needsSupportGuidance: false,
      );
    }
    if (_positiveKeywords.any(lower.contains) ||
        moodLabel == 'Hopeful' ||
        moodLabel == 'Serene') {
      return const _SentimentOutcome(
        label: 'Positive Tone',
        needsSupportGuidance: false,
      );
    }

    return const _SentimentOutcome(
      label: 'Reflective',
      needsSupportGuidance: false,
    );
  }
}

class _SentimentOutcome {
  const _SentimentOutcome({
    required this.label,
    required this.needsSupportGuidance,
  });

  final String? label;
  final bool needsSupportGuidance;
}
