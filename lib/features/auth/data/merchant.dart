/// The logged-in merchant account.
class Merchant {
  const Merchant({required this.name, required this.email});

  final String name;
  final String email;

  factory Merchant.fromJson(Map<String, dynamic> json) =>
      Merchant(name: json['name'] as String, email: json['email'] as String);
}
