// qr_scanner_screen.dart - VERSIÓN MEJORADA ESTÉTICAMENTE
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  MobileScannerController controller = MobileScannerController();
  bool _isFlashOn = false;
  bool _hasScanned = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Escanear QR',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 20,
            letterSpacing: 1.0,
          ),
        ),
        backgroundColor: Colors.blue.shade800,
        elevation: 0,
        centerTitle: true,
        shape: const RoundedRectangleBorder( // ← AQUÍ AGREGA ESTO
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(20),
            bottomRight: Radius.circular(20),
          ),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white,
            size: 22,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.1),
            ),
            child: IconButton(
              icon: Icon(
                _isFlashOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                color: Colors.white,
                size: 24,
              ),
              onPressed: () {
                setState(() {
                  _isFlashOn = !_isFlashOn;
                });
                controller.toggleTorch();
              },
            ),
          ),
        ],
      ),
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Scanner
          MobileScanner(
            controller: controller,
            onDetect: (capture) {
              final List<Barcode> barcodes = capture.barcodes;
              if (barcodes.isNotEmpty && !_hasScanned) {
                final String? qrCode = barcodes.first.rawValue;

                // Prevenir escaneos múltiples
                _hasScanned = true;

                // Feedback visual con vibración
                _showScanSuccessAnimation();

                // Pequeño delay para feedback visual
                Future.delayed(const Duration(milliseconds: 800), () {
                  Navigator.pop(context, qrCode);
                });
              }
            },
          ),

          // Overlay con marco para QR
          _buildScannerOverlay(),

          // Instrucciones superiores
          Positioned(
            top: 20,
            left: 0,
            right: 0,
            child: _buildTopInstructions(),
          ),

          // Instrucciones inferiores
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: _buildBottomInstructions(),
          ),

          // Efecto de escaneo animado
          if (_hasScanned) _buildScanSuccessOverlay(),
        ],
      ),
    );
  }

  Widget _buildScannerOverlay() {
    return Column(
      children: [
        // Área superior semitransparente
        Expanded(
          child: Container(
            color: Colors.black.withOpacity(0.6),
          ),
        ),

        // Área central con marco del scanner
        Container(
          height: 280,
          child: Row(
            children: [
              // Área izquierda semitransparente
              Expanded(
                child: Container(
                  color: Colors.black.withOpacity(0.6),
                ),
              ),

              // Marco del scanner - CORREGIDO
              Container(
                width: 280,
                height: 280, // Asegurar altura fija
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Colors.white,
                    width: 2.5,
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: CustomPaint(
                  size: const Size(280, 280), // Especificar tamaño fijo
                  painter: _ScannerOverlayPainter(),
                ),
              ),

              // Área derecha semitransparente
              Expanded(
                child: Container(
                  color: Colors.black.withOpacity(0.6),
                ),
              ),
            ],
          ),
        ),

        // Área inferior semitransparente
        Expanded(
          child: Container(
            color: Colors.black.withOpacity(0.6),
          ),
        ),
      ],
    );
  }

  Widget _buildTopInstructions() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.7),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.qr_code_scanner_rounded,
            color: Colors.blue.shade300,
            size: 28,
          ),
          const SizedBox(height: 8),
          Text(
            'Escáner de Código QR',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomInstructions() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.8),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'Cómo escanear',
            style: TextStyle(
              color: Colors.blue.shade200,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Coloca el código QR dentro del marco de escaneo.\nEl sistema detectará automáticamente el código.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 14,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.tips_and_updates_rounded,
                color: Colors.amber.shade300,
                size: 16,
              ),
              const SizedBox(width: 6),
              Text(
                'Asegúrate de tener buena iluminación',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildScanSuccessOverlay() {
    return Container(
      color: Colors.green.withOpacity(0.1),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(30),
          decoration: BoxDecoration(
            color: Colors.green.withOpacity(0.9),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.check_rounded,
            color: Colors.white,
            size: 60,
          ),
        ),
      ),
    );
  }

  void _showScanSuccessAnimation() {
    // Podrías agregar haptic feedback aquí
    // HapticFeedback.lightImpact();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}

class _ScannerOverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cornerPaint = Paint()
      ..color = Colors.blue.shade400
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final cornerLength = 30.0;

    // Esquinas del marco - CORREGIDAS
    // Esquina superior izquierda
    canvas.drawLine(Offset(0, 0), Offset(cornerLength, 0), cornerPaint);
    canvas.drawLine(Offset(0, 0), Offset(0, cornerLength), cornerPaint);

    // Esquina superior derecha
    canvas.drawLine(Offset(size.width, 0), Offset(size.width - cornerLength, 0), cornerPaint);
    canvas.drawLine(Offset(size.width, 0), Offset(size.width, cornerLength), cornerPaint);

    // Esquina inferior izquierda
    canvas.drawLine(Offset(0, size.height), Offset(cornerLength, size.height), cornerPaint);
    canvas.drawLine(Offset(0, size.height), Offset(0, size.height - cornerLength), cornerPaint);

    // Esquina inferior derecha
    canvas.drawLine(Offset(size.width, size.height), Offset(size.width - cornerLength, size.height), cornerPaint);
    canvas.drawLine(Offset(size.width, size.height), Offset(size.width, size.height - cornerLength), cornerPaint);

    // Línea de escaneo (opcional)
    final scanLinePaint = Paint()
      ..color = Colors.blue.shade300.withOpacity(0.5)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      Offset(size.width * 0.1, size.height * 0.5),
      Offset(size.width * 0.9, size.height * 0.5),
      scanLinePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}