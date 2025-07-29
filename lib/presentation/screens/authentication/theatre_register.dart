import 'package:flutter/material.dart';
import 'package:rollin_backstage/presentation/resourses/app_colours.dart';
import 'package:rollin_backstage/presentation/screens/authentication/complete_profile.dart';
import 'package:rollin_backstage/presentation/widgets/custom_button.dart';
import 'package:rollin_backstage/presentation/widgets/textform_field.dart';

class TheatreRegister extends StatelessWidget {
  TheatreRegister({super.key});

  final TextEditingController nameController = TextEditingController();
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
            height: 400,
            decoration: BoxDecoration(
              color: AppColours.shineBlack,
              border: Border.all(
                color: AppColours.primaryColor,
                width: 1,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                const Center(
                  child: Text(
                    'THEATRE REGISTER',
                    style: TextStyle(
                      color: AppColours.primaryColor,
                      fontSize: 15,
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
                    size: 15,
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
                  buttonText: 'REGISTER',
                  onPressed: () {
                    final name = nameController.text.trim();
                    final email = emailController.text.trim();

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CompleteProfile(
                          id: 'dummy_id',
                          name: name,
                          email: email,
                        ),
                      ),
                    );
                  },
                  buttonColor: AppColours.primaryColor,
                  textColor: AppColours.shineBlack,
                  padding: const EdgeInsets.all(0),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
