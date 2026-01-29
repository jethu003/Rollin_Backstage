
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rollin_backstage/presentation/blocs/theatre_layout/theatre_layout_bloc_bloc.dart';
import 'package:rollin_backstage/presentation/blocs/theatre_layout/theatre_layout_bloc_event.dart';
import 'package:rollin_backstage/presentation/blocs/theatre_layout/theatre_layout_bloc_state.dart';
import 'package:rollin_backstage/presentation/screens/bottom_navigator/bottom_navigator.dart';


class TheatreScreenLayoutBuilder extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TheatreLayoutBloc()..add(InitializeLayout(tiers)),
      child: BlocConsumer<TheatreLayoutBloc, TheatreLayoutState>(
        listener: (context, state) {
          if (state.isUploaded) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Layout uploaded successfully!')),
            );
            Navigator.push(context, MaterialPageRoute(builder: (_) => BottomNavigator()));
          }
          if (state.error != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Error: ${state.error}')),
            );
          }
        },
        builder: (context, state) {
          if (state.seatGrid.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          final bloc = context.read<TheatreLayoutBloc>();

         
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

          Widget buildSeat(int tierIndex, int row, int col, int globalRowIndex) {
            final type = state.seatGrid[tierIndex][row][col];
            return GestureDetector(
              onTap: () => bloc.add(ToggleSeat(tierIndex, row, col)),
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

          Widget buildColumnNumbers(int cols, List<int> colPartitions) {
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(width: 25),
                  ...List.generate(cols, (c) {
                    final parts = <Widget>[];
                    if (colPartitions.contains(c)) parts.add(const SizedBox(width: 30));
                    parts.add(Container(
                      width: 28,
                      height: 20,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      child: Center(
                        child: Text('${c + 1}',
                            style: const TextStyle(color: Colors.white70, fontSize: 10)),
                      ),
                    ));
                    return Row(mainAxisSize: MainAxisSize.min, children: parts);
                  }),
                ],
              ),
            );
          }

          Widget buildTierBlock(int tierIndex, Map<String, dynamic> tier) {
            final rows = (tier['rows'] as num).toInt();
            final cols = (tier['cols'] as num).toInt();
            final tierName = tier['tierName']?.toString() ?? 'Tier';
            final price = (tier['price'] is num)
                ? (tier['price'] as num).toDouble()
                : 0.0;
            final rowPartitions = List<int>.from(tier['rowPartitions'] ?? []);
            final colPartitions = List<int>.from(tier['colPartitions'] ?? []);

            int startingRowOffset = 0;
            for (var i = 0; i < tierIndex; i++) {
              startingRowOffset += (tiers[i]['rows'] as num).toInt();
            }

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text('$tierName - ₹$price',
                      style: const TextStyle(
                          color: Colors.amber,
                          fontSize: 16,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  buildColumnNumbers(cols, colPartitions),
                  const SizedBox(height: 8),
                  Column(
                    children: List.generate(rows, (r) {
                      final globalRowIndex = startingRowOffset + r;
                      final widgets = <Widget>[];
                      if (rowPartitions.contains(r)) {
                        widgets.add(const SizedBox(height: 20));
                      }
                      widgets.add(buildSeatRow(
                        tierIndex: tierIndex,
                        localRowIndex: r,
                        cols: cols,
                        globalRowIndex: globalRowIndex,
                        colPartitions: colPartitions,
                      ));
                      return Column(mainAxisSize: MainAxisSize.min, children: widgets);
                    }),
                  ),
                ],
              ),
            );
          }

          return Scaffold(
            backgroundColor: Colors.black,
            appBar: AppBar(
              title: Text(screenName),
              backgroundColor: Colors.black,
            ),
            body: Column(
              children: [
                Container(
                  height: 50,
                  margin: const EdgeInsets.symmetric(horizontal: 50, vertical: 10),
                  decoration: const BoxDecoration(
                      border: Border(top: BorderSide(color: Colors.white, width: 3))),
                  child: const Center(
                      child: Text('SCREEN',
                          style: TextStyle(color: Colors.white, fontSize: 16))),
                ),
                Expanded(
                  child: InteractiveViewer(
                    constrained: false,
                    boundaryMargin: const EdgeInsets.all(800),
                    minScale: 0.5,
                    maxScale: 2.0,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Column(
                        children: tiers
                            .asMap()
                            .entries
                            .map((entry) => buildTierBlock(entry.key, entry.value))
                            .toList(),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: ElevatedButton(
                    onPressed: state.isLoading
                        ? null
                        : () => bloc.add(UploadLayout(screenName, theatreId, tiers)),
                    child: state.isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Upload Layout'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
