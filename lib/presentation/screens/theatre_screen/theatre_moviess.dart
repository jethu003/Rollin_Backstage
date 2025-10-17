import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rollin_backstage/data/repositories/movie_repoimpl.dart';
import 'package:rollin_backstage/domain/usecases/movie_usecase.dart';
import 'package:rollin_backstage/presentation/blocs/movie_bloc/movie_bloc.dart';
import 'package:rollin_backstage/presentation/blocs/movie_bloc/movie_event.dart';
import 'package:rollin_backstage/presentation/blocs/movie_bloc/movie_state.dart';
import 'package:rollin_backstage/presentation/resourses/app_colours.dart';
import 'package:rollin_backstage/presentation/screens/theatre_screen/create_show.dart';


class TheatreMoviess extends StatelessWidget {
  final String theatreId;
  final String screenId;
  final String screenName;

  const TheatreMoviess({
    super.key,
    required this.theatreId,
    required this.screenId,
    required this.screenName,
  });

  @override
  Widget build(BuildContext context) {
    final repo = MovieRepositoryImpl(FirebaseFirestore.instance);
    final getNowPlayingMovies = GetNowPlayingMovies(repo);

    return BlocProvider(
      create: (_) => MovieBloc(getNowPlayingMovies)..add(FetchNowPlayingMovies()),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColours.shineBlack,
          title: Text('Select a Movie for $screenName'),
        ),
        backgroundColor: AppColours.shineBlack,
        body: BlocBuilder<MovieBloc, MovieState>(
          builder: (context, state) {
            if (state is MovieLoading) {
              return const Center(child: CircularProgressIndicator(color: Colors.amber));
            } else if (state is MovieSuccess) {
              final movies = state.movies;

              if (movies.isEmpty) {
                return const Center(
                  child: Text("No movies available", style: TextStyle(color: Colors.white)),
                );
              }

              return Padding(
                padding: const EdgeInsets.all(12.0),
                child: GridView.builder(
                  itemCount: movies.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.65,
                  ),
                  itemBuilder: (context, index) {
                    final movie = movies[index];
                    return GestureDetector(
                      onTap: () {
                        // // navigate to create show page with movie and screen details
                        // Navigator.push(
                        //   context,
                        //   MaterialPageRoute(
                        //     builder: (_) => CreateShowScreen(screens: [],),
                        //   ),
                        // );
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Poster
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                image: DecorationImage(
                                  image: NetworkImage(movie.posterUrl),
                                  fit: BoxFit.cover,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            movie.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            movie.language,
                            style: const TextStyle(color: Colors.grey, fontSize: 12),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              );
            } else if (state is MovieFailure) {
              return Center(
                child: Text("Error: ${state.message}", style: const TextStyle(color: Colors.red)),
              );
            }

            return const SizedBox();
          },
        ),
      ),
    );
  }
}
