// ============================================================================
// USER DATA MODEL
// ============================================================================
class UserModel {
  String name;
  String mobileNumber;
  String email;
  String selectedRole;
  String preferredLanguage;
  String dob;
  String gender;
  String address;
  String jewelleryProvider;
  String panNumber;
  String aadharNumber;

  UserModel({
    required this.name,
    required this.mobileNumber,
    this.email = '',
    this.selectedRole = 'Customer',
    this.preferredLanguage = 'English',
    this.dob = '05 May 1995',
    this.gender = 'Male',
    this.address = '123 Gold Market Road,\nT Nagar, Chennai - 600017',
    this.jewelleryProvider = 'Gold Palace Jewellers',
    this.panNumber = '',
    this.aadharNumber = '',
  });

  String get initials {
    if (name.trim().isEmpty) return 'U';
    List<String> parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase();
  }

  String get firstName {
    if (name.trim().isEmpty) return 'User';
    return name.trim().split(' ')[0];
  }
}
