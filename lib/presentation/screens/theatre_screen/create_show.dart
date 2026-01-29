

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rollin_backstage/presentation/blocs/create_shows/create_shows_bloc.dart';
import 'package:rollin_backstage/presentation/blocs/create_shows/create_shows_event.dart';
import 'package:rollin_backstage/presentation/blocs/create_shows/create_shows_state.dart';
import 'package:rollin_backstage/presentation/resourses/app_colours.dart';
import 'package:rollin_backstage/presentation/screens/bottom_navigator/bottom_navigator.dart';
import 'package:rollin_backstage/presentation/screens/theatre_screen/theatre_screens.dart';
import 'package:rollin_backstage/presentation/widgets/custom_button.dart';
import 'package:rollin_backstage/presentation/widgets/flushbar.dart';
import '../../../../domain/usecases/create_show_usecase.dart';


class CreateShowScreen extends StatelessWidget {
  final Map<String, dynamic> screen;
  final String theatreId;

  const CreateShowScreen({super.key, required this.screen, required this.theatreId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CreateShowBloc(CreateShowUseCase(FirebaseFirestore.instance)),
      child: BlocConsumer<CreateShowBloc, CreateShowState>(
        listener: (context, state) {
          if (state.message != null) {
            showFlushBar(context, state.message!,
                backgroundColor: state.success ? AppColours.shineWhite : AppColours.shineWhite);
          }
          if (state.success) {
            Future.delayed(const Duration(milliseconds: 700), () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => BottomNavigator()),
              );
            });
          }
        },
        builder: (context, state) {
          final bloc = context.read<CreateShowBloc>();
          final width = MediaQuery.of(context).size.width;

          return Scaffold(
            backgroundColor:AppColours.shineBlack,
            appBar: AppBar(
              title: const Text('Create Show', style: TextStyle(fontWeight: FontWeight.bold)),
              backgroundColor:AppColours.shineBlack,
              elevation: 0,
            ),
            body: state.loading
                ? const Center(child: CircularProgressIndicator())
                : Padding(
                    padding: EdgeInsets.all(width * 0.04),
                    child: ListView(
                      children: [
                        const Text('Select Now Playing Movie',
                            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 10),
                        StreamBuilder<QuerySnapshot>(
                          stream: FirebaseFirestore.instance.collection('now_playing').snapshots(),
                          builder: (context, snapshot) {
                            if (!snapshot.hasData) {
                              return const Center(child: CircularProgressIndicator());
                            }

                            final movies = snapshot.data!.docs;
                            return DropdownButtonFormField<String>(
                              isExpanded: true,
                              value: state.selectedMovieDocId,
                              hint: const Text('Choose a movie'),
                              items: movies.map((doc) {
                                final data = doc.data() as Map<String, dynamic>;
                                return DropdownMenuItem<String>(
                                  value: doc.id,
                                  child: Row(
                                    children: [
                                      if (data['posterUrl'] != null)
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(6),
                                          child: Image.network(data['posterUrl'],
                                              width: 40, height: 60, fit: BoxFit.cover),
                                        ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(data['title'] ?? 'Unknown Movie',
                                            overflow: TextOverflow.ellipsis),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                              onChanged: (val) {
                                final movieData = movies
                                    .firstWhere((d) => d.id == val)
                                    .data() as Map<String, dynamic>;
                                bloc.add(SelectMovieEvent(val!, movieData));
                              },
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                        if (state.selectedMovieData != null)
                          Card(
                            elevation: 3,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.network(
                                      state.selectedMovieData!['posterUrl'],
                                      width: 90,
                                      height: 130,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(state.selectedMovieData!['title'] ?? '',
                                        style: const TextStyle(
                                            fontSize: 17, fontWeight: FontWeight.bold)),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Show Dates & Timings',
                                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                            CustomButton(
                              buttonText: 'Add Date',
                              onPressed: () async {
                                final picked = await showDatePicker(
                                  context: context,
                                  firstDate: DateTime.now(),
                                  lastDate: DateTime.now().add(const Duration(days: 90)),
                                  initialDate: DateTime.now(),
                                );
                                if (picked != null) bloc.add(AddDateEvent(picked));
                              },
                              buttonColor: AppColours.primaryColor,
                              textColor: AppColours.shineBlack,
                              padding: EdgeInsets.zero,
                              buttonSize: Size(width * 0.35, 45),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        for (final entry in state.dateTimings.entries)
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(entry.key.split('|')[1],
                                          style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600)),
                                      Row(
                                        children: [
                                          IconButton(
                                            icon: const Icon(Icons.add,
                                                color: Colors.green),
                                            onPressed: () async {
                                              final time = await showTimePicker(
                                                  context: context,
                                                  initialTime: TimeOfDay.now());
                                              if (time != null) {
                                                bloc.add(AddTimeEvent(entry.key, time));
                                              }
                                            },
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.delete,
                                                color: Colors.red),
                                            onPressed: () =>
                                                bloc.add(RemoveDateEvent(entry.key)),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  Wrap(
                                    spacing: 8,
                                    children: [
                                      for (final t in entry.value)
                                        Chip(
                                          label: Text(t),
                                          onDeleted: () =>
                                              bloc.add(RemoveTimeEvent(entry.key, t)),
                                        )
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        const SizedBox(height: 24),
                        CustomButton(
                          buttonText: 'Create Show',
                          buttonColor: AppColours.primaryColor,
                          textColor: AppColours.shineBlack,
                          onPressed: () =>
                              bloc.add(SubmitShowEvent(theatreId, screen)),
                          padding: EdgeInsets.zero,
                          buttonSize: Size(width, 55),
                        ),
                      ],
                    ),
                  ),
          );
        },
      ),
    );
  }
}

