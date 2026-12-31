/// Identifies who sent a message in the AI Companion conversation.
enum ChatSender { user, companion }

/// Represents a single message bubble in the AI Companion chat.
///
/// Mirrors the future Django REST `CompanionMessage` serializer.
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.sender,
    required this.text,
    required this.timestamp,
    this.showSafetyResources = false,
  });

  final String id;
  final ChatSender sender;
  final String text;
  final DateTime timestamp;
  final bool showSafetyResources;
}
