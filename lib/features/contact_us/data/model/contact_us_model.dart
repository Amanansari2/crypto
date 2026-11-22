
class ContactUsRequestModel {
  final String fullName;
  final String email;
  final String phoneNumber;
  final String subject;
  final String message;

  const ContactUsRequestModel({
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.subject,
    required this.message,
  });

  Map<String, dynamic> toJson() {
    return {
      'full_name': fullName.trim(),
      'email': email.trim(),
      'phone_number': phoneNumber.trim(),
      'subject': subject.trim(),
      'message': message.trim(),
    };
  }
}

class ContactUsResponseModel {
  final bool success;
  final String message;
  final int? id;
  final int? userId;

  const ContactUsResponseModel({
    required this.success,
    required this.message,
    this.id,
    this.userId,
  });

  factory ContactUsResponseModel.fromJson(
      Map<String, dynamic> json,
      ) {
    final data = json['data'] as Map<String, dynamic>?;

    return ContactUsResponseModel(
      success: json['success'] == true,
      message: json['message']?.toString() ?? '',
      id: data?['id'] is int
          ? data!['id'] as int
          : int.tryParse(data?['id']?.toString() ?? ''),
      userId: data?['user_id'] is int
          ? data!['user_id'] as int
          : int.tryParse(data?['user_id']?.toString() ?? ''),
    );
  }
}
