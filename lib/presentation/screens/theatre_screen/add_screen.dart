import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class TheatreScreenLayoutBuilder extends StatefulWidget {
  final String screenName;
  final List<Map<String, dynamic>> tiers;
  final String theatreId;

  const TheatreScreenLayoutBuilder({
    super.key,
    required this.screenName,
    required this.tiers,
    required this.theatreId,
  });

  @override
  State<TheatreScreenLayoutBuilder> createState() =>
      _TheatreScreenLayoutBuilderState();
}

class _TheatreScreenLayoutBuilderState
    extends State<TheatreScreenLayoutBuilder> {
  /// 3D list: seatGrid[tierIndex][rowIndex][colIndex] = "empty" | "seat" | "disabled"
  late List<List<List<String>>> seatGrid;

  @override
  void initState() {
    super.initState();

    // Initialize each tier's grid with "empty" seats
    seatGrid = widget.tiers.map((tier) {
      final rows = (tier['rows'] as num).toInt();
      final cols = (tier['cols'] as num).toInt();
      return List.generate(rows, (_) => List.generate(cols, (_) => 'empty'));
    }).toList();
  }

  // Toggle cycle: empty -> seat -> disabled -> empty
  void toggleSeat(int tierIndex, int row, int col) {
    setState(() {
      final cur = seatGrid[tierIndex][row][col];
      seatGrid[tierIndex][row][col] = (cur == 'empty')
          ? 'seat'
          : (cur == 'seat')
              ? 'disabled'
              : 'empty';
    });
  }

  // Seat color mapping
  Color getSeatColor(String type) {
    switch (type) {
      case 'seat':
        return Colors.green;
      case 'disabled':
        return Colors.grey;
      default:
        return Colors.transparent;
    }
  }

  // Convert numeric row index to letters (0 -> A, 25 -> Z, 26 -> AA, etc.)
  String getRowLetter(int index) {
    String result = '';
    while (index >= 0) {
      result = String.fromCharCode(65 + (index % 26)) + result;
      index = (index ~/ 26) - 1;
    }
    return result;
  }

  String getSeatLabel(int globalRow, int col) =>
      '${getRowLetter(globalRow)}${col + 1}';

  // ---- UI helpers ----

  // Column number header (horizontally scrollable)
  Widget buildColumnNumbers(int cols, List<int> colPartitions) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(width: 25), // space for row letters on left
          ...List.generate(cols, (c) {
            final parts = <Widget>[];
            if (colPartitions.contains(c)) parts.add(const SizedBox(width: 30));
            parts.add(Container(
              width: 28,
              height: 20,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              child: Center(
                child: Text(
                  '${c + 1}',
                  style: const TextStyle(color: Colors.white70, fontSize: 10),
                ),
              ),
            ));
            return Row(mainAxisSize: MainAxisSize.min, children: parts);
          }),
        ],
      ),
    );
  }

  // Single seat widget
  Widget buildSeat(int tierIndex, int row, int col, int globalRowIndex) {
    final type = seatGrid[tierIndex][row][col];
    return GestureDetector(
      onTap: () => toggleSeat(tierIndex, row, col),
      child: Container(
        width: 28,
        height: 28,
        margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
        decoration: BoxDecoration(
          color: getSeatColor(type),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: Colors.white24, width: 1),
        ),
        child: Center(
          child: type == 'seat'
              ? Text(getSeatLabel(globalRowIndex, col),
                  style: const TextStyle(color: Colors.white, fontSize: 10))
              : null,
        ),
      ),
    );
  }

  // One row of seats (horizontally scrollable)
  Widget buildSeatRow(
      {required int tierIndex,
      required int localRowIndex,
      required int cols,
      required int globalRowIndex,
      required List<int> colPartitions}) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 25,
            child: Text(getRowLetter(globalRowIndex),
                style: const TextStyle(color: Colors.white)),
          ),
          const SizedBox(width: 8),
          ...List.generate(cols, (c) {
            final parts = <Widget>[];
            if (colPartitions.contains(c)) parts.add(const SizedBox(width: 30));
            parts.add(buildSeat(tierIndex, localRowIndex, c, globalRowIndex));
            return Row(mainAxisSize: MainAxisSize.min, children: parts);
          }),
        ],
      ),
    );
  }

  // Build an entire tier block (title, column headers, rows)
  Widget buildTierBlock(int tierIndex, Map<String, dynamic> tier) {
    final rows = (tier['rows'] as num).toInt();
    final cols = (tier['cols'] as num).toInt();
    final tierName = tier['tierName']?.toString() ?? 'Tier';
    final price = (tier['price'] is num) ? (tier['price'] as num).toDouble() : 0.0;
    final rowPartitions = List<int>.from(tier['rowPartitions'] ?? []);
    final colPartitions = List<int>.from(tier['colPartitions'] ?? []);

    // Compute global starting row index (so rows continue across tiers: A..Z, AA..)
    int startingRowOffset = 0;
    for (var i = 0; i < tierIndex; i++) {
      startingRowOffset += (widget.tiers[i]['rows'] as num).toInt();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Tier title
          Text(
            '$tierName - ₹$price',
            style: const TextStyle(
                color: Colors.amber, fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),

          // Column numbers (scrollable)
          buildColumnNumbers(cols, colPartitions),
          const SizedBox(height: 8),

          // Rows
          Column(
            children: List.generate(rows, (r) {
              final globalRowIndex = startingRowOffset + r;
              final widgets = <Widget>[];

              // insert vertical row partition gap if configured
              if (rowPartitions.contains(r)) {
                widgets.add(const SizedBox(height: 20));
              }

              // the actual seat row (scrollable horizontally)
              widgets.add(buildSeatRow(
                tierIndex: tierIndex,
                localRowIndex: r,
                cols: cols,
                globalRowIndex: globalRowIndex,
                colPartitions: colPartitions,
              ));

              // combine possible vertical gap + the row widget
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: widgets,
              );
            }),
          ),
        ],
      ),
    );
  }

  // ---- Upload layout to Firestore ----
  Future<void> uploadLayout() async {
    final layoutMap = seatGrid.asMap().map((tierIndex, tier) {
      return MapEntry(
        'tier_$tierIndex',
        tier.asMap().map((rowIndex, row) => MapEntry('row_$rowIndex', row)),
      );
    });

    final screenData = {
      'screenId': widget.screenName,
      'screenName': widget.screenName,
      'tiers': widget.tiers,
      'layout': layoutMap,
      'createdAt': DateTime.now(),
    };

    await FirebaseFirestore.instance
        .collection('userprofile')
        .doc(widget.theatreId)
        .update({'screens': FieldValue.arrayUnion([screenData])});

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Layout uploaded successfully!')));
    }
  }

  // ---- Build ----
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar:
          AppBar(title: Text(widget.screenName), backgroundColor: Colors.black),
      body: Column(
        children: [
          // SCREEN indicator
          Container(
            height: 50,
            margin: const EdgeInsets.symmetric(horizontal: 50, vertical: 10),
            decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: Colors.white, width: 3))),
            child: const Center(
                child: Text('SCREEN',
                    style: TextStyle(color: Colors.white, fontSize: 16))),
          ),

          // Interactive viewer (zoom + pan) around entire layout
          Expanded(
            child: InteractiveViewer(
              constrained: false,
              boundaryMargin: const EdgeInsets.all(800),
              minScale: 0.5,
              maxScale: 2.0,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Column(
                  children: [
                    ...widget.tiers.asMap().entries.map((entry) {
                      return buildTierBlock(entry.key, entry.value);
                    }).toList(),
                  ],
                ),
              ),
            ),
          ),

          // Upload button
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton(
              onPressed: uploadLayout,
              child: const Text('Upload Layout'),
            ),
          ),
        ],
      ),
    );
  }
}
