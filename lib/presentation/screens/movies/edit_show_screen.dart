import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:rollin_backstage/presentation/resourses/app_colours.dart';
import 'package:rollin_backstage/presentation/screens/movies/movies.dart';

class EditShowScreen extends StatefulWidget {
  final QueryDocumentSnapshot showDoc;

  const EditShowScreen({super.key, required this.showDoc});

  @override
  State<EditShowScreen> createState() => _EditShowScreenState();
}

class _EditShowScreenState extends State<EditShowScreen> {
  late Map<String, dynamic> showData;
  late TextEditingController dateController;
  late TextEditingController timeController;
  late List<Map<String, dynamic>> tiers;

  @override
  void initState() {
    super.initState();

    
    showData = widget.showDoc.data() as Map<String, dynamic>? ?? {};

    // Initialize tiers safely
    tiers = List<Map<String, dynamic>>.from(showData['tiers'] ?? []);

    // Initialize controllers with existing data or defaults
    dateController = TextEditingController(
        text: showData['date'] ??
            DateFormat("yyyy-MM-dd").format(DateTime.now()));
    timeController = TextEditingController(
        text:
            showData['time'] ?? DateFormat("hh:mm a").format(DateTime.now()));
  }

  @override
  void dispose() {
    dateController.dispose();
    timeController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    DateTime initialDate = DateTime.tryParse(dateController.text) ?? DateTime.now();
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      dateController.text = DateFormat("yyyy-MM-dd").format(picked);
    }
  }

  Future<void> _pickTime() async {
    TimeOfDay initialTime = TimeOfDay.now();
    try {
      final parsed = DateFormat("hh:mm a").parse(timeController.text);
      initialTime = TimeOfDay(hour: parsed.hour, minute: parsed.minute);
    } catch (_) {}
    TimeOfDay? picked =
        await showTimePicker(context: context, initialTime: initialTime);
    if (picked != null) {
      final now = DateTime.now();
      DateTime dt =
          DateTime(now.year, now.month, now.day, picked.hour, picked.minute);
      timeController.text = DateFormat("hh:mm a").format(dt);
    }
  }

  void _updateTierPrice(int index, String value) {
    setState(() {
      tiers[index]['price'] = double.tryParse(value) ?? tiers[index]['price'] ?? 0;
    });
  }

  Future<void> _saveShow() async {
    try {
      await FirebaseFirestore.instance
          .collection('shows')
          .doc(widget.showDoc.id)
          .update({
        'date': dateController.text,
        'time': timeController.text,
        'tiers': tiers,
      });

      // Update local showData to send back
      showData['date'] = dateController.text;
      showData['time'] = timeController.text;
      showData['tiers'] = tiers;

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Show updated successfully!")),
        );

       Navigator.push(context,MaterialPageRoute(builder: (_) => TheatreMovies() ));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to update show: $e")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final posterUrl = showData['posterUrl'] ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Show"),
        backgroundColor: AppColours.shineBlack,
      ),
      backgroundColor: AppColours.shineBlack,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          /// POSTER
          if (posterUrl.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                posterUrl,
                height: 220,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  height: 220,
                  color: Colors.grey.shade800,
                  child: const Icon(Icons.image_not_supported,
                      color: Colors.white70, size: 50),
                ),
              ),
            ),
          const SizedBox(height: 20),

       
          _sectionTitle("Date"),
          TextField(
            controller: dateController,
            readOnly: true,
            style: const TextStyle(color: AppColours.shineWhite),
            decoration: InputDecoration(
              suffixIcon: IconButton(
                icon: const Icon(Icons.calendar_today, color: Colors.orange),
                onPressed: _pickDate,
              ),
              filled: true,
              fillColor: AppColours.shineBlack,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 16),

        
          _sectionTitle("Time"),
          TextField(
            controller: timeController,
            readOnly: true,
            style: const TextStyle(color: AppColours.shineWhite),
            decoration: InputDecoration(
              suffixIcon: IconButton(
                icon: const Icon(Icons.access_time, color: Colors.orange),
                onPressed: _pickTime,
              ),
              filled: true,
              fillColor: AppColours.shineBlack,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 20),

         
          _sectionTitle("Seat Pricing"),
          ...tiers.asMap().entries.map(
            (entry) {
              int index = entry.key;
              Map<String, dynamic> tier = entry.value;
              TextEditingController priceController = TextEditingController(
                  text: tier['price']?.toString() ?? "0");

              return Card(
                color: AppColours.shineBlack,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tier['tierName'].toString().toUpperCase(),
                        style: const TextStyle(
                          color: AppColours.shineWhite,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              "${tier['rows']} Rows • ${tier['cols']} Seats",
                              style:
                                  const TextStyle(color: AppColours.shineWhite),
                            ),
                          ),
                          SizedBox(
                            width: 80,
                            child: TextField(
                              controller: priceController,
                              keyboardType: TextInputType.number,
                              style: const TextStyle(color: Colors.orange),
                              decoration: InputDecoration(
                                labelText: "₹",
                                labelStyle: const TextStyle(color: Colors.orange),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 10),
                              ),
                              onChanged: (value) => _updateTierPrice(index, value),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 20),

          
          ElevatedButton(
            onPressed: _saveShow,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColours.primaryColor,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              "Update Show",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          color: AppColours.shineWhite,
          fontWeight: FontWeight.bold,
          fontSize: 17,
        ),
      ),
    );
  }
}
