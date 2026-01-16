class User {
  final int id;
  final String name;
  final String email;
  final String? phone;
  final String? address;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.address,
  });

  factory User.fromJson(Map<String, dynamic> map) {
    return User(
      id: map['ID'],
      name: map['nama'],
      email: map['email'],
      phone: map['phone'] ?? "",
      address: map['address'] ?? "",
    );
  }
}
