import 'package:nusuf/data/beneficiaries/beneficiary.dart';

class BeneficiaryResponse {
  final String message;
  final int statusCode;
  final PageInfo page;
  final List<Beneficiary> beneficiaries;

  BeneficiaryResponse({
    required this.message,
    required this.statusCode,
    required this.page,
    required this.beneficiaries,
  });

  factory BeneficiaryResponse.fromJson(Map<String, dynamic> json) {
    final entity = json['entity'] ?? {};
    final pageJson = entity['page'] ?? {};
    final contentList = entity['content'] as List? ?? [];

    return BeneficiaryResponse(
      message: json['message'] ?? '',
      statusCode: json['statusCode'] ?? 0,
      page: PageInfo.fromJson(pageJson),
      beneficiaries: contentList
          .map((e) => Beneficiary.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class PageInfo {
  final int number;
  final int size;
  final int totalPages;
  final int totalElements;
  final bool first;
  final bool last;
  final bool hasNext;
  final bool hasPrevious;
  final int numberOfElements;

  PageInfo({
    required this.number,
    required this.size,
    required this.totalPages,
    required this.totalElements,
    required this.first,
    required this.last,
    required this.hasNext,
    required this.hasPrevious,
    required this.numberOfElements,
  });

  factory PageInfo.fromJson(Map<String, dynamic> json) {
    return PageInfo(
      number: json['number'] ?? 0,
      size: json['size'] ?? 0,
      totalPages: json['totalPages'] ?? 0,
      totalElements: json['totalElements'] ?? 0,
      first: json['first'] ?? false,
      last: json['last'] ?? false,
      hasNext: json['hasNext'] ?? false,
      hasPrevious: json['hasPrevious'] ?? false,
      numberOfElements: json['numberOfElements'] ?? 0,
    );
  }
}
