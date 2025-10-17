

import 'package:rollin_backstage/domain/entities/complete_profile.dart';

class UserProfileModel extends UserProfileEntity {
  UserProfileModel({
    required super.id,
    required super.name,
    required super.email,
    required super.location,
    required super.street,
    required super.landmark,
    required super.city,
    required super.state,
    required super.pincode,
    required super.images,
    required super.lat,
    required super.lng,
    required super.status,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'location': location,
      'street': street,
      'landmark': landmark,
      'city': city,
      'state': state,
      'pincode': pincode,
      'images': images,
      'lat': lat,
      'lng': lng,
      'status': status,
    };
  }

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      location: json['location'],
      street: json['street'],
      landmark: json['landmark'],
      city: json['city'],
      state: json['state'],
      pincode: json['pincode'],
      images: List<String>.from(json['images'] ?? []),
      lat: (json['lat'] ?? 0.0).toDouble(),
      lng: (json['lng'] ?? 0.0).toDouble(),
      status: json['status'] ?? 'pending',
    );
  }
}
