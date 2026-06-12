import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:ussd_service/ussd_service.dart';
import '../widgets/operateur_selector.dart';

class TransfertPage extends StatefulWidget {
  const TransfertPage({super.key});

  @override
  State<TransfertPage> createState() => _TransfertPageState();
}

class _TransfertPageState extends State<TransfertPage> {
  final _numeroController = TextEditingController();
  final _montantController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _avecFrais = false;
  String _operateur = 'Yas';
  bool _loading = false;

  @override
  void dispose() {
    _numeroController.dispose();
    _montantController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _executer() async {
    final numero = _numeroController.text.trim();
    final montant = _montantController.text.trim();

    if (numero.isEmpty || montant.isEmpty) {
      _showSnack('Veuillez remplir le numéro et le montant.', Colors.red);
      return;
    }

    final status = await Permission.phone.request();
    if (!status.isGranted) {
      _showSnack('Permission téléphone refusée.', Colors.red);
      return;
    }

    final frais = _avecFrais ? '1' : '2';
    final words = _descriptionController.text.trim().split(RegExp(r'\s+'));
    final description = words.take(20).join('_');
    final code = '*111*1*2*1*$numero*$montant*$frais*$description#';

    setState(() => _loading = true);
    try {
      final response = await UssdService.makeRequest(1, code, const Duration(seconds: 10));
      _showSnack('Réponse : $response', Colors.blue.shade700, seconds: 5);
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
          const Icon(Icons.send, size: 64, color: Colors.blue),
          const SizedBox(height: 10),
          const Text(
            'Transfert',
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
                          controller: _numeroController,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            labelText: 'Numéro',
                            prefixIcon: Icon(Icons.phone),
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _montantController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Montant',
                            prefixIcon: Icon(Icons.attach_money),
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _descriptionController,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Description (max 20 mots)',
                            prefixIcon: Icon(Icons.description),
                            border: OutlineInputBorder(),
                            alignLabelWithHint: true,
                          ),
                        ),
                        const SizedBox(height: 8),
                        CheckboxListTile(
                          value: _avecFrais,
                          onChanged: (val) => setState(() => _avecFrais = val ?? false),
                          title: const Text('Avec frais de retrait'),
                          controlAffinity: ListTileControlAffinity.leading,
                          contentPadding: EdgeInsets.zero,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _loading ? null : _executer,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          child: _loading
                              ? const SizedBox(
                                  height: 20, width: 20,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                )
                              : const Text('Transférer'),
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
