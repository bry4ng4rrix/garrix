import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:ussd_service/ussd_service.dart';
import '../widgets/operateur_selector.dart';

class RetraitPage extends StatefulWidget {
  const RetraitPage({super.key});

  @override
  State<RetraitPage> createState() => _RetraitPageState();
}

class _RetraitPageState extends State<RetraitPage> {
  final _numeroDistributeurController = TextEditingController();
  final _montantController = TextEditingController();
  String _operateur = 'Yas';
  bool _loading = false;

  @override
  void dispose() {
    _numeroDistributeurController.dispose();
    _montantController.dispose();
    super.dispose();
  }

  Future<void> _executer() async {
    final numero = _numeroDistributeurController.text.trim();
    final montant = _montantController.text.trim();

    if (numero.isEmpty || montant.isEmpty) {
      _showSnack('Veuillez remplir tous les champs.', Colors.red);
      return;
    }

    final status = await Permission.phone.request();
    if (!status.isGranted) {
      _showSnack('Permission téléphone refusée.', Colors.red);
      return;
    }

    final code = '*111*1*4*1*$numero*$montant#';

    setState(() => _loading = true);
    try {
      final response = await UssdService.makeRequest(1, code, const Duration(seconds: 10));
      _showSnack('Réponse : $response', Colors.orange.shade700, seconds: 5);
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
          const Icon(Icons.account_balance_wallet, size: 64, color: Colors.orange),
          const SizedBox(height: 10),
          const Text(
            'Retrait',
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
                        TextField(
                          controller: _numeroDistributeurController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Numéro distributeur',
                            prefixIcon: Icon(Icons.atm),
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _montantController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Montant à retirer',
                            prefixIcon: Icon(Icons.attach_money),
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          onPressed: _loading ? null : _executer,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          child: _loading
                              ? const SizedBox(
                                  height: 20, width: 20,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                )
                              : const Text('Retirer'),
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
