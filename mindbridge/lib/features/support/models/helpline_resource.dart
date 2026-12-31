/// Represents a verified crisis helpline or emotional support resource.
class HelplineResource {
  const HelplineResource({
    required this.name,
    required this.number,
    required this.availability,
    required this.description,
    required this.regionTag,
  });

  final String name;
  final String number;
  final String availability;
  final String description;
  final String regionTag;

  static const List<HelplineResource> defaults = [
    HelplineResource(
      name: 'Tele-MANAS Mental Health Helpline',
      number: '14416',
      availability: '24/7 • Toll-Free',
      description:
          'Government of India 24/7 mental health support connecting callers '
          'with trained counselors (alternate: 1-800-891-4416).',
      regionTag: 'India',
    ),
    HelplineResource(
      name: 'Kiran Mental Health Helpline',
      number: '1800-599-0019',
      availability: '24/7 • Toll-Free',
      description:
          'National helpline offering early screening, first-aid counseling, '
          'and crisis emotional support.',
      regionTag: 'India',
    ),
    HelplineResource(
      name: 'Emergency Services',
      number: '112',
      availability: '24/7 • Immediate Response',
      description:
          'Call local emergency services immediately if you or someone near '
          'you is in physical danger.',
      regionTag: 'India / Global',
    ),
    HelplineResource(
      name: '988 Suicide & Crisis Lifeline',
      number: '988',
      availability: '24/7 • Call or Text',
      description:
          'Free, confidential crisis support for anyone experiencing severe '
          'emotional distress in the US or Canada.',
      regionTag: 'US / Canada',
    ),
  ];
}
