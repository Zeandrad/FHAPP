import '../../domain/entities/app_user.dart';

class AppUserModel extends AppUser {
  const AppUserModel({
    required super.uid,
    required super.email,
    required super.role,
  });

  factory AppUserModel.fromMap(String uid, Map<String, dynamic> map) {
    final roleValue = (map['role'] as String?) ?? 'student';
    return AppUserModel(
      uid: uid,
      email: (map['email'] as String?) ?? '',
      role: roleValue == 'personal' ? UserRole.personal : UserRole.student,
    );
  }
}
