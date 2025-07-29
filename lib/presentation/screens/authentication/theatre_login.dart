import 'package:flutter/material.dart';
import 'package:rollin_backstage/presentation/resourses/app_colours.dart';
import 'package:rollin_backstage/presentation/screens/authentication/theatre_register.dart';
import 'package:rollin_backstage/presentation/screens/authentication/complete_profile.dart';
import 'package:rollin_backstage/presentation/widgets/custom_button.dart';
import 'package:rollin_backstage/presentation/widgets/textform_field.dart';

class TheatreLogin extends StatelessWidget {
  TheatreLogin({super.key});

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColours.shineBlack,
      body: Center(
        child: Card(
          elevation: 20,
          color: AppColours.primaryColor,
          child: Container(
            padding: const EdgeInsets.all(16),
            width: 350,
            height: 425,
            decoration: BoxDecoration(
              color: AppColours.shineBlack,
              border: Border.all(color: AppColours.primaryColor, width: 1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                const Text(
                  'THEATRE LOGIN',
                  style: TextStyle(
                    color: AppColours.primaryColor,
                    fontSize: 16,
                  ),
                ),
                CommonTextField(
                  controller: emailController,
                  hintText: 'Enter Email',
                  onTextChanged: (_) {},
                  icon: const Icon(Icons.email_outlined,
                      color: AppColours.insideGrey, size: 15),
                  isPasswordField: false,
                ),
                CommonTextField(
                  controller: passwordController,
                  hintText: 'Enter Password',
                  onTextChanged: (_) {},
                  icon: const Icon(Icons.password_outlined,
                      color: AppColours.insideGrey, size: 15),
                  isPasswordField: true,
                ),
                CustomButton(
                  buttonText: 'LOGIN',
                  onPressed: () {
                    final email = emailController.text.trim();
                    final password = passwordController.text.trim();
                    final emailRegex =
                        RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');

                    if (email.isEmpty || password.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('All fields are required'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }

                    if (!emailRegex.hasMatch(email)) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Enter a valid email'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }

                    // Simulate login success for demo
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CompleteProfile(
                          id: 'demo_id',
                          name: 'Demo Theatre',
                          email: email,
                        ),
                      ),
                    );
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
                      style: TextStyle(color: Colors.white, fontSize: 12),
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
                        style: TextStyle(color: Colors.purple, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
