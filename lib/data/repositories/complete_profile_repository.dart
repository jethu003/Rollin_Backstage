import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rollin_backstage/data/models/complete_profile_model.dart';
import 'package:rollin_backstage/domain/entities/complete_profile.dart';
import 'package:rollin_backstage/domain/repositories/complete_profile_repository.dart';

class UserProfileRepositoryImpl implements UserProfileRepository {
  final FirebaseFirestore firestore;

  UserProfileRepositoryImpl(this.firestore);

  // Cloudinary details
  final String cloudName = "drrb3q6nl"; // your cloud name
  final String uploadPreset = "rollin_theatre"; // your preset

  Future<String?> _uploadToCloudinary(File file, String adminId, int index) async {
    final url = Uri.parse("https://api.cloudinary.com/v1_1/$cloudName/image/upload");

    final request = http.MultipartRequest("POST", url)
      ..fields['upload_preset'] = uploadPreset
      ..fields['folder'] = "theatres/$adminId"
      ..files.add(await http.MultipartFile.fromPath("file", file.path));

    final response = await request.send();
    if (response.statusCode == 200) {
      final respStr = await response.stream.bytesToString();
      final jsonResp = json.decode(respStr);
      return jsonResp['secure_url']; // ✅ Cloudinary hosted URL
    } else {
      print("❌ Cloudinary upload failed: ${response.statusCode}");
      return null;
    }
  }

  @override
  Future<void> submitProfile(UserProfileEntity profile) async {
    // Upload images to Cloudinary
    List<String> cloudinaryUrls = [];
    for (int i = 0; i < profile.images.length; i++) {
      final file = File(profile.images[i]);
      final url = await _uploadToCloudinary(file, profile.id, i);
      if (url != null) cloudinaryUrls.add(url);
    }

    // Create model with Cloudinary URLs
    final model = UserProfileModel(
      id: profile.id,
      name: profile.name,
      email: profile.email,
      location: profile.location,
      street: profile.street,
      landmark: profile.landmark,
      city: profile.city,
      state: profile.state,
      pincode: profile.pincode,
      images: cloudinaryUrls,
      lat: profile.lat,
      lng: profile.lng,
      status: profile.status,
    );

    // Save in Firestore (only URLs, not raw files)
    await firestore.collection('userprofile').doc(profile.id).set(model.toJson());
  }
}
