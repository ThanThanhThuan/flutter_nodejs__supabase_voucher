class Contact {
  final int id;
  final String name;
  final String phone;
  final String? imageUrl;
  final DateTime? dateOfBirth;
  final double credit;

  Contact({
    required this.id,
    required this.name,
    required this.phone,
    this.imageUrl,
    this.dateOfBirth,
    required this.credit,
  });

  factory Contact.fromJson(Map<String, dynamic> json) {
    return Contact(
      id: json['id'],
      name: json['name'],
      phone: json['phone'] ?? '',
      imageUrl: json['image_url'],
      // Parse Date string (YYYY-MM-DD)
      dateOfBirth: json['date_of_birth'] != null
          ? DateTime.parse(json['date_of_birth'])
          : null,
      // Handle numeric conversion safely
      credit: (json['credit'] ?? 0).toDouble(),
    );
  }
}
