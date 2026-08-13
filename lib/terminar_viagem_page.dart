import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class PaginaTerminarViagem extends StatefulWidget {
  const PaginaTerminarViagem({super.key});

  @override
  State<PaginaTerminarViagem> createState() =>
      _PaginaTerminarViagemState();
}

class _PaginaTerminarViagemState
    extends State<PaginaTerminarViagem> {
  final kmFinalController = TextEditingController();
final litrosController = TextEditingController();
final stopsController = TextEditingController();
final undelsController = TextEditingController();
final motivoUndelController = TextEditingController();
  bool aGuardar = false;

  Future<QueryDocumentSnapshot<Map<String, dynamic>>?>
      carregarViagemEmCurso() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) return null;

    final resultado = await FirebaseFirestore.instance
        .collection('viagens')
        .where('motoristaUid', isEqualTo: uid)
        .where('estado', isEqualTo: 'emCurso')
        .limit(1)
        .get();

    if (resultado.docs.isEmpty) {
      return null;
    }

    return resultado.docs.first;
  }

  Future<void> terminarViagem(
    QueryDocumentSnapshot<Map<String, dynamic>> viagem,
  ) async {
    final data = viagem.data();

    final kmInicial = (data['kmInicial'] as num?)?.toInt();
    final kmFinal = int.tryParse(kmFinalController.text.trim());
final litros = double.tryParse(
  litrosController.text.trim().replaceAll(',', '.'),
);
final stops = int.tryParse(
  stopsController.text.trim(),
);

final undels = int.tryParse(
  undelsController.text.trim(),
);

final motivoUndel =
    motivoUndelController.text.trim();
if (litros == null || litros < 0) {
  mostrarErro('Introduza os litros abastecidos corretamente.');
  return;
}
if (stops == null || stops < 0) {
  mostrarErro('Introduza o número de STOPS corretamente.');
  return;
}

if (undels == null || undels < 0) {
  mostrarErro("Introduza o número de UNDEL'S corretamente.");
  return;
}

if (undels > 0 && motivoUndel.isEmpty) {
  mostrarErro(
    "Indique o MOTIVO UNDEL quando existem UNDEL'S.",
  );
  return;
}
    if (kmInicial == null) {
      mostrarErro('A viagem não possui km iniciais válidos.');
      return;
    }

    if (kmFinal == null) {
      mostrarErro('Introduza os km finais corretamente.');
      return;
    }

    if (kmFinal < kmInicial) {
      mostrarErro(
        'Os km finais não podem ser inferiores aos km iniciais.',
      );
      return;
    }

    final kmPercorridos = kmFinal - kmInicial;

    setState(() {
      aGuardar = true;
    });

    try {
      await FirebaseFirestore.instance
          .collection('viagens')
          .doc(viagem.id)
          .update({
        'kmFinal': kmFinal,
        'kmPercorridos': kmPercorridos,
        'litrosGasoleo': litros,
        'stops': stops,
'undels': undels,
'motivoUndel': motivoUndel,
        'fimEm': FieldValue.serverTimestamp(),
        'estado': 'concluida',
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Viagem terminada. Percorreste $kmPercorridos km.',
          ),
        ),
      );

      Navigator.of(context).pop();
    } catch (e) {
      mostrarErro('Erro ao terminar viagem: $e');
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
    kmFinalController.dispose();
    litrosController.dispose();
    stopsController.dispose();
undelsController.dispose();
motivoUndelController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Terminar viagem'),
      ),
      body: FutureBuilder<
          QueryDocumentSnapshot<Map<String, dynamic>>?>(
        future: carregarViagemEmCurso(),
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Erro ao carregar viagem: ${snapshot.error}',
              ),
            );
          }

          final viagem = snapshot.data;

          if (viagem == null) {
            return const Center(
              child: Text(
                'Não existe nenhuma viagem em curso.',
              ),
            );
          }

          final data = viagem.data();

          final rota =
              data['rota']?.toString() ?? 'Sem rota';
          final matricula =
              data['matricula']?.toString() ?? '-';
          final kmInicial =
              data['kmInicial']?.toString() ?? '-';

          return SingleChildScrollView(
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
                      rota,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),

                    ListTile(
                      leading:
                          const Icon(Icons.local_shipping),
                      title: const Text('Matrícula'),
                      subtitle: Text(matricula),
                    ),

                    ListTile(
                      leading:
                          const Icon(Icons.speed),
                      title: const Text('Km iniciais'),
                      subtitle: Text(kmInicial),
                    ),

  const SizedBox(height: 20),

TextField(
  controller: kmFinalController,
  keyboardType: TextInputType.number,
  decoration: const InputDecoration(
    labelText: 'Km finais',
    hintText: 'Conta-quilómetros no fim',
    border: OutlineInputBorder(),
  ),
),

const SizedBox(height: 18),

TextField(
  controller: litrosController,
  keyboardType:
      const TextInputType.numberWithOptions(decimal: true),
  decoration: const InputDecoration(
    labelText: 'Litros abastecidos',
    hintText: 'Ex.: 42,5',
    border: OutlineInputBorder(),
  ),
),

const SizedBox(height: 18),

TextField(
  controller: stopsController,
  keyboardType: TextInputType.number,
  decoration: const InputDecoration(
    labelText: 'STOPS',
    hintText: 'Número de paragens',
    border: OutlineInputBorder(),
  ),
),

const SizedBox(height: 18),

TextField(
  controller: undelsController,
  keyboardType: TextInputType.number,
  decoration: const InputDecoration(
    labelText: "UNDEL'S",
    hintText: 'Número de entregas não realizadas',
    border: OutlineInputBorder(),
  ),
),

const SizedBox(height: 18),

TextField(
  controller: motivoUndelController,
  maxLines: 3,
  decoration: const InputDecoration(
    labelText: 'MOTIVO UNDEL',
    hintText: 'Ex.: Cliente ausente, morada incorreta...',
    border: OutlineInputBorder(),
  ),
),

const SizedBox(height: 28),

SizedBox(
  width: double.infinity,
  child: FilledButton.icon(
    onPressed: aGuardar
        ? null
        : () => terminarViagem(
              viagem,
            ),
    icon: aGuardar
        ? const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
            ),
          )
        : const Icon(Icons.stop),
    label: Text(
      aGuardar
          ? 'A terminar...'
          : 'TERMINAR VIAGEM',
    ),
  ),
),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: aGuardar
                            ? null
                            : () => terminarViagem(
                                  viagem,
                                ),
                        icon: aGuardar
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child:
                                    CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.stop),
                        label: Text(
                          aGuardar
                              ? 'A terminar...'
                              : 'TERMINAR VIAGEM',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}