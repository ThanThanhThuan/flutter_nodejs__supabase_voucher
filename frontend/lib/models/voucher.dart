import 'contact.dart';

class VoucherDetail {
  final int id;
  final double creditToAdd;
  final Contact? contact; // Nullable if we just have ID, but usually populated

  VoucherDetail({required this.id, required this.creditToAdd, this.contact});

  factory VoucherDetail.fromJson(Map<String, dynamic> json) {
    return VoucherDetail(
      id: json['id'] ?? 0,
      creditToAdd: (json['credit_to_add'] ?? 0).toDouble(),
      contact: json['contact'] != null
          ? Contact.fromJson(json['contact'])
          : null,
    );
  }
}

class Voucher {
  final int id;
  final String voucherCode;
  final String description;
  final DateTime dateOfIssue;
  final List<VoucherDetail> details;

  Voucher({
    required this.id,
    required this.voucherCode,
    required this.description,
    required this.dateOfIssue,
    required this.details,
  });

  factory Voucher.fromJson(Map<String, dynamic> json) {
    var list = json['voucher_details'] as List? ?? [];
    List<VoucherDetail> detailsList = list
        .map((i) => VoucherDetail.fromJson(i))
        .toList();

    return Voucher(
      id: json['id'],
      voucherCode: json['voucher_code'],
      description: json['description'] ?? '',
      dateOfIssue: DateTime.parse(json['date_of_issue']),
      details: detailsList,
    );
  }
}
