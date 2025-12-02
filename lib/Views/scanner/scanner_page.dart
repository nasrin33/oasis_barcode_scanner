import 'dart:convert';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:oasis_barcode/Widgets/reusable/color_button.dart';
import 'package:qr_code_scanner_plus/qr_code_scanner_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ScannerPage extends StatefulWidget {
  final String fileName; // Example: raihan-warehouse.txt
  const ScannerPage({super.key, required this.fileName});

  @override
  State<ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends State<ScannerPage> {
  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');
  QRViewController? controller;
  bool isProcessing = false;

  @override
  void reassemble() {
    super.reassemble();
    controller?.pauseCamera();
    controller?.resumeCamera();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Scan Codes (${widget.fileName})"),
      ),
      body: Column(
        children: [
          Expanded(
            flex: 4,
            child: QRView(
              key: qrKey,
              onQRViewCreated: _onQRViewCreated,
              overlay: QrScannerOverlayShape(
                borderRadius: 10,
                borderColor: Colors.blue,
                borderLength: 30,
                borderWidth: 10,
                cutOutSize: 280,
              ),
            ),
          ),
          const Expanded(
            flex: 1,
            child: Center(child: Text("Scan QR / Barcode")),
          )
        ],
      ),
    );
  }

  void _onQRViewCreated(QRViewController controller) {
    this.controller = controller;

    controller.scannedDataStream.listen((scanData) async {
      final code = scanData.code ?? "";
      if (!isProcessing) {
        if (code.contains('/') || code.contains('_') || code.contains('-')) {
          isProcessing = true;
          _processScan(code);
        } else {
          isProcessing = true;
          await showScanConfirmationDialog(context, code);
        }
      }
    });
  }

  Future<void> showScanConfirmationDialog(
      BuildContext context, String code) async {
    return await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Invalid Code"),
          content: Text(
              "The scanned code \"$code\" looks invalid.\nDo you want to save it anyway?"),
          actions: [
            ColorButton(
                text: 'Cancel',
                color: Colors.red,
                onTap: () {
                  isProcessing = false;
                  Navigator.pop(context);
                }),

            ColorButton(
                text: 'Save',
                color: Colors.blue,
                onTap: () {
                  _processScan(code);
                  Navigator.pop(context);
                }),

            // ElevatedButton(
            //   onPressed: () {
            //     isProcessing = false;
            //     Navigator.pop(context);
            //   },
            //   child: const Text("Cancel"),
            // ),
            // ElevatedButton(
            //   onPressed: () {
            //     _processScan(code);
            //     Navigator.pop(context);
            //   },
            //   child: const Text("Save"),
            // ),
          ],
        );
      },
    );
  }

  Future<void> _processScan(String code) async {
    if (code.isEmpty) return;

    SharedPreferences prefs = await SharedPreferences.getInstance();

    // Load existing JSON for this file
    String? raw = prefs.getString(widget.fileName);
    List<dynamic> list = raw != null ? jsonDecode(raw) : [];

    // Check if code exists
    int index = list.indexWhere((item) => item["code"] == code);

    if (index >= 0) {
      // Increase quantity
      list[index]["quantity"] += 1;
    } else {
      // Add new code
      list.add({"code": code, "quantity": 1});
    }

    // Save updated JSON
    await prefs.setString(widget.fileName, jsonEncode(list));

    await showSuccessPopup(context, code);

    // Allow next scan after delay
    Future.delayed(const Duration(seconds: 1), () {
      isProcessing = false;
    });
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  Future<void> showSuccessPopup(BuildContext context, String code) async {
    final player = AudioPlayer();
    try {
      await player.play(AssetSource("sounds/beep.mp3"));
    } catch (e) {
      print("Error playing audio: $e");
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            // <-- removed const
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle, color: Colors.green, size: 80),
                const SizedBox(height: 15),

                // Show scanned code here
                Text(
                  code,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),
                const Text("Scan saved successfully."),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );

    // Auto close after 2 seconds
    await Future.delayed(const Duration(seconds: 2));
    Navigator.of(context).pop();
  }
}
