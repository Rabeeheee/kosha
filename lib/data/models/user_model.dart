class UserModel {
  final int userId;
  final String username;
  final String email;
  final String firstName;
  final String lastName;
  final UserProfileModel userProfile;

  UserModel({
    required this.userId,
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.userProfile,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userId: json['user_id'],
      username: json['username'],
      email: json['email'],
      firstName: json['first_name'],
      lastName: json['last_name'],
      userProfile: UserProfileModel.fromJson(json['user_profile']),
    );
  }
}

class UserProfileModel {
  final String mobile;
  final String profileType;
  final String profileTypeName;
  final String entityName;
  final String? state;
  final String? city;
  final String address;
  final String? customerSegment;
  final String profilePicture;

  UserProfileModel({
    required this.mobile,
    required this.profileType,
    required this.profileTypeName,
    required this.entityName,
    this.state,
    this.city,
    required this.address,
    this.customerSegment,
    required this.profilePicture,
  });

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
      mobile: json['mobile'],
      profileType: json['profile_type'],
      profileTypeName: json['profile_type_name'],
      entityName: json['entity_name'],
      state: json['state'],
      city: json['city'],
      address: json['address'],
      customerSegment: json['customer_segment'],
      profilePicture: json['profile_picture'],
    );
  }
}