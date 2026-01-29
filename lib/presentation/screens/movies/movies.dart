import 'package:another_flushbar/flushbar.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:rollin_backstage/presentation/resourses/app_colours.dart';
import 'package:rollin_backstage/presentation/screens/movies/show_details_screen.dart';

class TheatreMovies extends StatefulWidget {
  const TheatreMovies({super.key});

  @override
  State<TheatreMovies> createState() => _TheatreMoviesState();
}

class _TheatreMoviesState extends State<TheatreMovies> {
  late Future<List<QueryDocumentSnapshot>> _showsFuture;
  List<QueryDocumentSnapshot> _shows = [];

  @override
  void initState() {
    super.initState();
    _showsFuture = ShowService.getUpcomingUniqueShows();
  }

  void showFlushBar(BuildContext context, String message,
      {Color backgroundColor = Colors.black}) {
    Flushbar(
      message: message,
      duration: const Duration(seconds: 3),
      backgroundColor: backgroundColor,
      margin: const EdgeInsets.all(8),
      borderRadius: BorderRadius.circular(8),
      icon: const Icon(Icons.info_outline, color: Colors.white),
    ).show(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Now Playing"),
        backgroundColor: AppColours.shineBlack,
      ),
      backgroundColor: AppColours.shineBlack,
      body: FutureBuilder<List<QueryDocumentSnapshot>>(
        future: _showsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.orange),
            );
          }

          if (snapshot.hasData && _shows.isEmpty) {
            _shows = snapshot.data!;
          }

          if (_shows.isEmpty) {
            return const Center(
              child: Text(
                "No Upcoming Shows",
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: _shows.length,
            itemBuilder: (context, index) {
              var doc = _shows[index];
              var showData = doc.data() as Map<String, dynamic>? ?? {};

              String movieTitle = showData['movieTitle'] ?? "Unknown Movie";
              String screenName = showData['screenName'] ?? "N/A";
              String posterUrl = showData['posterUrl'] ?? "";
              String date = showData['date'] ?? "";
              String time = showData['time'] ?? "";

              DateTime showDateTime = DateTime.now();
              try {
                showDateTime =
                    DateFormat("yyyy-MM-dd hh:mm a").parse("$date $time");
              } catch (_) {}

              return InkWell(
                 onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ShowDetailScreen(showDoc: doc),
      ),
    );
  },
                child: Card(
                  color: Colors.black,
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 4,
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(12),
                          bottomLeft: Radius.circular(12),
                        ),
                        child: Image.network(
                          posterUrl,
                          width: 110,
                          height: 140,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Container(
                            width: 110,
                            height: 140,
                            color: Colors.grey.shade800,
                            child: const Icon(Icons.image_not_supported,
                                color: Colors.white70),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                movieTitle,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                screenName,
                                style: const TextStyle(
                                    color: Colors.orangeAccent,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                DateFormat("dd MMM - hh:mm a")
                                    .format(showDateTime),
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                
                      /// DELETE BUTTON
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.redAccent),
                        onPressed: () async {
                          await ShowService.deleteShow(doc.id);
                
                          setState(() {
                            _shows.removeAt(index); // 👈 instantly remove widget
                          });
                
                          showFlushBar(context, "Show Deleted",
                              backgroundColor: AppColours.shineWhite);
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}


// -----------------------------------------------------------------------------
class ShowService {
  static Future<List<QueryDocumentSnapshot>> getUpcomingUniqueShows() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return [];

    final now = DateTime.now();
    final userId = user.uid;

    final querySnapshot = await FirebaseFirestore.instance
        .collection('shows')
        .where('theatreId', isEqualTo: userId)
        .where('status', isEqualTo: 'active')
        .get();

    Map<String, QueryDocumentSnapshot> uniqueShows = {};

    for (var doc in querySnapshot.docs) {
      final data = doc.data();

      if (data['date'] == null || data['time'] == null) continue;

      try {
        DateTime showDate =
            DateFormat("yyyy-MM-dd hh:mm a").parse("${data['date']} ${data['time']}");

        if (showDate.isAfter(now)) {
          String movieId = data["movieId"].toString();

          if (!uniqueShows.containsKey(movieId) ||
              showDate.isBefore(_getShowDate(uniqueShows[movieId]!))) {
            uniqueShows[movieId] = doc;
          }
        }
      } catch (_) {}
    }

    return uniqueShows.values.toList();
  }

  static DateTime _getShowDate(QueryDocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return DateFormat("yyyy-MM-dd hh:mm a")
        .parse("${data['date']} ${data['time']}");
  }

  static Future<void> deleteShow(String docId) async {
    await FirebaseFirestore.instance.collection('shows').doc(docId).delete();
  }
}
