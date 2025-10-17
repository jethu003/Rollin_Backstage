import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rollin_backstage/data/repositories/theatre_repository_impl.dart';
import 'package:rollin_backstage/domain/usecases/register_theatre.dart';
import 'package:rollin_backstage/presentation/blocs/register/bloc/thetre_register_bloc.dart';
import 'package:rollin_backstage/presentation/blocs/register/bloc/thetre_register_event.dart';
import 'package:rollin_backstage/presentation/blocs/register/bloc/thetre_register_state.dart';
import 'package:rollin_backstage/presentation/resourses/app_colours.dart';
import 'package:rollin_backstage/presentation/screens/authentication/complete_profile.dart';
import 'package:rollin_backstage/presentation/widgets/custom_button.dart';
import 'package:rollin_backstage/presentation/widgets/flushbar.dart';
import 'package:rollin_backstage/presentation/widgets/textform_field.dart';

class TheatreRegister extends StatelessWidget {
  TheatreRegister({super.key});

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TheatreRegisterBloc(
        registerUseCase: RegisterTheatreUseCase(
            TheatreRepositoryImpl(FirebaseFirestore.instance)),
      ),
      child: Scaffold(
        backgroundColor: AppColours.shineBlack,
        body: Center(
          child: Card(
            elevation: 20,
            child: Container(
              padding: const EdgeInsets.all(16),
              width: 350,
              height: 450,
              decoration: BoxDecoration(
                color: AppColours.shineBlack,
                border: Border.all(
                  color: AppColours.shineWhite,
                  width: 1,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: BlocConsumer<TheatreRegisterBloc, TheatreRegisterState>(
                listener: (context, state) {
                  if (state is TheatreRegisterSuccess) {
                    showFlushBar(context, "Let Complete The Profile",
                    );
                    Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                            builder: (_) => CompleteProfile(
                                  id: state.uid,
                                  name: nameController.text.trim(),
                                  email: state.email,
                                )));
                  } else if (state is TheatreRegisterFailure) {
                   showFlushBar(context, "Email Already Used",
                    );
                  }
                },
                builder: (context, state) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      const Center(
                        child: Text(
                          'THEATRE REGISTER',
                          style: TextStyle(
                            color: AppColours.shineWhite,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      CommonTextField(
                        controller: nameController,
                        hintText: 'Theatre Name',
                        onTextChanged: (_) {},
                        icon: const Icon(
                          Icons.abc,
                          color: AppColours.insideGrey,
                        ),
                        isPasswordField: false,
                      ),
                      CommonTextField(
                        controller: emailController,
                        hintText: 'Enter Email',
                        onTextChanged: (_) {},
                        icon: const Icon(
                          Icons.email_outlined,
                          color: AppColours.insideGrey,
                        ),
                        isPasswordField: false,
                      ),
                      CommonTextField(
                        controller: passwordController,
                        hintText: 'Enter Password',
                        onTextChanged: (_) {},
                        icon: const Icon(
                          Icons.password_outlined,
                          color: AppColours.insideGrey,
                        ),
                        isPasswordField: true,
                      ),
                      const SizedBox(height: 20),
                      state is TheatreRegisterLoading
                          ? const Center(child: CircularProgressIndicator())
                          : CustomButton(
                              buttonText: 'REGISTER',
                              onPressed: () {
                                FocusScope.of(context).unfocus();
                                final name = nameController.text.trim();
                                final email = emailController.text.trim();
                                final password = passwordController.text.trim();

                                // VALIDATIONS
                                final emailRegex = RegExp(
                                    r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');

                                if (name.isEmpty ||
                                    email.isEmpty ||
                                    password.isEmpty) {
                                showFlushBar(context, "All Fields Required",
                    );
                                  return;
                                }

                                if (!emailRegex.hasMatch(email)) {
                                showFlushBar(context, "Enter A Valid Email",
                    );
                                  return;
                                }

                                // If validation passes, trigger Bloc event
                                context.read<TheatreRegisterBloc>().add(
                                      RegisterButtonClicked(
                                        name: name,
                                        email: email,
                                        password: password,
                                      ),
                                    );
                              },
                              buttonColor: AppColours.primaryColor,
                              textColor: AppColours.shineBlack,
                              padding: EdgeInsets.zero,
                            ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
