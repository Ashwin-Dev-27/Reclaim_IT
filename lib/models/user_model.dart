class UserModel {
  final String email;
  final String name;
  final String regNumber;
  final String batchYear;
  final String branch;
  final String phone;
  final String profilePictureUrl;
  final int karmaPoints;

  const UserModel({
    required this.email,
    required this.name,
    required this.regNumber,
    required this.batchYear,
    required this.branch,
    required this.phone,
    this.profilePictureUrl = '',
    this.karmaPoints = 0,
  });

  UserModel copyWith({
    String? email,
    String? name,
    String? regNumber,
    String? batchYear,
    String? branch,
    String? phone,
    String? profilePictureUrl,
    int? karmaPoints,
  }) {
    return UserModel(
      email: email ?? this.email,
      name: name ?? this.name,
      regNumber: regNumber ?? this.regNumber,
      batchYear: batchYear ?? this.batchYear,
      branch: branch ?? this.branch,
      phone: phone ?? this.phone,
      profilePictureUrl: profilePictureUrl ?? this.profilePictureUrl,
      karmaPoints: karmaPoints ?? this.karmaPoints,
    );
  }

  Map<String, dynamic> toJson() => {
        'email': email,
        'name': name,
        'reg_number': regNumber,
        'batch_year': batchYear,
        'branch': branch,
        'phone': phone,
        'profile_picture_url': profilePictureUrl,
        'karma_points': karmaPoints,
      };

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        email: json['email'] ?? '',
        name: json['name'] ?? '',
        regNumber: json['reg_number'] ?? '',
        batchYear: json['batch_year'] ?? '',
        branch: json['branch'] ?? '',
        phone: json['phone'] ?? '',
        profilePictureUrl: json['profile_picture_url'] ?? '',
        karmaPoints: json['karma_points'] as int? ?? 0,
      );

  /// Empty / guest user
  static const empty = UserModel(
    email: '',
    name: '',
    regNumber: '',
    batchYear: '',
    branch: '',
    phone: '',
    profilePictureUrl: '',
    karmaPoints: 0,
  );
}
