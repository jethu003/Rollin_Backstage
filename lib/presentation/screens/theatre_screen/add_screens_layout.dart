import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:rollin_backstage/presentation/resourses/app_colours.dart';
import 'package:rollin_backstage/presentation/screens/theatre_screen/add_screen.dart';
import 'package:rollin_backstage/presentation/widgets/custom_button.dart';
import 'package:rollin_backstage/presentation/widgets/textform_field.dart';

class AddScreenAndLayoutPage extends StatefulWidget {
  const AddScreenAndLayoutPage({super.key});

  @override
  State<AddScreenAndLayoutPage> createState() => _AddScreenAndLayoutPageState();
}

class _AddScreenAndLayoutPageState extends State<AddScreenAndLayoutPage> {
  final TextEditingController _screenNameController = TextEditingController();

  final user = FirebaseAuth.instance.currentUser;


  final List<TextEditingController> _tierNameControllers = [];
  final List<TextEditingController> _tierPriceControllers = [];
  final List<TextEditingController> _tierRowControllers = [];
  final List<TextEditingController> _tierColumnControllers = [];
  final List<TextEditingController> _tierRowPartitionControllers = [];
  final List<TextEditingController> _tierColPartitionControllers = [];

  int _numOfTiers = 1;

  @override
  void initState() {
    super.initState();
    _updateTierControllers(); 
  }

  void _updateTierControllers() {
    void ensureLength(List<TextEditingController> list) {
      while (list.length < _numOfTiers) {
        list.add(TextEditingController());
      }
      while (list.length > _numOfTiers) {
        list.removeLast();
      }
    }

    ensureLength(_tierNameControllers);
    ensureLength(_tierPriceControllers);
    ensureLength(_tierRowControllers);
    ensureLength(_tierColumnControllers);
    ensureLength(_tierRowPartitionControllers);
    ensureLength(_tierColPartitionControllers);
  }

  @override
  void dispose() {
    _screenNameController.dispose();
    for (var controller in [
      ..._tierNameControllers,
      ..._tierPriceControllers,
      ..._tierRowControllers,
      ..._tierColumnControllers,
      ..._tierRowPartitionControllers,
      ..._tierColPartitionControllers,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColours.shineBlack,
        automaticallyImplyLeading: false,
      ),
      backgroundColor: AppColours.shineBlack,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Screen Details",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            CommonTextField(
              controller: _screenNameController,
              hintText: "Screen Name",
              onTextChanged: (val) {},
              icon: const Icon(Icons.movie),
            ),
            const SizedBox(height: 16),

            
            Row(
              children: [
                const Text("Number of Tiers: "),
                const SizedBox(width: 8),
                SizedBox(
                  width: 100,
                  child: TextField(
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      hintText: "Enter",
                      border: OutlineInputBorder(),
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    ),
                    onChanged: (val) {
                      int? value = int.tryParse(val);
                      setState(() {
                        if (value != null && value > 0) {
                          _numOfTiers = value > 10 ? 10 : value;
                        } else {
                          _numOfTiers = 1;
                        }
                        _updateTierControllers();
                      });
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Text("($_numOfTiers tiers)"),
              ],
            ),
            const SizedBox(height: 16),

            
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _numOfTiers,
              itemBuilder: (context, index) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Tier ${index + 1}",
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),

                    CommonTextField(
                      controller: _tierNameControllers[index],
                      hintText: "Tier Name",
                      onTextChanged: (val) {},
                      icon: const Icon(Icons.category),
                    ),
                    const SizedBox(height: 8),

                    CommonTextField(
                      controller: _tierPriceControllers[index],
                      hintText: "Price",
                      onTextChanged: (val) {},
                      icon: const Icon(Icons.attach_money),
                    ),
                    const SizedBox(height: 8),

                    CommonTextField(
                      controller: _tierRowControllers[index],
                      hintText: "Number of Rows",
                      onTextChanged: (val) {},
                      icon: const Icon(Icons.grid_view),
                    ),
                    const SizedBox(height: 8),

                    CommonTextField(
                      controller: _tierColumnControllers[index],
                      hintText: "Number of Columns",
                      onTextChanged: (val) {},
                      icon: const Icon(Icons.view_column),
                    ),
                    const SizedBox(height: 8),

                    CommonTextField(
                      controller: _tierRowPartitionControllers[index],
                      hintText:
                          "Row Partitions (comma separated, e.g. 5,10)",
                      onTextChanged: (val) {},
                      icon: const Icon(Icons.horizontal_rule),
                    ),
                    const SizedBox(height: 8),

                    CommonTextField(
                      controller: _tierColPartitionControllers[index],
                      hintText:
                          "Column Partitions (comma separated, e.g. 3,8)",
                      onTextChanged: (val) {},
                      icon: const Icon(Icons.vertical_distribute),
                    ),
                    const SizedBox(height: 16),
                  ],
                );
              },
            ),

            Center(
              child: CustomButton(
                buttonText: "Build Layout",
                buttonColor: AppColours.primaryColor,
                textColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                // onPressed: () {
                //   List<Map<String, dynamic>> tiersData = [];
                //   for (int i = 0; i < _numOfTiers; i++) {
                //     tiersData.add({
                //       "tierName": _tierNameControllers[i].text,
                //       "price":
                //           double.tryParse(_tierPriceControllers[i].text) ?? 0.0,
                //       "rows": int.tryParse(_tierRowControllers[i].text) ?? 5,
                //       "cols": int.tryParse(_tierColumnControllers[i].text) ?? 8,
                //       "rowPartitions":
                //           _parsePartitions(_tierRowPartitionControllers[i].text),
                //       "colPartitions":
                //           _parsePartitions(_tierColPartitionControllers[i].text),
                //     });
                //   }

                  

                //   Navigator.push(
                //     context,
                //     MaterialPageRoute(
                //       builder: (_) => TheatreScreenLayoutBuilder(
                //         screenName: _screenNameController.text,
                         
                //         tiers: tiersData, theatreId: user!.uid,
                //       ),
                //     ),
                //   );
                // },
                onPressed: () {
  List<Map<String, dynamic>> tiersData = [];

  for (int i = 0; i < _numOfTiers; i++) {
    String name = _tierNameControllers[i].text.trim();
    String rows = _tierRowControllers[i].text.trim();
    String cols = _tierColumnControllers[i].text.trim();

    
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Tier ${i + 1}: Please enter Tier Name")),
      );
      return;
    }

    if (rows.isEmpty || int.tryParse(rows) == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Tier ${i + 1}: Please enter valid Rows")),
      );
      return;
    }

    if (cols.isEmpty || int.tryParse(cols) == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Tier ${i + 1}: Please enter valid Columns")),
      );
      return;
    }

    
    tiersData.add({
      "tierName": name,
      "price": double.tryParse(_tierPriceControllers[i].text) ?? 0.0,
      "rows": int.parse(rows),
      "cols": int.parse(cols),
      "rowPartitions": _parsePartitions(
          _tierRowPartitionControllers[i].text),
      "colPartitions": _parsePartitions(
          _tierColPartitionControllers[i].text),
    });
  }

  // MOVE TO NEXT PAGE
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => TheatreScreenLayoutBuilder(
        screenName: _screenNameController.text,
        tiers: tiersData,
        theatreId: user!.uid,
      ),
    ),
  );
},

              ),
            ),
          ],
        ),
      ),
    );
  }

  List<int> _parsePartitions(String text) {
    return text
        .split(',')
        .map((e) => int.tryParse(e.trim()))
        .where((e) => e != null)
        .map((e) => e!)
        .toList();
  }
}
