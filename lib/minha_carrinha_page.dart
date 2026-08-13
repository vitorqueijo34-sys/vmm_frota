import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class MinhaCarrinhaPage extends StatefulWidget {
  const MinhaCarrinhaPage({super.key});

  @override
  State<MinhaCarrinhaPage> createState() =>
      _MinhaCarrinhaPageState();
}

class _MinhaCarrinhaPageState
    extends State<MinhaCarrinhaPage> {
      @override
void initState() {
  super.initState();
  carregarCarrinhaDaViagem();
}

Future<void> carregarCarrinhaDaViagem() async {
  final uid = FirebaseAuth.instance.currentUser?.uid;

  if (uid == null) return;

  final resultado = await FirebaseFirestore.instance
      .collection('viagens')
      .where('motoristaUid', isEqualTo: uid)
      .where('estado', isEqualTo: 'emCurso')
      .limit(1)
      .get();

  if (resultado.docs.isEmpty) return;

  final data = resultado.docs.first.data();

  final matriculaViagem =
      data['matricula']?.toString();

  if (matriculaViagem == null ||
      matriculaViagem.isEmpty) {
    return;
  }

  if (!mounted) return;

  setState(() {
    matriculaSelecionada = matriculaViagem;
  });
}
  String? matriculaSelecionada;
Future<void> registarAvaria(
  BuildContext context, {
  required String matricula,
  required String marca,
  required String modelo,
}) async {
  final avariaController = TextEditingController();

  await showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Registar avaria'),
        content: TextField(
          controller: avariaController,
          maxLines: 4,
          decoration: const InputDecoration(
            labelText: 'Descrição da avaria',
            hintText: 'Ex.: Luz de motor acesa',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () async {
              final descricao =
                  avariaController.text.trim();

              if (descricao.isEmpty) {
                return;
              }

              final uid =
                  FirebaseAuth.instance.currentUser?.uid;

              try {
  await FirebaseFirestore.instance
      .collection('avarias')
      .add({
    'motoristaUid': uid,
    'matricula': matricula,
    'marca': marca,
    'modelo': modelo,
    'descricao': descricao,
    'criadaEm': FieldValue.serverTimestamp(),
    'resolvida': false,
  });
} catch (e) {
  if (!dialogContext.mounted) return;

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        'Erro ao registar avaria: $e',
      ),
    ),
  );

  return;
}

              if (!dialogContext.mounted) return;

              Navigator.of(dialogContext).pop();

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Avaria registada com sucesso.',
                  ),
                ),
              );
            },
            child: const Text('Guardar'),
          ),
        ],
      );
    },
  );

  avariaController.dispose();
}
  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Minha carrinha'),
      ),
      body: uid == null
          ? const Center(
              child: Text('Utilizador não autenticado.'),
            )
          : StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
    .collection('carrinhas')
    .where(
      'ativa',
      isEqualTo: true,
    )
    .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Erro ao carregar carrinha: ${snapshot.error}',
                    ),
                  );
                }

                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                final docs = snapshot.data?.docs ?? [];

                if (docs.isEmpty) {
                  return const Center(
                    child: Text(
                      'Não existem carrinhas ativas.',
                    ),
                  );
                }

              final carrinhas = docs.map((doc) {
  return doc.data() as Map<String, dynamic>;
}).toList();

final matriculas = carrinhas
    .map((data) => data['matricula']?.toString() ?? '')
    .where((matricula) => matricula.isNotEmpty)
    .toList();

final matriculaAtual =
    matriculaSelecionada != null &&
            matriculas.contains(matriculaSelecionada)
        ? matriculaSelecionada!
        : matriculas.first;

final data = carrinhas.firstWhere(
  (carrinha) =>
      carrinha['matricula']?.toString() ==
      matriculaAtual,
);

final matricula =
    data['matricula']?.toString() ?? '-';

final marca =
    data['marca']?.toString() ?? '-';

final modelo =
    data['modelo']?.toString() ?? '-';

final ativa = data['ativa'] != false;

                return Center(
                  child: SizedBox(
                    width: 520,
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(28),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.local_shipping,
                              size: 72,
                            ),
                            const SizedBox(height: 24),
                           DropdownButtonFormField<String>(
  initialValue: matriculaAtual,
  decoration: const InputDecoration(
    labelText: 'Escolher viatura',
    border: OutlineInputBorder(),
    prefixIcon: Icon(Icons.local_shipping),
  ),
  items: matriculas.map((matricula) {
    return DropdownMenuItem<String>(
      value: matricula,
      child: Text(matricula),
    );
  }).toList(),
  onChanged: (valor) {
    if (valor == null) return;

    setState(() {
      matriculaSelecionada = valor;
    });
  },
),

const SizedBox(height: 24),

Text(
  matricula,
  style: const TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.bold,
  ),
),
                              Text(
  matricula,
  style: const TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.bold,
  ),
),

const SizedBox(height: 20),

ListTile(
  leading: const Icon(Icons.factory),
  title: const Text('Marca'),
  subtitle: Text(marca),
),
                            const SizedBox(height: 20),
                            ListTile(
                              leading: const Icon(Icons.factory),
                              title: const Text('Marca'),
                              subtitle: Text(marca),
                            ),
                            ListTile(
                              leading: const Icon(
                                Icons.local_shipping,
                              ),
                              title: const Text('Modelo'),
                              subtitle: Text(modelo),
                            ),
                            ListTile(
                              leading: Icon(
                                ativa
                                    ? Icons.check_circle
                                    : Icons.cancel,
                              ),
                              title: const Text('Estado'),
                              subtitle: Text(
                                ativa ? 'Ativa' : 'Inativa',
                              ),
                            ),
                            const SizedBox(height: 24),

SizedBox(
  width: double.infinity,
  child: FilledButton.icon(
    onPressed: () => registarAvaria(
      context,
      matricula: matricula,
      marca: marca,
      modelo: modelo,
    ),
    icon: const Icon(Icons.build),
    label: const Text('REGISTAR AVARIA'),
  ),
),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}