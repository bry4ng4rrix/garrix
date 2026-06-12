import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:ussd_service/ussd_service.dart';
import '../widgets/operateur_selector.dart';

class RechargePage extends StatefulWidget {
  const RechargePage({super.key});

  @override
  State<RechargePage> createState() => _RechargePageState();
}

class _RechargePageState extends State<RechargePage> {
  final _codeController = TextEditingController();
  final MobileScannerController _scannerController = MobileScannerController();
  bool _scanning = false;
  String _operateur = 'Yas';
  bool _loading = false;

  @override
  void dispose() {
    _codeController.dispose();
    _scannerController.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    final String? raw = capture.barcodes.firstOrNull?.rawValue;
    if (raw == null) return;

    final digits = raw.replaceAll(RegExp(r'\D'), '');
    final code = digits.length >= 14 ? digits.substring(0, 14) : digits;

    setState(() {
      _codeController.text = code;
      _scanning = false;
    });
    _scannerController.stop();

    _showSnack('Code scanné : $code', Colors.green);
  }

  Future<void> _executer() async {
    final code = _codeController.text.trim();

    if (code.length != 14) {
      _showSnack('Le code doit contenir exactement 14 chiffres.', Colors.red);
      return;
    }

    final status = await Permission.phone.request();
    if (!status.isGranted) {
      _showSnack('Permission téléphone refusée.', Colors.red);
      return;
    }

    final ussdCode = '*321*$code#';

    setState(() => _loading = true);
    try {
      final response = await UssdService.makeRequest(1, ussdCode, const Duration(seconds: 10));
      _showSnack('Réponse : $response', Colors.green.shade700, seconds: 5);
    } catch (e) {
      _showSnack('Erreur USSD : $e', Colors.red);
    } finally {
      setState(() => _loading = false);
    }
  }

  void _showSnack(String msg, Color color, {int seconds = 3}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
      duration: Duration(seconds: seconds),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const SizedBox(height: 32),
          const Icon(Icons.battery_charging_full, size: 64, color: Colors.green),
          const SizedBox(height: 10),
          const Text(
            'Recharge',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        OperateurSelector(
                          selected: _operateur,
                          onChanged: (val) => setState(() => _operateur = val),
                        ),
                        const SizedBox(height: 16),
                        // Box caméra scanner
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: SizedBox(
                            height: 200,
                            child: _scanning
                                ? Stack(
                                    children: [
                                      MobileScanner(
                                        controller: _scannerController,
                                        onDetect: _onDetect,
                                      ),
                                      Center(
                                        child: Container(
                                          width: 200,
                                          height: 60,
                                          decoration: BoxDecoration(
                                            border: Border.all(color: Colors.green, width: 2),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                        ),
                                      ),
                                      Positioned(
                                        top: 8,
                                        right: 8,
                                        child: GestureDetector(
                                          onTap: () {
                                            setState(() => _scanning = false);
                                            _scannerController.stop();
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.all(4),
                                            decoration: const BoxDecoration(
                                              color: Colors.black54,
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(Icons.close, color: Colors.white, size: 20),
                                          ),
                                        ),
                                      ),
                                    ],
                                  )
                                : GestureDetector(
                                    onTap: () {
                                      setState(() => _scanning = true);
                                      _scannerController.start();
                                    },
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade200,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: Colors.grey.shade400),
                                      ),
                                      child: const Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(Icons.qr_code_scanner, size: 56, color: Colors.green),
                                          SizedBox(height: 10),
                                          Text(
                                            'Appuyer pour scanner',
                                            style: TextStyle(color: Colors.grey, fontSize: 14),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        TextField(
                          controller: _codeController,
                          keyboardType: TextInputType.number,
                          maxLength: 14,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 24, letterSpacing: 8, fontWeight: FontWeight.bold),
                          decoration: const InputDecoration(
                            labelText: 'Code (14 chiffres)',
                            prefixIcon: Icon(Icons.pin),
                            border: OutlineInputBorder(),
                            counterText: '',
                          ),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: _loading ? null : _executer,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          child: _loading
                              ? const SizedBox(
                                  height: 20, width: 20,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                )
                              : const Text('Exécuter'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
