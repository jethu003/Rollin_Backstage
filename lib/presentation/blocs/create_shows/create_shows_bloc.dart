import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:rollin_backstage/domain/usecases/create_show_usecase.dart';
import 'package:rollin_backstage/presentation/blocs/create_shows/create_shows_event.dart';
import 'package:rollin_backstage/presentation/blocs/create_shows/create_shows_state.dart';

class CreateShowBloc extends Bloc<CreateShowEvent, CreateShowState> {
  final CreateShowUseCase createShowUseCase;

  CreateShowBloc(this.createShowUseCase) : super(const CreateShowState()) {
    // Select movie
    on<SelectMovieEvent>((e, emit) {
      emit(state.copyWith(
        selectedMovieDocId: e.movieId,
        selectedMovieData: e.movieData,
      ));
    });

    // Add a new date
    on<AddDateEvent>((e, emit) {
      final formatted = DateFormat('yyyy-MM-dd').format(e.date);
      final display = DateFormat('d MMMM yyyy').format(e.date);
      final key = '$formatted|$display';
      final updated = Map<String, List<String>>.from(state.dateTimings);
      updated.putIfAbsent(key, () => []);
      emit(state.copyWith(dateTimings: updated, message: null));
    });

    //  Add time with validation
    on<AddTimeEvent>((e, emit) {
      final now = DateTime.now();

      // Parse date key (split stored format: 'yyyy-MM-dd|d MMMM yyyy')
      final dateParts = e.dateKey.split('|').first;
      final date = DateTime.parse(dateParts);

      // Combine selected date + time
      final selectedDateTime = DateTime(
        date.year,
        date.month,
        date.day,
        e.time.hour,
        e.time.minute,
      );

      //  Prevent adding past times
      if (selectedDateTime.isBefore(now)) {
        emit(state.copyWith(message: 'Cannot add a past time.'));
        return;
      }

      // Format time like "02:15 PM"
      final hour = e.time.hourOfPeriod.toString().padLeft(2, '0');
      final minute = e.time.minute.toString().padLeft(2, '0');
      final period = e.time.period == DayPeriod.am ? 'AM' : 'PM';
      final formattedTime = "$hour:$minute $period";

      // Add time to the correct date
      final updated = Map<String, List<String>>.from(state.dateTimings);
      final times = updated[e.dateKey] ?? [];

      if (!times.contains(formattedTime)) {
        updated[e.dateKey] = [...times, formattedTime];
        emit(state.copyWith(dateTimings: updated, message: null));
      } else {
        emit(state.copyWith(message: 'This time already exists.'));
      }
    });

    // Remove a date
    on<RemoveDateEvent>((e, emit) {
      final updated = Map<String, List<String>>.from(state.dateTimings);
      updated.remove(e.dateKey);
      emit(state.copyWith(dateTimings: updated, message: null));
    });

    // Remove a time
    on<RemoveTimeEvent>((e, emit) {
      final updated = Map<String, List<String>>.from(state.dateTimings);
      updated[e.dateKey]?.remove(e.time);
      emit(state.copyWith(dateTimings: updated, message: null));
    });

    // ✅Submit show creation
    on<SubmitShowEvent>((e, emit) async {
      if (state.selectedMovieDocId == null) {
        emit(state.copyWith(message: 'Please select a movie.'));
        return;
      }
      if (state.dateTimings.isEmpty ||
          state.dateTimings.values.every((list) => list.isEmpty)) {
        emit(state.copyWith(message: 'Please add at least one date & time.'));
        return;
      }

      emit(state.copyWith(loading: true, message: null));
      try {
        final result = await createShowUseCase.execute(
          theatreId: e.theatreId,
          screen: e.screen,
          movieDocId: state.selectedMovieDocId!,
          dateTimings: state.dateTimings,
        );
        emit(state.copyWith(
          loading: false,
          success: true,
          message:
              ' Created ${result['created']} show(s), skipped ${result['skipped']} duplicate(s).',
        ));
      } catch (error) {
        emit(state.copyWith(loading: false, message: 'Error: $error'));
      }
    });
  }
}
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:intl/intl.dart';

// import 'package:rollin_backstage/domain/usecases/create_show_usecase.dart';
// import 'package:rollin_backstage/presentation/blocs/create_shows/create_shows_event.dart';
// import 'package:rollin_backstage/presentation/blocs/create_shows/create_shows_state.dart';

// class CreateShowBloc extends Bloc<CreateShowEvent, CreateShowState> {
//   final CreateShowUseCase createShowUseCase;
//   final QueryDocumentSnapshot? editShowDoc;

//   CreateShowBloc(
//     this.createShowUseCase, {
//     this.editShowDoc,
//   }) : super(const CreateShowState()) {
//     // ----------------------------------------------------------------------
//     // PREFILL DATA (EDIT MODE)
//     // ----------------------------------------------------------------------
//     if (editShowDoc != null) {
//       final data = editShowDoc!.data() as Map<String, dynamic>;

//       final dateKey = "${data['date']}|${data['displayDate']}";

