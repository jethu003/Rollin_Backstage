import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class Profile extends StatelessWidget {
  const Profile({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: TextButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const UserBookingScreen (theatreId: 'JijcgSAOewf8ehpIUmjpWNn9QQi2',)),
            );
          },
          child: const Text('Go to Theatre'),
        ),
      ),
    );
  }
}


class SeatWidget extends StatefulWidget {
  final int seatNumber;
  const SeatWidget({super.key, required this.seatNumber});

  @override
  State<SeatWidget> createState() => _SeatWidgetState();
}

class _SeatWidgetState extends State<SeatWidget> {
  bool selected = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() {
          selected = !selected;
        });
      },
      child: Container(
        width: 28,
        height: 28,
        margin: const EdgeInsets.symmetric(horizontal: 3),
        decoration: BoxDecoration(
          color: selected ? Colors.amber : Colors.grey[800],
          borderRadius: BorderRadius.circular(6),
        ),
        child: Center(
          child: Text(
            widget.seatNumber.toString(),
            style: const TextStyle(color: Colors.white, fontSize: 11),
          ),
        ),
      ),
    );
  }
}






class UserBookingScreen extends StatefulWidget {
  final String theatreId;
  final int screenIndex;

  const UserBookingScreen({super.key, required this.theatreId, this.screenIndex = 0});

  @override
  State<UserBookingScreen> createState() => _UserBookingScreenState();
}

class _UserBookingScreenState extends State<UserBookingScreen> {
  /// Temporarily selected seats by THIS user: {tierIndex: Set of seat positions}
  Map<int, Set<String>> tempSelectedSeats = {};

  /// Timer map to unblock seats after 1 min
  Map<String, Timer> seatTimers = {};

  @override
  void dispose() {
    // Cancel all timers when leaving the screen
    seatTimers.forEach((_, t) => t.cancel());
    super.dispose();
  }

  /// Converts row + col to a unique string key
  String seatKey(int row, int col) => '${row}_$col';

  /// Handle seat tap
  void onSeatTap(int tierIndex, int row, int col, Map<String, dynamic> layout) {
    final key = seatKey(row, col);

    final seatType = layout['tier_$tierIndex']['row_$row'][col];
    if (seatType == 'booked' || seatType == 'blocked') return; // cannot select

    setState(() {
      tempSelectedSeats.putIfAbsent(tierIndex, () => {});
      if (tempSelectedSeats[tierIndex]!.contains(key)) {
        // deselect
        tempSelectedSeats[tierIndex]!.remove(key);
        seatTimers[key]?.cancel();
        seatTimers.remove(key);
      } else {
        // select and mark temporarily blocked
        tempSelectedSeats[tierIndex]!.add(key);

        layout['tier_$tierIndex']['row_$row'][col] = 'blocked';
        // Update Firestore for temporary block
        FirebaseFirestore.instance
            .collection('userprofile')
            .doc(widget.theatreId)
            .update({'screens': FieldValue.arrayUnion([layout])});

        // unblock after 1 minute if not booked
        seatTimers[key] = Timer(const Duration(minutes: 1), () {
          layout['tier_$tierIndex']['row_$row'][col] = 'empty';
          tempSelectedSeats[tierIndex]?.remove(key);
          FirebaseFirestore.instance
              .collection('userprofile')
              .doc(widget.theatreId)
              .update({'screens': FieldValue.arrayUnion([layout])});
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Book Seats")),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('userprofile')
            .doc(widget.theatreId)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          final doc = snapshot.data!;
          final screens = doc['screens'];
          final screenData = screens[widget.screenIndex];
          final layout = Map<String, dynamic>.from(screenData['layout']);
          final tiers = List<Map<String, dynamic>>.from(screenData['tiers']);

          return SingleChildScrollView(
            child: Column(
              children: List.generate(tiers.length, (t) {
                final tier = tiers[t];
                final rows = tier['rows'];
                final cols = tier['cols'];
                final tierName = tier['tierName'];
                final price = tier['price'];

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Column(
                    children: [
                      Text("$tierName - ₹$price",
                          style: const TextStyle(
                              color: Colors.amber, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 5),
                      Column(
                        children: List.generate(rows, (r) {
                          return SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: List.generate(cols, (c) {
                                final seatType = layout['tier_$t']['row_$r'][c];
                                Color color;
                                switch (seatType) {
                                  case 'booked':
                                    color = Colors.red;
                                    break;
                                  case 'blocked':
                                    color = Colors.red.shade400;
                                    break;
                                  default:
                                    color = tempSelectedSeats[t]?.contains('${r}_$c')
                                        ?? false
                                        ? Colors.blue
                                        : Colors.grey.shade800;
                                }
                                return GestureDetector(
                                  onTap: () => onSeatTap(t, r, c, layout),
                                  child: Container(
                                    width: 28,
                                    height: 28,
                                    margin: const EdgeInsets.all(3),
                                    decoration: BoxDecoration(
                                      color: color,
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(color: Colors.white24),
                                    ),
                                    child: Center(
                                        child: Text(
                                      '${r + 1}-${c + 1}',
                                      style: const TextStyle(
                                          color: Colors.white, fontSize: 10),
                                    )),
                                  ),
                                );
                              }),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                );
              }),
            ),
          );
        },
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(12.0),
        child: ElevatedButton(
          onPressed: () async {
            // Confirm booking: mark all tempSelectedSeats as booked
            final doc = await FirebaseFirestore.instance
                .collection('userprofile')
                .doc(widget.theatreId)
                .get();
            final screens = doc['screens'];
            final screenData = screens[widget.screenIndex];
            final layout = Map<String, dynamic>.from(screenData['layout']);

            tempSelectedSeats.forEach((tierIndex, seats) {
              for (var key in seats) {
                final parts = key.split('_');
                final r = int.parse(parts[0]);
                final c = int.parse(parts[1]);
                layout['tier_$tierIndex']['row_$r'][c] = 'booked';
              }
            });

            await FirebaseFirestore.instance
                .collection('userprofile')
                .doc(widget.theatreId)
                .update({
              'screens': FieldValue.arrayUnion([layout])
            });

            setState(() {
              tempSelectedSeats.clear();
            });

            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Seats booked successfully!")));
          },
          child: const Text("Confirm Booking"),
        ),
      ),
    );
  }
}

