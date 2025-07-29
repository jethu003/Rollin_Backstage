import 'package:flutter/material.dart';
import 'package:rollin_backstage/presentation/widgets/custom_appbar.dart';
import 'package:rollin_backstage/presentation/widgets/custom_screens.dart';



class TheatreScreens extends StatelessWidget {
  const TheatreScreens({super.key});

  @override
  Widget build(BuildContext context) {
    return  const Scaffold(
      appBar: CustomAppBar(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
  SizedBox(height: 4,),
   CustomScreens()
 

        ],
      ),
    );
  }
}