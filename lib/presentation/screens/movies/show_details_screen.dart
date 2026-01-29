import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:rollin_backstage/presentation/resourses/app_colours.dart';
import 'package:rollin_backstage/presentation/screens/movies/edit_show_screen.dart';

class ShowDetailScreen extends StatelessWidget {
  final QueryDocumentSnapshot showDoc;

  const ShowDetailScreen({super.key, required this.showDoc});

  @override
  Widget build(BuildContext context) {
    final data = showDoc.data() as Map<String, dynamic>;
    final tiers = List<Map<String, dynamic>>.from(data['tiers'] ?? []);

    return Scaffold(
      backgroundColor: AppColours.shineBlack,
      appBar: AppBar(
        backgroundColor: AppColours.shineBlack,
        elevation: 0,
        title: Text(
          data['movieTitle'],
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EditShowScreen(
                    showDoc: showDoc,
                    // theatreId: data['theatreId'],
                    // screen: {
                    //   'screenId': data['screenId'],
                    //   'screenName': data['screenName'],
                    //   'layout': data['layout'],
                    //   'tiers': data['tiers'],
                    // },
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [

          /// POSTER
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.network(
              data['posterUrl'],
              height: 260,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),

          const SizedBox(height: 16),

          
          Text(
            data['movieTitle'],
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: data['status'] == 'active'
                    ? Colors.green
                    : Colors.red,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                data['status'].toUpperCase(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          /// SHOW INFO
          _sectionTitle("Show Information"),
          _infoCard(
            icon: Icons.tv,
            title: "Screen",
            value: data['screenName'],
          ),
          _infoCard(
            icon: Icons.calendar_today,
            title: "Date",
            value: data['displayDate'],
          ),
          _infoCard(
            icon: Icons.access_time,
            title: "Time",
            value: data['time'],
          ),

          const SizedBox(height: 20),

          /// TIER PRICING
          _sectionTitle("Seat Pricing"),
          ...tiers.map((tier) => _tierCard(tier)),

          const SizedBox(height: 20),

          /// LAYOUT SUMMARY
          _sectionTitle("Layout Summary"),
          _layoutSummary(data['layout']),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          color: AppColours.shineWhite,
          fontSize: 17,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _infoCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Card(
      color: AppColours.shineBlack,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(icon, color: Colors.orange),
        title: Text(title, style: const TextStyle(color:AppColours.shineWhite )),
        subtitle: Text(value,
            style: const TextStyle(color: AppColours.shineWhite, fontSize: 16)),
      ),
    );
  }

  Widget _tierCard(Map<String, dynamic> tier) {
    return Card(
      color: AppColours.shineBlack,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        title: Text(
          tier['tierName'].toString().toUpperCase(),
          style: const TextStyle(
              color: AppColours.shineWhite, fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          "${tier['rows']} Rows • ${tier['cols']} Seats",
          style: const TextStyle(color: AppColours.shineWhite),
        ),
        trailing: Text(
          "₹${tier['price']}",
          style: const TextStyle(
              color: Colors.orange,
              fontSize: 16,
              fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _layoutSummary(Map<String, dynamic> layout) {
    int totalSeats = 0;

    layout.forEach((tierKey, tierValue) {
      (tierValue as Map<String, dynamic>).forEach((rowKey, row) {
        totalSeats += (row as List).length;
      });
    });

    return Card(
      color:AppColours.shineBlack,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Text(
          "Total Seats: $totalSeats",
          style: const TextStyle(color: AppColours.shineWhite, fontSize: 16),
        ),
      ),
    );
  }
}
