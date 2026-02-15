import 'package:equatable/equatable.dart';
import 'parent.dart';
import 'auth_token.dart';

/// App user session including parent profile and selected child
class AppUser extends Equatable {
  final Parent parent;
  final AuthToken token;
  final String? selectedChildId;

  const AppUser({
    required this.parent,
    required this.token,
    this.selectedChildId,
  });

  @override
  List<Object?> get props => [parent, token, selectedChildId];

  AppUser copyWith({
    Parent? parent,
    AuthToken? token,
    String? selectedChildId,
  }) {
    return AppUser(
      parent: parent ?? this.parent,
      token: token ?? this.token,
      selectedChildId: selectedChildId ?? this.selectedChildId,
    );
  }
}