//       // ⚠️ emit is allowed here because constructor runs before listeners attach
//       emit(state.copyWith(
//         selectedMovieDocId: data['movieDocId'],
//         selectedMovieData: {
//           'title': data['movieTitle'],
//           'posterUrl': data['posterUrl'],
//         },
//         dateTimings: {
//           dateKey: [data['time']],
//         },
//       ));
//     }

//     // ----------------------------------------------------------------------
//     // SELECT MOVIE
//     // ----------------------------------------------------------------------
//     on<SelectMovieEvent>((event, emit) {
//       emit(state.copyWith(
//         selectedMovieDocId: event.movieId,
//         selectedMovieData: event.movieData,
//       ));
//     });

//     // ----------------------------------------------------------------------
//     // ADD DATE
//     // ----------------------------------------------------------------------
//     on<AddDateEvent>((event, emit) {
//       final formatted = DateFormat('yyyy-MM-dd').format(event.date);
//       final display = DateFormat('d MMMM yyyy').format(event.date);
//       final key = '$formatted|$display';

//       final updated = Map<String, List<String>>.from(state.dateTimings);
//       updated.putIfAbsent(key, () => []);

//       emit(state.copyWith(dateTimings: updated, message: null));
//     });

//     // ----------------------------------------------------------------------
//     // ADD TIME (PAST VALIDATION)
//     // ----------------------------------------------------------------------
//     on<AddTimeEvent>((event, emit) {
//       final now = DateTime.now();
//       final date = DateTime.parse(event.dateKey.split('|').first);

//       final selectedDateTime = DateTime(
//         date.year,
//         date.month,
//         date.day,
//         event.time.hour,
//         event.time.minute,
//       );

//       if (selectedDateTime.isBefore(now)) {
//         emit(state.copyWith(message: 'Cannot add a past time.'));
//         return;
//       }

//       final hour = event.time.hourOfPeriod.toString().padLeft(2, '0');
//       final minute = event.time.minute.toString().padLeft(2, '0');
//       final period =
//           event.time.period == DayPeriod.am ? 'AM' : 'PM';
//       final formattedTime = "$hour:$minute $period";

//       final updated = Map<String, List<String>>.from(state.dateTimings);
//       final times = updated[event.dateKey] ?? [];

//       if (!times.contains(formattedTime)) {
//         updated[event.dateKey] = [...times, formattedTime];
//         emit(state.copyWith(dateTimings: updated, message: null));
//       } else {
//         emit(state.copyWith(message: 'This time already exists.'));
//       }
//     });

//     // ----------------------------------------------------------------------
//     // REMOVE DATE
//     // ----------------------------------------------------------------------
//     on<RemoveDateEvent>((event, emit) {
//       final updated = Map<String, List<String>>.from(state.dateTimings);
//       updated.remove(event.dateKey);
//       emit(state.copyWith(dateTimings: updated, message: null));
//     });

//     // ----------------------------------------------------------------------
//     // REMOVE TIME
//     // ----------------------------------------------------------------------
//     on<RemoveTimeEvent>((event, emit) {
//       final updated = Map<String, List<String>>.from(state.dateTimings);
//       updated[event.dateKey]?.remove(event.time);
//       emit(state.copyWith(dateTimings: updated, message: null));
//     });

//     // ----------------------------------------------------------------------
//     // SUBMIT (CREATE OR UPDATE)
//     // ----------------------------------------------------------------------
//     on<SubmitShowEvent>((event, emit) async {
//       if (state.selectedMovieDocId == null) {
//         emit(state.copyWith(message: 'Please select a movie.'));
//         return;
//       }

//       if (state.dateTimings.isEmpty ||
//           state.dateTimings.values.every((list) => list.isEmpty)) {
//         emit(state.copyWith(message: 'Please add at least one date & time.'));
//         return;
//       }

//       emit(state.copyWith(loading: true, message: null));

//       try {
//         // -------------------- UPDATE --------------------
//         if (editShowDoc != null) {
//           await createShowUseCase.updateShow(
//             showId: editShowDoc!.id,
//             theatreId: event.theatreId,
//             screen: event.screen,
//             movieDocId: state.selectedMovieDocId!,
//             dateTimings: state.dateTimings,
//           );

//           emit(state.copyWith(
//             loading: false,
//             success: true,
//             message: '✅ Show updated successfully.',
//           ));
//         }
//         // -------------------- CREATE --------------------
//         else {
//           final result = await createShowUseCase.execute(
//             theatreId: event.theatreId,
//             screen: event.screen,
//             movieDocId: state.selectedMovieDocId!,
//             dateTimings: state.dateTimings,
//           );

//           emit(state.copyWith(
//             loading: false,
//             success: true,
//             message:
//                 '✅ Created ${result['created']} show(s), skipped ${result['skipped']} duplicate(s).',
//           ));
//         }
//       } catch (error) {
//         emit(state.copyWith(
//           loading: false,
//           message: 'Error: $error',
//         ));
//       }
//     });
//   }
// }

