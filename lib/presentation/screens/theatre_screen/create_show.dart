import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:rollin_backstage/presentation/resourses/app_colours.dart';
import 'package:rollin_backstage/presentation/screens/theatre_screen/theatre_screens.dart';
import 'package:rollin_backstage/presentation/widgets/flushbar.dart';
import '../../widgets/custom_button.dart';

class CreateShowScreen extends StatefulWidget {
  final Map<String, dynamic> screen;
  final String theatreId;

  const CreateShowScreen({
    super.key,
    required this.theatreId,
    required this.screen,
  });

  @override
  State<CreateShowScreen> createState() => _CreateShowScreenState();
}

class _CreateShowScreenState extends State<CreateShowScreen> {
  final _formKey = GlobalKey<FormState>();
  Map<String, List<String>> _dateTimings = {};
  String? _selectedMovieDocId;
  Map<String, dynamic>? _selectedMovieData;
  bool _isLoading = false;

  static const Color shineBlack = Color.fromARGB(255, 255, 250, 240);
  static const Color primaryColor = Color.fromARGB(255, 186, 142, 35);

  // Pick Date
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
      initialDate: DateTime.now(),
    );

    if (picked != null) {
      final formatted = DateFormat('yyyy-MM-dd').format(picked);
      setState(() {
        _dateTimings.putIfAbsent(formatted, () => []);
      });
    }
  }

  // Pick Time
  Future<void> _pickTime(String date) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (picked != null) {
      final formatted = picked.format(context);
      setState(() {
        _dateTimings[date]!.add(formatted);
      });
    }
  }

  void _removeDate(String date) => setState(() => _dateTimings.remove(date));
  void _removeTime(String date, String time) =>
      setState(() => _dateTimings[date]!.remove(time));

  // Submit Show
  Future<void> _submit() async {
    if (_selectedMovieDocId == null) {
      showFlushBar(context, 'Please select a movie', backgroundColor: Colors.red);
      return;
    }
    if (_dateTimings.isEmpty) {
      showFlushBar(context, 'Please add at least one date & time', backgroundColor: Colors.red);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final selectedMovieDoc = await FirebaseFirestore.instance
          .collection('now_playing')
          .doc(_selectedMovieDocId)
          .get();
      final movieData = selectedMovieDoc.data() ?? {};

      final layoutCopy = Map<String, dynamic>.from(widget.screen['layout'] ?? {});
      final tiersCopy = List<Map<String, dynamic>>.from(
        (widget.screen['tiers'] ?? []).map((t) => Map<String, dynamic>.from(t)),
      );

      final datesList = _dateTimings.entries.map((entry) {
        final date = entry.key;
        final timings = entry.value.map((time) {
          final timingLayout = Map<String, dynamic>.from(layoutCopy);
          timingLayout.forEach((tierKey, tierMap) {
            timingLayout[tierKey] = Map<String, dynamic>.from(tierMap as Map<String, dynamic>);
          });

          return {'time': time, 'layout': timingLayout};
        }).toList();

        return {'date': date, 'timings': timings};
      }).toList();

      final showData = {
        'theatreId': widget.theatreId,
        'screenId': widget.screen['screenId'],
        'screenName': widget.screen['screenName'],
        'tiers': tiersCopy,
        'movieDocId': _selectedMovieDocId,
        'movieId': movieData['id'],
        'movieTitle': movieData['title'],
        'posterUrl': movieData['posterUrl'],
        'dates': datesList,
        'status': 'active',
        'createdAt': FieldValue.serverTimestamp(),
      };

      await FirebaseFirestore.instance.collection('shows').add(showData);

      if (!mounted) return;

      // Show success flushbar
      showFlushBar(context, "Show created successfully!", backgroundColor: primaryColor);

      // Wait a short time then navigate
      await Future.delayed(const Duration(milliseconds: 700));
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => TheatreScreensPage(),
          ),
        );
      }

    } catch (e) {
      if (mounted) {
        showFlushBar(context, 'Error: $e', backgroundColor: Colors.red);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: shineBlack,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: shineBlack,
        title: const Text('Create Show'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    const Text(
                      'Select Now Playing Movie',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),

                    // Movie Dropdown
                    StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('now_playing')
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return const Center(child: CircularProgressIndicator());
                        }

                        final movies = snapshot.data!.docs;
                        return DropdownButtonFormField<String>(
                          dropdownColor: shineBlack,
                          isExpanded: true,
                          value: _selectedMovieDocId,
                          hint: const Text('Choose a movie'),
                          items: movies.map((doc) {
                            final data = doc.data() as Map<String, dynamic>;
                            return DropdownMenuItem<String>(
                              value: doc.id,
                              child: Row(
                                children: [
                                  if (data['posterUrl'] != null)
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(4),
                                      child: Image.network(
                                        data['posterUrl'],
                                        width: 40,
                                        height: 60,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      data['title'] ?? 'Unknown Movie',
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            setState(() {
                              _selectedMovieDocId = val;
                              _selectedMovieData = movies
                                  .firstWhere((d) => d.id == val)
                                  .data() as Map<String, dynamic>;
                            });
                          },
                          validator: (val) => val == null ? 'Select a movie' : null,
                        );
                      },
                    ),

                    const SizedBox(height: 12),

                    if (_selectedMovieData != null) ...[
                      const SizedBox(height: 10),
                      Card(
                        elevation: 2,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Image.network(
                                _selectedMovieData!['posterUrl'],
                                width: 80,
                                height: 120,
                                fit: BoxFit.cover,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _selectedMovieData!['title'] ?? '',
                                      style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      _selectedMovieData!['overview'] ??
                                          'No description available.',
                                      maxLines: 4,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 24),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Show Dates & Timings',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        CustomButton(
                          buttonText: 'Add Date',
                          onPressed: _pickDate,
                          buttonColor: primaryColor,
                          textColor: Colors.white,
                          padding: EdgeInsets.zero,
                          buttonSize: const Size(130, 45),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    if (_dateTimings.isEmpty)
                      const Text('No dates added yet'),

                    for (var entry in _dateTimings.entries)
                      Card(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(entry.key,
                                      style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500)),
                                  IconButton(
                                    icon: const Icon(Icons.delete,
                                        color: Colors.red),
                                    onPressed: () => _removeDate(entry.key),
                                  ),
                                ],
                              ),
                              Wrap(
                                spacing: 8,
                                children: [
                                  for (var t in entry.value)
                                    Chip(
                                      label: Text(t),
                                      onDeleted: () =>
                                          _removeTime(entry.key, t),
                                    ),
                                  ActionChip(
                                    avatar:
                                        const Icon(Icons.add, size: 18),
                                    label: const Text('Add Time'),
                                    onPressed: () => _pickTime(entry.key),
                                  ),
                                ],
                              )
                            ],
                          ),
                        ),
                      ),

                    const SizedBox(height: 24),

                    CustomButton(
                      buttonText: 'Create Show',
                      onPressed: _submit,
                      buttonColor: primaryColor,
                      textColor: Colors.white,
                      padding: EdgeInsets.zero,
                      buttonSize: const Size(double.infinity, 55),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
