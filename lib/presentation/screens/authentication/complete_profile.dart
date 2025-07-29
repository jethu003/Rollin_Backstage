import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:rollin_backstage/presentation/resourses/app_colours.dart';
import 'package:rollin_backstage/presentation/screens/authentication/auth_widgets/custom_dialogue.dart';
import 'package:rollin_backstage/presentation/widgets/custom_button.dart';
import 'package:rollin_backstage/presentation/widgets/textform_field.dart';

class CompleteProfile extends StatefulWidget {
  const CompleteProfile({
    super.key,
    required this.id,
    required this.name,
    required this.email,
  });

  final String id;
  final String name;
  final String email;

  @override
  State<CompleteProfile> createState() => _CompleteProfileState();
}

class _CompleteProfileState extends State<CompleteProfile> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController locationController = TextEditingController();
  final TextEditingController streetController = TextEditingController();
  final TextEditingController landmarkController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController stateController = TextEditingController();
  final TextEditingController pincodeController = TextEditingController();

  final ValueNotifier<Map<String, double>> latLngNotifier = ValueNotifier({});
  final List<File> selectedImages = [];

  final ImagePicker picker = ImagePicker();

  Future<void> pickImage() async {
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null && selectedImages.length < 3) {
      setState(() {
        selectedImages.add(File(image.path));
      });
    }
  }

  @override
  void initState() {
    super.initState();
    nameController.text = widget.name;
    emailController.text = widget.email;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SingleChildScrollView(
            child: Column(
              children: [
                const Text(
                  'COMPLETE YOUR PROFILE',
                  style: TextStyle(
                    color: AppColours.primaryColor,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 15),
                CommonTextField(
                  controller: nameController,
                  hintText: 'Name',
                  onTextChanged: (_) {},
                  icon: const Icon(Icons.person),
                  isPasswordField: false,
                ),
                const SizedBox(height: 15),
                CommonTextField(
                  controller: emailController,
                  hintText: 'Email',
                  onTextChanged: (_) {},
                  icon: const Icon(Icons.email),
                  isPasswordField: false,
                ),
                const SizedBox(height: 15),
                CommonTextField(
                  controller: locationController,
                  hintText: 'Location',
                  onTextChanged: (_) {},
                  icon: const Icon(Icons.location_on),
                  isPasswordField: false,
                ),
                const SizedBox(height: 15),
                CustomButton(
                  buttonText: 'CHOOSE LOCATION',
                  onPressed: () async {
                    final result = await showDialog<Map<String, dynamic>>(
                      context: context,
                      builder: (_) => const LocationPickerDialog(),
                    );
                    if (result != null) {
                      locationController.text = result['location'] ?? '';
                      streetController.text = result['street'] ?? '';
                      landmarkController.text = result['landmark'] ?? '';
                      cityController.text = result['city'] ?? '';
                      stateController.text = result['state'] ?? '';
                      pincodeController.text = result['pin']?.toString() ?? '';
                      latLngNotifier.value = {
                        'lat': (result['latlng']?['lat'] ?? 0.0).toDouble(),
                        'lng': (result['latlng']?['lng'] ?? 0.0).toDouble(),
                      };
                    }
                  },
                  buttonColor: AppColours.primaryColor,
                  textColor: AppColours.shineBlack,
                  padding: EdgeInsets.zero,
                ),
                const SizedBox(height: 15),
                if (selectedImages.isNotEmpty)
                  SizedBox(
                    height: 100,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: selectedImages.length,
                      itemBuilder: (_, index) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          child: Image.file(
                            selectedImages[index],
                            width: 100,
                            height: 100,
                            fit: BoxFit.cover,
                          ),
                        );
                      },
                    ),
                  ),
                const SizedBox(height: 10),
                CustomButton(
                  buttonText: selectedImages.length >= 3
                      ? 'MAX 3 IMAGES SELECTED'
                      : 'ADD IMAGES',
                  onPressed: () {
                    if (selectedImages.length < 3) {
                      pickImage();
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('You can only select up to 3 images.')),
                      );
                    }
                  },
                  buttonColor: AppColours.primaryColor,
                  textColor: AppColours.shineBlack,
                  padding: EdgeInsets.zero,
                ),
                const SizedBox(height: 15),
                CommonTextField(
                  controller: streetController,
                  hintText: 'Street',
                  onTextChanged: (_) {},
                  icon: const Icon(Icons.streetview),
                  isPasswordField: false,
                ),
                const SizedBox(height: 15),
                CommonTextField(
                  controller: landmarkController,
                  hintText: 'Landmark',
                  onTextChanged: (_) {},
                  icon: const Icon(Icons.landscape),
                  isPasswordField: false,
                ),
                const SizedBox(height: 15),
                CommonTextField(
                  controller: cityController,
                  hintText: 'City',
                  onTextChanged: (_) {},
                  icon: const Icon(Icons.location_city),
                  isPasswordField: false,
                ),
                const SizedBox(height: 15),
                CommonTextField(
                  controller: stateController,
                  hintText: 'State',
                  onTextChanged: (_) {},
                  icon: const Icon(Icons.map),
                  isPasswordField: false,
                ),
                const SizedBox(height: 15),
                CommonTextField(
                  controller: pincodeController,
                  hintText: 'Pincode',
                  onTextChanged: (_) {},
                  icon: const Icon(Icons.pin_drop),
                  isPasswordField: false,
                ),
                const SizedBox(height: 20),
                CustomButton(
                  buttonText: 'SUBMIT',
                  onPressed: () {
                    
                  },
                  buttonColor: AppColours.primaryColor,
                  textColor: AppColours.shineBlack,
                  padding: EdgeInsets.zero,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
