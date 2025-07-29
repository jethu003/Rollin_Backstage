import 'package:flutter/material.dart';
import 'package:rollin_backstage/presentation/resourses/app_colours.dart';
import 'package:rollin_backstage/presentation/widgets/custom_appbar.dart';
import 'package:rollin_backstage/presentation/widgets/custom_horizontal_containers.dart';
import 'package:rollin_backstage/presentation/widgets/movie_grid.dart';


class Movies extends StatelessWidget {
  const Movies({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: CustomAppBar(logoPath: 'assets/logo.png',),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
  SizedBox(height: 4,),
          Text(
              'Genre',
              style: TextStyle(
                fontSize: 18.0,
                
                color: AppColours.shineWhite
              ),
            ),
            SizedBox(height: 4,),
          CustomHorizontalContainers(),
              SizedBox(height: 4,),
     SizedBox(height: 4,),
          Text(
              'Languages',
              style: TextStyle(
                fontSize: 18.0,
                
                color: AppColours.shineWhite
              ),
            ),
            SizedBox(height: 4,),
          CustomHorizontalContainers(),
              SizedBox(height: 4,),
          Expanded(
            
            child: MovieGrid(),
          ),


        ],
      ),
    );
  }
}
