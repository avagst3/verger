import 'package:json_annotation/json_annotation.dart';

part 'user.g.dart';

@JsonSerializable()
class User {
  final String id;
  final String email;
  final String password;
  final String? token;

  @JsonKey(name: 'display_name')
  final String login;

  User({
    required this.id,
    required this.email,
    required this.password,
    required this.login,
    this.token,
  });

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);

  Map<String, dynamic> toJson() => _$UserToJson(this);
}
