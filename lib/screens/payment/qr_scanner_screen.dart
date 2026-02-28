import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:rupee_forge/screens/payment/smart_router_screen.dart';

class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  final MobileScannerController _controller = MobileScannerController();
  bool _isProcessing = false;

  void _onDetect(BarcodeCapture capture) {
    if (_isProcessing) return;

    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isNotEmpty) {
      final barcode = barcodes.first;
      if (barcode.rawValue != null) {
        setState(() {
          _isProcessing = true;
        });
        
        // Mock pausing the camera
        _controller.stop();

        // Simulate fetching merchant payload from scanned string
        final merchantPayload = _parseMockMerchant(barcode.rawValue!);

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => SmartRouterScreen(merchantData: merchantPayload),
          ),
        );
      }
    }
  }

  Map<String, dynamic> _parseMockMerchant(String rawValue) {
      // In a real app this decrypts a BharatQR/UPI string
      // Mocking different merchants based on random scans
      if (rawValue.contains("groceries") || rawValue.length % 2 == 0) {
         return {"id": "merch_102", "name": "FreshMart Superstore", "category": "Grocery", "cbdc_enabled": true};
      }
      return {"id": "merch_99", "name": "Local Cafe", "category": "Food", "cbdc_enabled": false};
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan to Pay'),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            onPressed: () {
               // Dev mock bypass button to test Smart Router
               _onDetect(BarcodeCapture(barcodes: [Barcode(rawValue: "mock_groceries")]));
            },
          )
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
          ),
          CustomPaint(
            painter: ScannerOverlay(),
            child: Container(),
          )
        ],
      ),
    );
  }
}

class ScannerOverlay extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final borderPaint = Paint()
      ..color = Colors.greenAccent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0;

    final double rectSize = size.width * 0.7;
    final double left = (size.width - rectSize) / 2;
    final double top = (size.height - rectSize) / 2;
    final Rect rect = Rect.fromLTWH(left, top, rectSize, rectSize);

    // Draw corners
    const double lineLength = 30.0;
    
    // Top-left
    canvas.drawLine(Offset(left, top), Offset(left + lineLength, top), borderPaint);
    canvas.drawLine(Offset(left, top), Offset(left, top + lineLength), borderPaint);
    
    // Top-right
    canvas.drawLine(Offset(left + rectSize, top), Offset(left + rectSize - lineLength, top), borderPaint);
    canvas.drawLine(Offset(left + rectSize, top), Offset(left + rectSize, top + lineLength), borderPaint);
    
    // Bottom-left
    canvas.drawLine(Offset(left, top + rectSize), Offset(left + lineLength, top + rectSize), borderPaint);
    canvas.drawLine(Offset(left, top + rectSize), Offset(left, top + rectSize - lineLength), borderPaint);
    
    // Bottom-right
    canvas.drawLine(Offset(left + rectSize, top + rectSize), Offset(left + rectSize - lineLength, top + rectSize), borderPaint);
    canvas.drawLine(Offset(left + rectSize, top + rectSize), Offset(left + rectSize, top + rectSize - lineLength), borderPaint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
