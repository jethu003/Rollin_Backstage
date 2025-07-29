import 'package:flutter/material.dart';
import 'package:rollin_backstage/presentation/resourses/app_colours.dart';
import 'package:rollin_backstage/presentation/screens/authentication/theatre_login.dart';
import 'package:rollin_backstage/presentation/widgets/custom_button.dart';

class OTPVerificationPage extends StatefulWidget {
  final String id;

  const OTPVerificationPage({super.key, required this.id});

  @override
  State<OTPVerificationPage> createState() => _OTPVerificationPageState();
}

class _OTPVerificationPageState extends State<OTPVerificationPage> {
  late TextEditingController otpController;
  int _remainingTime = 60;
  bool _canResend = false;
  late final ticker;

  @override
  void initState() {
    super.initState();
    otpController = TextEditingController();
    startTimer();
  }

  void startTimer() {
    setState(() {
      _canResend = false;
      _remainingTime = 60;
    });

    ticker = Future.delayed(Duration.zero, () async {
      while (_remainingTime > 0) {
        await Future.delayed(const Duration(seconds: 1));
        setState(() {
          _remainingTime--;
        });
      }
      setState(() {
        _canResend = true;
      });
    });
  }

  @override
  void dispose() {
    otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColours.shineBlack,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Enter the 6-digit OTP sent to your email',
                style: TextStyle(
                  color: AppColours.shineWhite,
                  fontSize: 16,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              TextField(
                style: const TextStyle(color: Colors.white),
                cursorColor: AppColours.insideGrey,
                controller: otpController,
                keyboardType: TextInputType.number,
                maxLength: 6,
                decoration: const InputDecoration(
                  hintText: 'Enter OTP',
                  hintStyle: TextStyle(
                    color: AppColours.insideGrey,
                    fontSize: 13,
                  ),
                  filled: true,
                  fillColor: Colors.white10,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                    borderSide: BorderSide(color: AppColours.primaryColor),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                    borderSide: BorderSide(color: AppColours.primaryColor),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              CustomButton(
                buttonText: 'VERIFY OTP',
                onPressed: () {
                  final input = otpController.text.trim();
                  if (input.length == 6 && int.tryParse(input) != null) {
                    // Simulate success
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => TheatreLogin()),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Enter a valid 6-digit OTP")),
                    );
                  }
                },
                buttonColor: AppColours.primaryColor,
                textColor: AppColours.shineBlack,
                padding: const EdgeInsets.all(0),
              ),
              const SizedBox(height: 15),
              _canResend
                  ? TextButton(
                      onPressed: () {
                        // Simulate resend
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("OTP resent")),
                        );
                        startTimer();
                      },
                      child: const Text('Resend OTP'),
                    )
                  : Text(
                      'Resend OTP in $_remainingTime s',
                      style: const TextStyle(color: AppColours.insideGrey),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
