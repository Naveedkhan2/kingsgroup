class UserModel {
  final int id;
  final String crmId;
  final String cnic;
  final String phoneNumber;
  final String fullName;
  final bool isVerified;
  final bool biometricEnabled;

  UserModel({
    required this.id,
    required this.crmId,
    required this.cnic,
    required this.phoneNumber,
    required this.fullName,
    required this.isVerified,
    required this.biometricEnabled,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? 0,
      crmId: json['crm_id'] ?? '',
      cnic: json['cnic'] ?? '',
      phoneNumber: json['phone_number'] ?? '',
      fullName: json['full_name'] ?? "King's Customer",
      isVerified: json['is_verified'] == 1 || json['is_verified'] == true,
      biometricEnabled: json['biometric_enabled'] == 1 || json['biometric_enabled'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'crm_id': crmId,
      'cnic': cnic,
      'phone_number': phoneNumber,
      'full_name': fullName,
      'is_verified': isVerified ? 1 : 0,
      'biometric_enabled': biometricEnabled ? 1 : 0,
    };
  }
}
