import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
class CarrinhasPage extends StatelessWidget {
  const CarrinhasPage({super.key});

  Future<void> _novaCarrinha(BuildContext context) async {
    final matriculaController = TextEditingController();
    final marcaController = TextEditingController();
    final modeloController = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Nova carrinha'),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: matriculaController,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    labelText: 'Matrícula',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: marcaController,
                  decoration: const InputDecoration(
                    labelText: 'Marca',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: modeloController,
                  decoration: const InputDecoration(
                    labelText: 'Modelo',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () async {
                final matricula =
                    matriculaController.text.trim().toUpperCase();

                final marca = marcaController.text.trim();
                final modelo = modeloController.text.trim();

                if (matricula.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Introduza a matrícula.'),
                    ),
                  );
                  return;
                }

                try {
                  await FirebaseFirestore.instance
                      .collection('carrinhas')
                      .add({
                    'matricula': matricula,
                    'marca': marca,
                    'modelo': modelo,
                    'ativa': true,
                    'motoristaUid': null,
                    'criadaEm': FieldValue.serverTimestamp(),
                  });

                  if (!context.mounted) return;

                  Navigator.of(context).pop();

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Carrinha criada com sucesso.'),
                    ),
                  );
                } catch (e) {
                  if (!context.mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Erro ao criar carrinha: $e'),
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

    matriculaController.dispose();
    marcaController.dispose();
    modeloController.dispose();
  }
Future<void> _atribuirMotorista(
  BuildContext context,
  String carrinhaId,
) async {
  try {
    final resultado = await FirebaseFirestore.instance
        .collection('motoristas')
        .where('tipo', isEqualTo: 'Motorista')
        .get();

    final motoristas = resultado.docs.where((doc) {
      final data = doc.data();
      return data['ativo'] != false;
    }).toList();

    motoristas.sort((a, b) {
      final nomeA = a.data()['nome']?.toString() ?? '';
      final nomeB = b.data()['nome']?.toString() ?? '';
      return nomeA.compareTo(nomeB);
    });

    if (!context.mounted) return;

    if (motoristas.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não existem motoristas ativos.'),
        ),
      );
      return;
    }

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Atribuir motorista'),
          content: SizedBox(
            width: 420,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: motoristas.length,
              itemBuilder: (context, index) {
                final motorista = motoristas[index];
                final data = motorista.data();

                final nome =
                    data['nome']?.toString() ?? 'Sem nome';

                return ListTile(
                  leading: const Icon(Icons.person),
                  title: Text(nome),
                  onTap: () async {
                    await FirebaseFirestore.instance
                        .collection('carrinhas')
                        .doc(carrinhaId)
                        .update({
                      'motoristaUid': motorista.id,
                      'motoristaNome': nome,
                    });

                    if (!dialogContext.mounted) return;

                    Navigator.of(dialogContext).pop();

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '$nome atribuído à carrinha.',
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
       actions: [
  TextButton(
    onPressed: () =>
        Navigator.of(dialogContext).pop(),
    child: const Text('Cancelar'),
  ),
],
);
},
);
  } catch (e) {
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Erro ao carregar motoristas: $e'),
      ),
    );
  }
}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Carrinhas'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _novaCarrinha(context),
        icon: const Icon(Icons.add),
        label: const Text('Nova carrinha'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('carrinhas')
            .orderBy('matricula')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Erro ao carregar carrinhas: ${snapshot.error}',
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
              child: Text('Ainda não existem carrinhas registadas.'),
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
final carrinhaId = docs[index].id;
              final matricula =
                  data['matricula']?.toString() ?? 'Sem matrícula';

              final marca =
                  data['marca']?.toString() ?? '';

              final modelo =
                  data['modelo']?.toString() ?? '';

              final ativa = data['ativa'] != false;

              final descricao = [
                if (marca.isNotEmpty) marca,
                if (modelo.isNotEmpty) modelo,
              ].join(' ');
return Card(
  child: ListTile(
    leading: const CircleAvatar(
      child: Icon(Icons.local_shipping),
    ),
    title: Text(
      matricula,
      style: const TextStyle(
        fontWeight: FontWeight.bold,
      ),
    ),
    subtitle: Text(
      descricao.isEmpty
          ? (ativa ? 'Ativa' : 'Inativa')
          : '$descricao • ${ativa ? 'Ativa' : 'Inativa'}',
    ),
    trailing: IconButton(
      tooltip: 'Atribuir motorista',
      icon: const Icon(Icons.person_add),
      onPressed: () {
        _atribuirMotorista(
          context,
          carrinhaId,
        );
      },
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