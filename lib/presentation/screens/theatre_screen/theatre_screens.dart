import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:rollin_backstage/presentation/screens/theatre_screen/add_screens_layout.dart';
import 'package:rollin_backstage/presentation/screens/theatre_screen/create_show.dart';
import 'package:rollin_backstage/presentation/widgets/custom_appbar.dart';

class TheatreScreensPage extends StatefulWidget {
  final String theatreId = FirebaseAuth.instance.currentUser!.uid;

  TheatreScreensPage({super.key});

  @override
  State<TheatreScreensPage> createState() => _TheatreScreensPageState();
}

class _TheatreScreensPageState extends State<TheatreScreensPage> {
  final String theatreId = FirebaseAuth.instance.currentUser!.uid;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('userprofile')
            .doc(theatreId)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          var data = snapshot.data!.data() as Map<String, dynamic>?;

          if (data == null) return const Center(child: Text("No theatre found"));

          List screens = data['screens'] ?? [];

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 0.9, // slightly taller to fit better
            ),
            itemCount: screens.length + 1, // +1 for add new screen card
            itemBuilder: (context, index) {
              if (index == screens.length) {
                // Add Screen Card
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AddScreenAndLayoutPage(),
                      ),
                    );
                  },
                  child: Card(
                    color: Colors.grey[800],
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(Icons.add, size: 40, color: Colors.green),
                          SizedBox(height: 8),
                          Text(
                            "Add Screen",
                            style: TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }

              var screen = screens[index];
              String screenName = screen['screenName'] ?? "Screen ${index + 1}";
              List shows = screen['shows'] ?? [];

              return Card(
                color: Colors.grey[900],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min, // ✅ fixes overflow
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          screenName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Display first show poster if available
                      if (shows.isNotEmpty)
                        Flexible(
                          flex: 2,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              shows[0]['moviePoster'] ?? '',
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(
                                Icons.broken_image,
                                size: 50,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        )
                      else
                        const Flexible(
                          flex: 2,
                          child: Center(
                            child: Text(
                              "",
                              style: TextStyle(color: Colors.white70),
                            ),
                          ),
                        ),

                      const SizedBox(height: 8),
                      IconButton(
                        icon: const Icon(Icons.add, color: Colors.green, size: 28),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => CreateShowScreen(
                                theatreId: widget.theatreId, screen: screen,
                               
                              ),
                            ),
                          );
                        },
                      ),
                      const Text(
                        "Add Show",
                        style: TextStyle(color: Colors.white70),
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




