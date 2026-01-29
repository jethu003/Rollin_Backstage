import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

import 'package:rollin_backstage/data/data_sources/revenu_resource_datasource.dart';
import 'package:rollin_backstage/data/repositories/revenu_repository.dart';
import 'package:rollin_backstage/domain/usecases/get_revenue.dart';
import 'package:rollin_backstage/presentation/blocs/revenue/revenue_bloc_bloc.dart';
import 'package:rollin_backstage/presentation/blocs/revenue/revenue_bloc_event.dart';
import 'package:rollin_backstage/presentation/blocs/revenue/revenue_bloc_state.dart';
import 'package:rollin_backstage/presentation/resourses/app_colours.dart';

class RevenueDashboardScreen extends StatefulWidget {
  const RevenueDashboardScreen({super.key});

  @override
  State<RevenueDashboardScreen> createState() =>
      _RevenueDashboardScreenState();
}

class _RevenueDashboardScreenState extends State<RevenueDashboardScreen> {
  final Color gold = const Color(0xFFBA8E23);
  final Color card = const Color(0xFF1B1C1D);

  String selectedMovie = 'All';

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Not logged in')),
      );
    }

    final theatreId = user.uid;

    return BlocProvider(
      create: (_) => RevenueBloc(
        getRevenueDashboard: GetRevenueDashboard(
          RevenueRepositoryImpl(
            remoteDataSource:
                RevenueRemoteDataSourceImpl(firestore: FirebaseFirestore.instance),
          ),
        ),
      )..add(LoadRevenue(theatreId)),
      child: Scaffold(
        backgroundColor: AppColours.shineBlack,
        appBar: AppBar(
          backgroundColor: AppColours.shineBlack,
          title: const Text('Revenue Dashboard'),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () {
                context.read<RevenueBloc>().add(RefreshRevenue(theatreId));
              },
            ),
          ],
        ),
        body: BlocBuilder<RevenueBloc, RevenueState>(
          builder: (context, state) {
            if (state is RevenueLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is RevenueError) {
              return Center(
                child: Text(state.message,
                    style: const TextStyle(color: Colors.white)),
              );
            }

            if (state is RevenueLoaded) {
              final d = state.dashboard;

              
              final List<dynamic> allBookings = d.bookingRows;

              
              final List<String> movies = allBookings
                  .map<String>((b) => b.movie as String)
                  .toSet()
                  .toList();

              
              final List<dynamic> filteredBookings =
                  selectedMovie == 'All'
                      ? allBookings
                      : allBookings
                          .where((b) => b.movie == selectedMovie)
                          .toList();

              final double occupancy =
                  _calculateOccupancy(filteredBookings);
              final String peakTime =
                  _getPeakShowTime(filteredBookings);
              // final String topMovie =
              //     _getTopMovie(filteredBookings);

              return SingleChildScrollView(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    _buildTopSummary(
                        d.todayRevenue, d.weekRevenue, d.monthRevenue),
                    const SizedBox(height: 16),

                    ///  EXTRA ANALYTICS
                    Row(
                      children: [
                        Expanded(
                          child: _summaryCard(
                              'Occupancy',
                              '${occupancy.toStringAsFixed(0)}%'),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _summaryCard('Peak Time', peakTime),
                        ),
                        const SizedBox(width: 12),
                        
                      ],
                    ),

                    const SizedBox(height: 18),

                    ///  FILTER DROPDOWN
                    DropdownButtonFormField<String>(
                      value: selectedMovie,
                      dropdownColor: AppColours.shineBlack,
                      decoration: const InputDecoration(
                        labelText: 'Filter by Movie',
                        labelStyle:
                            TextStyle(color: AppColours.shineWhite),
                      ),
                      items: <String>['All', ...movies]
                          .map<DropdownMenuItem<String>>(
                              (String m) {
                        return DropdownMenuItem<String>(
                          value: m,
                          child: Text(
                            m,
                            style:
                                const TextStyle(color: AppColours.shineWhite),
                          ),
                        );
                      }).toList(),
                      onChanged: (String? v) {
                        setState(() {
                          selectedMovie = v!;
                        });
                      },
                    ),

                    const SizedBox(height: 18),
                    _buildChartsRow(d.screenRevenue),
                    const SizedBox(height: 18),
                    _buildBookingsTable(filteredBookings),
                    const SizedBox(height: 40),
                  ],
                ),
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  // ------------------ TOP SUMMARY ------------------

  Widget _buildTopSummary(int today, int week, int month) {
    return Row(
      children: [
        Expanded(child: _moneyCard('Today', today)),
        const SizedBox(width: 12),
        Expanded(child: _moneyCard('This Week', week)),
        const SizedBox(width: 12),
        Expanded(child: _moneyCard('This Month', month)),
      ],
    );
  }

  Widget _moneyCard(String title, int amount) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration:
          BoxDecoration(color: card, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 6),
          Text(
            '₹${_formatCurrency(amount)}',
            style: TextStyle(
                color: gold, fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _summaryCard(String title, String value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration:
          BoxDecoration(color: card, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 6),
          Text(value,
              style: TextStyle(
                  color: gold, fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  // ------------------ CHART ------------------

  Widget _buildChartsRow(Map<String, int> screenRevenue) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration:
          BoxDecoration(color: card, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Revenue by Screen',
              style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 12),
          SizedBox(height: 220, child: _screenPieChart(screenRevenue)),
        ],
      ),
    );
  }

  Widget _screenPieChart(Map<String, int> screenRevenue) {
    final entries = screenRevenue.entries.toList();

    if (entries.isEmpty) {
      return const Center(
          child: Text('No data', style: TextStyle(color: Colors.white54)));
    }

    final int total =
        entries.fold<int>(0, (sum, e) => sum + e.value);

    return PieChart(
      PieChartData(
        sections: entries.map((e) {
          final double percent =
              total == 0 ? 0 : (e.value / total) * 100;
          return PieChartSectionData(
            value: e.value.toDouble(),
            title: '${e.key}\n${percent.toStringAsFixed(0)}%',
            titleStyle: const TextStyle(color: Colors.white, fontSize: 11),
            radius: 55,
          );
        }).toList(),
      ),
    );
  }

  // ------------------ BOOKINGS TABLE ------------------

 Widget _buildBookingsTable(List<dynamic> bookingRows) {
  if (bookingRows.isEmpty) {
    return const Text(
      'No bookings',
      style: TextStyle(color: Colors.white70),
    );
  }

  return Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: card,
      borderRadius: BorderRadius.circular(12),
    ),
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowColor: MaterialStateProperty.all(
          Colors.black.withOpacity(0.3),
        ),
        dividerThickness: 0.5,
        columns: const [
          DataColumn(
            label: Text('Date',
                style: TextStyle(color: Colors.white)),
          ),
          DataColumn(
            label: Text('Time',
                style: TextStyle(color: Colors.white)),
          ),
          DataColumn(
            label: Text('Movie',
                style: TextStyle(color: Colors.white)),
          ),
          DataColumn(
            label: Text('Screen',
                style: TextStyle(color: Colors.white)),
          ),
          DataColumn(
            label: Text('Seats',
                style: TextStyle(color: Colors.white)),
          ),
          DataColumn(
            label: Text('Revenue',
                style: TextStyle(color: Colors.white)),
          ),
        ],
        rows: bookingRows.map((b) {
          return DataRow(
            cells: [
              DataCell(Text(
                _formatBookingDate(b.date),
                style: const TextStyle(color: Colors.white70),
              )),
              DataCell(Text(
                b.time,
                style: const TextStyle(color: Colors.white70),
              )),
              DataCell(Text(
                b.movie,
                style: const TextStyle(color: Colors.white70),
              )),
              DataCell(Text(
                b.screen,
                style: const TextStyle(color: Colors.white70),
              )),
              DataCell(Text(
                '${b.seats}',
                style: const TextStyle(color: Colors.white70),
              )),
              DataCell(Text(
                '₹${_formatCurrency(b.revenue)}',
                style: TextStyle(
                  color: gold,
                  fontWeight: FontWeight.bold,
                ),
              )),
            ],
          );
        }).toList(),
      ),
    ),
  );
}


  // ------------------ ANALYTICS ------------------

  double _calculateOccupancy(List<dynamic> bookings) {
    const int seatsPerShow = 100;
    int bookedSeats = 0;

    for (var b in bookings) {
      bookedSeats += (b.seats as int);
    }

    final int capacity = bookings.length * seatsPerShow;
    if (capacity == 0) return 0;

    return (bookedSeats / capacity) * 100;
  }

  String _getPeakShowTime(List<dynamic> bookings) {
    final Map<String, int> seatsByTime = {};

    for (var b in bookings) {
      seatsByTime[b.time] =
          (seatsByTime[b.time] ?? 0) + (b.seats as int);
    }

    if (seatsByTime.isEmpty) return 'N/A';

    return seatsByTime.entries
        .reduce((a, b) => a.value > b.value ? a : b)
        .key;
  }

  // String _getTopMovie(List<dynamic> bookings) {
  //   final Map<String, int> revenueByMovie = {};

  //   for (var b in bookings) {
  //     revenueByMovie[b.movie] =
  //         (revenueByMovie[b.movie] ?? 0) + (b.revenue as int);
  //   }

  //   if (revenueByMovie.isEmpty) return 'N/A';

  //   return revenueByMovie.entries
  //       .reduce((a, b) => a.value > b.value ? a : b)
  //       .key;
  // }

 

  String _formatCurrency(int amount) =>
      NumberFormat.decimalPattern().format(amount);

  String _formatBookingDate(String date) {
    try {
      return DateFormat('dd MMM yyyy').format(DateTime.parse(date));
    } catch (_) {
      return date;
    }
  }
}
