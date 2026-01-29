import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:rollin_backstage/presentation/resourses/app_colours.dart';
import 'package:rollin_backstage/presentation/screens/authentication/theatre_login.dart';
import 'package:rollin_backstage/presentation/widgets/custom_appbar.dart';
import 'package:rollin_backstage/presentation/widgets/custom_button.dart';
import 'package:rollin_backstage/presentation/widgets/flushbar.dart';
import 'package:rollin_backstage/presentation/widgets/custom_shimmer.dart';

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  final user = FirebaseAuth.instance.currentUser!;
  bool _isLoggingOut = false;

  Future<Map<String, dynamic>?> _fetchUserProfile() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('userprofile')
          .doc(user.uid)
          .get();

      return doc.exists ? doc.data() : null;
    } catch (e) {
      showFlushBar(
        context,
        "Error fetching profile",
        backgroundColor: Colors.white,
      );
      return null;
    }
  }

 
  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        title: const Text(
          'Logout',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Are you sure you want to logout?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColours.primaryColor,
              foregroundColor: AppColours.shineBlack,
            ),
            onPressed: () {
              Navigator.pop(context);
              _logout();
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  Future<void> _logout() async {
    setState(() => _isLoggingOut = true);

    await Future.delayed(const Duration(seconds: 2));
    await FirebaseAuth.instance.signOut();

    if (!mounted) return;

    showFlushBar(
      context,
      "Logged out successfully",
      backgroundColor: Colors.white,
    );

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) =>  TheatreLoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final padding = size.width * 0.05;

    return Scaffold(
      backgroundColor: AppColours.shineBlack,
      appBar: const CustomAppBar(),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: _fetchUserProfile(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CustomShimmer(
                duration: Duration(seconds: 3),
                child: CircleAvatar(radius: 50),
              ),
            );
          }

          if (!snapshot.hasData || snapshot.data == null) {
            return const Center(
              child: Text(
                "No Profile Found",
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          final userData = snapshot.data!;
          final imageUrl =
              (userData['images'] is List && userData['images'].isNotEmpty)
                  ? userData['images'][0]
                  : null;

          return SingleChildScrollView(
            padding: EdgeInsets.all(padding),
            child: Column(
              children: [
              
                CircleAvatar(
                  radius: size.width * 0.18,
                  backgroundColor: AppColours.primaryColor,
                  backgroundImage:
                      imageUrl != null ? NetworkImage(imageUrl) : null,
                  child: imageUrl == null
                      ? const Icon(Icons.person,
                          size: 60, color: AppColours.shineBlack)
                      : null,
                ),

                SizedBox(height: size.height * 0.03),

                
                _profileCard(userData),

                SizedBox(height: size.height * 0.05),

                
                _isLoggingOut
                    ?  CustomShimmer(
                        duration: Duration(seconds: 2),
                        child: CustomButton(
                          buttonText: 'LOGGING OUT...',
                          onPressed: (){},
                          buttonColor: AppColours.primaryColor,
                          textColor: AppColours.shineBlack,
                          padding: EdgeInsets.zero,
                        ),
                      )
                    : CustomButton(
                        buttonText: 'LOGOUT',
                        onPressed: _showLogoutDialog,
                        buttonColor: AppColours.primaryColor,
                        textColor: AppColours.shineBlack,
                        padding: EdgeInsets.zero,
                      ),
              ],
            ),
          );
        },
      ),
    );
  }

 
  Widget _profileCard(Map<String, dynamic> data) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColours.shineBlack.withOpacity(0.6),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColours.insideGrey),
      ),
      child: Column(
        children: [
          _buildProfileItem("Theatre Name", data['name']),
          _buildProfileItem("Email", data['email']),
          _buildProfileItem("City", data['city']),
          _buildProfileItem("State", data['state']),
          _buildProfileItem("Landmark", data['landmark']),
          _buildProfileItem("Pincode", data['pincode']),
          _buildProfileItem("Location", data['location']),
        ],
      ),
    );
  }

  Widget _buildProfileItem(String title, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              title,
              style: const TextStyle(
                color: AppColours.shineWhite,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value?.toString() ?? 'N/A',
              style: const TextStyle(color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }
}
