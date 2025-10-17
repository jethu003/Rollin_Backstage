class UserProfileEntity {
  final String id;
  final String name;
  final String email;
  final String location;
  final String street;
  final String landmark;
  final String city;
  final String state;
  final String pincode;
  final List<String> images;
  final double lat;
  final double lng;
  final String status; 

  UserProfileEntity({
    required this.id,
    required this.name,
    required this.email,
    required this.location,
    required this.street,
    required this.landmark,
    required this.city,
    required this.state,
    required this.pincode,
    required this.images,
    required this.lat,
    required this.lng,
    required this.status,
  });
}
