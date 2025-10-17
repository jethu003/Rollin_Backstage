import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rollin_backstage/data/repositories/theatre_login_repoimpl.dart';
import 'package:rollin_backstage/domain/repositories/theatre_login_repo.dart';
import 'package:rollin_backstage/presentation/blocs/theatrelogin/theatre_login_bloc.dart';
import 'package:rollin_backstage/presentation/blocs/theatrelogin/theatre_login_event.dart';
import 'package:rollin_backstage/presentation/blocs/theatrelogin/theatre_login_state.dart';
import 'package:rollin_backstage/presentation/resourses/app_colours.dart';
import 'package:rollin_backstage/presentation/screens/bottom_navigator/bottom_navigator.dart';
import 'package:rollin_backstage/presentation/widgets/custom_button.dart';
import 'package:rollin_backstage/presentation/widgets/flushbar.dart';
import 'package:rollin_backstage/presentation/widgets/textform_field.dart';
import 'theatre_register.dart';
import '../movies/movies.dart';

class TheatreLoginScreen extends StatelessWidget {
  TheatreLoginScreen({super.key});

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final TheatreRepository repository =
        TheatreLoginRepositoryImpl(FirebaseFirestore.instance);

    return BlocProvider(
      create: (_) => TheatreLoginBloc(repository),
      child: Scaffold(
        backgroundColor: AppColours.shineBlack,
        body: Center(
          child: Card(
            elevation: 20,
            child: Container(
              padding: const EdgeInsets.all(16),
              width: 350,
              height: 425,
              decoration: BoxDecoration(
                color: AppColours.shineBlack,
                border: Border.all(color: AppColours.shineWhite, width: 1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: BlocConsumer<TheatreLoginBloc, TheatreLoginState>(
                listener: (context, state) {
                  if (state is TheatreLoginApproved) {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => BottomNavigator()),
                    );
                  } else if (state is TheatreLoginBlocked) {
                   showFlushBar(context, "Your account is blocked",
                    );
                  } else if (state is TheatreLoginPending) {
                    showFlushBar(context, "Pending admin approval",
                    );
                  } else if (state is TheatreLoginNotRegistered) {
                   showFlushBar(context, "Please Register First",
                    );
                  } else if (state is TheatreLoginError) {
                  showFlushBar(context, "Check email and password",
                    );
                  }
                },
                builder: (context, state) {
                  if (state is TheatreLoginLoading) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: AppColours.primaryColor,
                      ),
                    );
                  }

                  return Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      const Text(
                        'THEATRE LOGIN',
                        style: TextStyle(
                          color: AppColours.shineWhite,
                          fontSize: 16,
                        ),
                      ),
                      CommonTextField(
                        controller: emailController,
                        hintText: 'Enter Email',
                        onTextChanged: (_) {},
                        icon: const Icon(
                          Icons.email_outlined,
                          color: AppColours.insideGrey,
                          size: 15,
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
                          size: 15,
                        ),
                        isPasswordField: true,
                      ),
                      CustomButton(
                        buttonText: 'LOGIN',
                        onPressed: () {
                          FocusScope.of(context).unfocus();
                          final email = emailController.text.trim();
                          final password = passwordController.text.trim();

                          // Validation
                          final emailRegex =
                              RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');

                          if (email.isEmpty || password.isEmpty) {
                          showFlushBar(context, "Fill all Fields",);
                            return;
                          }

                          if (!emailRegex.hasMatch(email)) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Enter a valid email"),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }

                          context
                              .read<TheatreLoginBloc>()
                              .add(LoginWithEmail(email, password));

                          
                        },
                        buttonColor: AppColours.primaryColor,
                        textColor: AppColours.shineBlack,
                        padding: const EdgeInsets.all(0),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          const Text(
                            'Not a user?',
                            style: TextStyle(
                                color: AppColours.shineWhite, fontSize: 12),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => TheatreRegister()),
                              );
                            },
                            child: const Text(
                              'Register',
                              style: TextStyle(
                                  color: AppColours.primaryColor, fontSize: 12),
                            ),
                          ),
                        ],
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
