class Borrower {
  final String name;
  final String contact;
  final String email;
  final String phone;

  const Borrower({
    required this.name,
    this.contact = '',
    this.email = '',
    this.phone = '',
  });

  Borrower copyWith({String? name, String? contact, String? email, String? phone}) {
    return Borrower(
      name: name ?? this.name,
      contact: contact ?? this.contact,
      email: email ?? this.email,
      phone: phone ?? this.phone,
    );
  }
}
