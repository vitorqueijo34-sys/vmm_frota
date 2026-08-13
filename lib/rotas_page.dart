import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class RotasPage extends StatelessWidget {
  const RotasPage({super.key});

  Future<void> _novaRota(BuildContext context) async {
    final nomeController = TextEditingController();
    final origemController = TextEditingController();
    final destinoController = TextEditingController();
    final distanciaController = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Nova rota'),
          content: SizedBox(
            width: 440,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nomeController,
                  decoration: const InputDecoration(
                    labelText: 'Nome da rota',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: origemController,
                  decoration: const InputDecoration(
                    labelText: 'Origem',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: destinoController,
                  decoration: const InputDecoration(
                    labelText: 'Destino',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: distanciaController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Distância (km)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () async {
                final nome = nomeController.text.trim();
                final origem = origemController.text.trim();
                final destino = destinoController.text.trim();

                final distancia = double.tryParse(
                  distanciaController.text.trim().replaceAll(',', '.'),
                );

                if (nome.isEmpty ||
                    origem.isEmpty ||
                    destino.isEmpty ||
                    distancia == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Preencha corretamente todos os campos.',
                      ),
                    ),
                  );
                  return;
                }

                try {
                  await FirebaseFirestore.instance
                      .collection('rotas')
                      .add({
                    'nome': nome,
                    'origem': origem,
                    'destino': destino,
                    'distanciaKm': distancia,
                    'ativa': true,
                    'carrinhaId': null,
                    'matriculaCarrinha': null,
                    'criadaEm': FieldValue.serverTimestamp(),
                  });

                  if (!dialogContext.mounted) return;

                  Navigator.of(dialogContext).pop();

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Rota criada com sucesso.'),
                    ),
                  );
                } catch (e) {
                  if (!context.mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Erro ao criar rota: $e'),
                    ),
                  );
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );

    nomeController.dispose();
    origemController.dispose();
    destinoController.dispose();
    distanciaController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rotas'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _novaRota(context),
        icon: const Icon(Icons.add),
        label: const Text('Nova rota'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('rotas')
            .orderBy('nome')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Erro ao carregar rotas: ${snapshot.error}',
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(
              child: Text(
                'Ainda não existem rotas registadas.',
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(24),
            itemCount: docs.length,
            separatorBuilder: (_, __) =>
                const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final data =
                  docs[index].data() as Map<String, dynamic>;

              final nome =
                  data['nome']?.toString() ?? 'Sem nome';

              final origem =
                  data['origem']?.toString() ?? '-';

              final destino =
                  data['destino']?.toString() ?? '-';

              final distancia =
                  data['distanciaKm']?.toString() ?? '-';

              final ativa = data['ativa'] != false;

              return Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.route),
                  ),
                  title: Text(
                    nome,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    '$origem → $destino • $distancia km • ${ativa ? 'Ativa' : 'Inativa'}',
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}