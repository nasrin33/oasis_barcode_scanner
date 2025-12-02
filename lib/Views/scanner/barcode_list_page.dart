import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'scanner_page.dart';

class BarcodeListPage extends StatefulWidget {
  final String fileName;

  const BarcodeListPage({super.key, required this.fileName});

  @override
  State<BarcodeListPage> createState() => _BarcodeListPageState();
}

class _BarcodeListPageState extends State<BarcodeListPage> {
  List<dynamic> barcodeList = [];

  @override
  void initState() {
    super.initState();
    loadBarcodes();
  }

  Future<void> loadBarcodes() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    String? raw = prefs.getString(widget.fileName);

    setState(() {
      barcodeList = raw != null ? jsonDecode(raw) : [];
    });
  }

  Future<void> saveBarcodes() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(widget.fileName, jsonEncode(barcodeList));
  }

  void increment(int index) {
    setState(() {
      barcodeList[index]["quantity"]++;
    });
    saveBarcodes();
  }

  void decrement(int index) {
    setState(() {
      if (barcodeList[index]["quantity"] > 1) {
        barcodeList[index]["quantity"]--;
      }
    });
    saveBarcodes();
  }

  void deleteBarcode(int index) {
    setState(() {
      barcodeList.removeAt(index);
    });
    saveBarcodes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Barcodes (${widget.fileName})"),
      ),
      body: Column(
        children: [
          Expanded(
            child: barcodeList.isEmpty
                ? Center(child: Text("No barcodes found"))
                : ListView.builder(
                    itemCount: barcodeList.length,
                    itemBuilder: (context, index) {
                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        child: ListTile(
                          title: Text(barcodeList[index]["code"]),
                          subtitle: Text(
                              "Quantity: ${barcodeList[index]["quantity"]}"),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove),
                                onPressed: () => decrement(index),
                              ),
                              IconButton(
                                icon: const Icon(Icons.add),
                                onPressed: () => increment(index),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => deleteBarcode(index),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),

          // BUTTON TO GO TO SCANNER PAGE
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, 50),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ScannerPage(fileName: widget.fileName),
                  ),
                ).then((_) => loadBarcodes()); // refresh on return
              },
              icon: Icon(Icons.qr_code_scanner),
              label: Text("Scan More Codes"),
            ),
          ),
        ],
      ),
    );
  }
}
