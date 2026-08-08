// Mirrors GET /customer/branches's BranchResponseItem.
class BranchModel {
  final String id;
  final String name;
  final String address;
  final String phone;

  const BranchModel({
    required this.id,
    required this.name,
    required this.address,
    required this.phone,
  });

  factory BranchModel.fromJson(Map<String, dynamic> json) => BranchModel(
        id: (json['id'] ?? '') as String,
        name: (json['name'] ?? '') as String,
        address: (json['address'] ?? '') as String,
        phone: (json['phone'] ?? '') as String,
      );
}
