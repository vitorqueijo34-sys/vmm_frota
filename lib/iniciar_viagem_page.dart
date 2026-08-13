import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class PaginaIniciarViagem extends StatefulWidget {
final String motoristaNome;
  const PaginaIniciarViagem({
    super.key,
    required this.motoristaNome,
  });

  @override
  State<PaginaIniciarViagem> createState() =>
      _PaginaIniciarViagemState();
}

class _PaginaIniciarViagemState
    extends State<PaginaIniciarViagem> {
  final matriculaController = TextEditingController();
  final kmInicialController = TextEditingController();
 final rotaController = TextEditingController();
  bool aGuardar = false;

  Future<void> iniciarViagem() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final rota = rotaController.text.trim();
    final matricula =
        matriculaController.text.trim().toUpperCase();
    final kmInicial =
        int.tryParse(kmInicialController.text.trim());

    if (uid == null) {
      mostrarErro('Utilizador não autenticado.');
      return;
    }

   if (rota.isEmpty) {
  mostrarErro('Introduza a rota.');
  return;
}

    if (matricula.isEmpty) {
      mostrarErro('Introduza a matrícula.');
      return;
    }

    if (kmInicial == null || kmInicial < 0) {
      mostrarErro(
        'Introduza os km iniciais corretamente.',
      );
      return;
    }

    setState(() {
      aGuardar = true;
    });

    try {
      final viagemEmCurso =
          await FirebaseFirestore.instance
              .collection('viagens')
              .where(
                'motoristaUid',
                isEqualTo: uid,
              )
              .where(
                'estado',
                isEqualTo: 'emCurso',
              )
              .limit(1)
              .get();

      if (viagemEmCurso.docs.isNotEmpty) {
        mostrarErro('Já existe uma viagem em curso.');
        return;
      }

      await FirebaseFirestore.instance
          .collection('viagens')
          .add({
        'motoristaUid': uid,
        'motoristaNome': widget.motoristaNome,
        'rota': rota,
        'matricula': matricula,
        'kmInicial': kmInicial,
        'kmFinal': null,
        'kmPercorridos': null,
        'inicioEm': FieldValue.serverTimestamp(),
        'fimEm': null,
        'estado': 'emCurso',
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Viagem iniciada com sucesso.',
          ),
        ),
      );

      Navigator.of(context).pop();
    } catch (e) {
      mostrarErro('Erro ao iniciar viagem: $e');
    } finally {
      if (mounted) {
        setState(() {
          aGuardar = false;
        });
      }
    }
  }

  void mostrarErro(String mensagem) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensagem),
      ),
    );
  }

  @override
  void dispose() {
    rotaController.dispose();
    matriculaController.dispose();
    kmInicialController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Iniciar viagem'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 520,
            ),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  'Motorista: ${widget.motoristaNome}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 28),

              TextField(
  controller: rotaController,
  decoration: const InputDecoration(
    labelText: 'Rota',
    hintText: 'Introduza a rota',
    border: OutlineInputBorder(),
  ),
),

const SizedBox(height: 18),

TextField(
  controller: matriculaController,
  textCapitalization: TextCapitalization.characters,
  decoration: const InputDecoration(
    labelText: 'Matrícula da carrinha',
    hintText: 'Ex.: 07XG02',
    border: OutlineInputBorder(),
  ),
),

const SizedBox(height: 18),
                TextField(
                  controller: kmInicialController,
                  keyboardType:
                      TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Km iniciais',
                    hintText:
                        'Conta-quilómetros no início',
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 28),

                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: aGuardar
                        ? null
                        : iniciarViagem,
                    icon: aGuardar
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child:
                                CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(
                            Icons.play_arrow,
                          ),
                    label: Text(
                      aGuardar
                          ? 'A iniciar...'
                          : 'INICIAR VIAGEM',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}