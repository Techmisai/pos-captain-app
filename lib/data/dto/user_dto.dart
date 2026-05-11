class UserDTO {
  final String id;
  final String name;
  final String role;

  UserDTO({
    required this.id,
    required this.name,
    required this.role,
  });

  factory UserDTO.fromJson(Map<String, dynamic> json) {
    return UserDTO(
      id: json['id'],
      name: json['name'],
      role: json['role'],
    );
  }
}