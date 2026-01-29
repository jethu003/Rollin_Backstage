import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rollin_backstage/data/repositories/complete_profile_repository.dart';
import 'package:rollin_backstage/domain/usecases/complete_profile_usecase.dart';
import 'package:rollin_backstage/domain/entities/complete_profile.dart';
import 'package:rollin_backstage/presentation/blocs/complete_profile/bloc/complete_profile_bloc.dart';
import 'package:rollin_backstage/presentation/blocs/complete_profile/bloc/complete_profile_event.dart';
import 'package:rollin_backstage/presentation/blocs/complete_profile/bloc/complete_profile_state.dart';
import 'package:rollin_backstage/presentation/blocs/imagepicker/bloc/imagepickers_bloc.dart';
import 'package:rollin_backstage/presentation/resourses/app_colours.dart';
import 'package:rollin_backstage/presentation/screens/authentication/auth_widgets/custom_dialogue.dart';
import 'package:rollin_backstage/presentation/screens/authentication/theatre_login.dart';
import 'package:rollin_backstage/presentation/widgets/custom_button.dart';
import 'package:rollin_backstage/presentation/widgets/flushbar.dart';
import 'package:rollin_backstage/presentation/widgets/textform_field.dart';
import 'package:rollin_backstage/presentation/widgets/custom_shimmer.dart'; 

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

  bool _isSubmitting = false; // ✅ shimmer flag

  @override
  void initState() {
    super.initState();
    nameController.text = widget.name;
    emailController.text = widget.email;
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ImagePickerBloc()),
        BlocProvider(
          create: (_) {
            final repo = UserProfileRepositoryImpl(FirebaseFirestore.instance);
            final usecase = SubmitUserProfile(repo);
            return UserProfileBloc(usecase);
          },
        ),
      ],
      child: Builder(
        builder: (newContext) {
          return BlocListener<UserProfileBloc, UserProfileState>(
            listener: (context, state) {
              if (state is UserProfileLoading) {
                setState(() => _isSubmitting = true);
              } else if (state is UserProfileSuccess) {
                setState(() => _isSubmitting = false);
                showFlushBar(context, "Profile submitted successfully");
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => TheatreLoginScreen()),
                );
              } else if (state is UserProfileFailure) {
                setState(() => _isSubmitting = false);
                showFlushBar(context, state.error);
              }
            },
            child: Scaffold(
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
                            final result =
                                await showDialog<Map<String, dynamic>>(
                              context: context,
                              builder: (_) => const LocationPickerDialog(),
                            );
                            if (result != null) {
                              locationController.text = result['location'] ?? '';
                              streetController.text = result['street'] ?? '';
                              landmarkController.text = result['landmark'] ?? '';
                              cityController.text = result['city'] ?? '';
                              stateController.text = result['state'] ?? '';
                              pincodeController.text =
                                  result['pin']?.toString() ?? '';
                              latLngNotifier.value = {
                                'lat': (result['latlng']?['lat'] ?? 0.0)
                                    .toDouble(),
                                'lng': (result['latlng']?['lng'] ?? 0.0)
                                    .toDouble(),
                              };
                            }
                          },
                          buttonColor: AppColours.primaryColor,
                          textColor: AppColours.shineBlack,
                          padding: EdgeInsets.zero,
                        ),
                        const SizedBox(height: 15),

                        BlocBuilder<ImagePickerBloc, ImagePickerState>(
                          builder: (context, state) {
                            return Column(
                              children: [
                                if (state.images.isNotEmpty)
                                  SizedBox(
                                    height: 100,
                                    child: ListView.builder(
                                      scrollDirection: Axis.horizontal,
                                      itemCount: state.images.length,
                                      itemBuilder: (_, index) {
                                        return Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: 5),
                                          child: Stack(
                                            children: [
                                              Image.file(
                                                state.images[index],
                                                width: 100,
                                                height: 100,
                                                fit: BoxFit.cover,
                                              ),
                                              Positioned(
                                                top: 0,
                                                right: 0,
                                                child: IconButton(
                                                  icon: const Icon(
                                                    Icons.close,
                                                    color: Colors.red,
                                                  ),
                                                  onPressed: () {
                                                    newContext
                                                        .read<ImagePickerBloc>()
                                                        .add(RemoveImageEvent(index));
                                                  },
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                const SizedBox(height: 10),
                                CustomButton(
                                  buttonText: state.images.length >= 3
                                      ? 'MAX 3 IMAGES SELECTED'
                                      : 'ADD IMAGE',
                                  onPressed: () async {
                                    if (state.images.length < 3) {
                                      final picker = ImagePicker();
                                      final XFile? picked =
                                          await picker.pickImage(source: ImageSource.gallery);
                                      if (picked != null) {
                                        newContext.read<ImagePickerBloc>().add(
                                              AddImageEvent(File(picked.path)),
                                            );
                                      }
                                    } else {
                                      showFlushBar(context, "You can select up to only 3 images");
                                    }
                                  },
                                  buttonColor: AppColours.primaryColor,
                                  textColor: AppColours.shineBlack,
                                  padding: EdgeInsets.zero,
                                ),
                              ],
                            );
                          },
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

                        // ✅ Shimmer when submitting
                        _isSubmitting
                            ? CustomShimmer(
                                duration: const Duration(seconds: 3),
                                child: CustomButton(
                                  buttonText: 'SUBMITTING...',
                                  onPressed: () {},
                                  buttonColor: AppColours.primaryColor,
                                  textColor: AppColours.shineBlack,
                                  padding: EdgeInsets.zero,
                                ),
                              )
                            : CustomButton(
                                buttonText: 'SUBMIT',
                                onPressed: () {
                                  FocusScope.of(context).unfocus();
                                  final imageBloc = newContext.read<ImagePickerBloc>();
                                  final profile = UserProfileEntity(
                                    id: widget.id,
                                    name: nameController.text.trim(),
                                    email: emailController.text.trim(),
                                    location: locationController.text.trim(),
                                    street: streetController.text.trim(),
                                    landmark: landmarkController.text.trim(),
                                    city: cityController.text.trim(),
                                    state: stateController.text.trim(),
                                    pincode: pincodeController.text.trim(),
                                    images: imageBloc.state.images.map((f) => f.path).toList(),
                                    lat: latLngNotifier.value['lat'] ?? 0.0,
                                    lng: latLngNotifier.value['lng'] ?? 0.0,
                                    status: "pending",
                                  );

                                  newContext
                                      .read<UserProfileBloc>()
                                      .add(SubmitProfileEvent(profile));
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
            ),
          );
        },
      ),
    );
  }
}
