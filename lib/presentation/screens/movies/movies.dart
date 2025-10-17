import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rollin_backstage/data/repositories/movie_repoimpl.dart';
import 'package:rollin_backstage/domain/usecases/movie_usecase.dart';
import 'package:rollin_backstage/presentation/blocs/movie_bloc/movie_bloc.dart';
import 'package:rollin_backstage/presentation/blocs/movie_bloc/movie_event.dart';
import 'package:rollin_backstage/presentation/blocs/movie_bloc/movie_state.dart';
import 'package:rollin_backstage/presentation/resourses/app_colours.dart';


class TheatreMovies extends StatelessWidget {
  const TheatreMovies({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = MovieRepositoryImpl(FirebaseFirestore.instance);
    final getNowPlayingMovies = GetNowPlayingMovies(repo);

    return BlocProvider(
      create: (_) => MovieBloc(getNowPlayingMovies)..add(FetchNowPlayingMovies()),
      child: Builder(
        builder: (context) {
          final size = MediaQuery.of(context).size;
          final width = size.width;
          final height = size.height;

          return Scaffold(
            appBar: AppBar(
              automaticallyImplyLeading: false,
              elevation: 4,
              backgroundColor: AppColours.shineBlack,
              title: const Text('Now Playing'),
            ),
            backgroundColor: AppColours.shineBlack,
            body: BlocBuilder<MovieBloc, MovieState>(
              builder: (context, state) {
                if (state is MovieLoading) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.amber),
                  );
                } else if (state is MovieSuccess) {
                  final movies = state.movies;

                  if (movies.isEmpty) {
                    return const Center(
                      child: Text(
                        "No movies available",
                        style: TextStyle(color: Colors.white),
                      ),
                    );
                  }

                  return Padding(
                    padding: EdgeInsets.all(width * 0.03),
                    child: SingleChildScrollView(
                      child: Wrap(
                        spacing: width * 0.04,
                        runSpacing: height * 0.02,
                        children: movies.map((movie) {
                          double itemWidth =
                              (width - (width * 0.04) - (width * 0.06)) / 2;

                          return SizedBox(
                            width: itemWidth,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Poster
                                Container(
                                  width: itemWidth,
                                  height: height * 0.30,
                                  decoration: BoxDecoration(
                                    image: DecorationImage(
                                      image: NetworkImage(movie.posterUrl),
                                      fit: BoxFit.cover,
                                    ),
                                    borderRadius:
                                        BorderRadius.circular(width * 0.02),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                // Title
                                Text(
                                  movie.title,
                                  style: const TextStyle(
                                    color: AppColours.shineWhite,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                // Language
                                Text(
                                  movie.language,
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                // Genres
                                Text(
                                  movie.genres.join(" • "),
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),

                                 Align(
      alignment: Alignment.centerRight,
      child: IconButton(
        onPressed: () {
          // later: add show creation logic here
        },
        icon: const Icon(Icons.add_circle, color: Colors.amber, size: 28),
      ),
    ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  );
                } else if (state is MovieFailure) {
                  return Center(
                    child: Text(
                      "Error: ${state.message}",
                      style: const TextStyle(color: Colors.red),
                    ),
                  );
                }

                return const SizedBox();
              },
            ),
          );
        },
      ),
    );
  }
}
