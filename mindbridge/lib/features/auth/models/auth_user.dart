/// Represents an authenticated MindBridge user.
///
/// Uses mock data now and maps cleanly to the future Django REST Framework
/// user serializer response.
class AuthUser {
  const AuthUser({
    required this.id,
    required this.fullName,
    required this.email,
  });

  final String id;
  final String fullName;
  final String email;
}
