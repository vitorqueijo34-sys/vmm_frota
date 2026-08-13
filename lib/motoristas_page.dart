   import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'novo_motorista_page.dart';

class MotoristasPage extends StatelessWidget {
  const MotoristasPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Motoristas'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const NovoMotoristaPage(),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Novo motorista'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('motoristas')
            .orderBy('nome')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text('Erro: ${snapshot.error}'),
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
              child: Text('Ainda não existem motoristas.'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(24),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data =
                  docs[index].data() as Map<String, dynamic>;

              final nome =
                  data['nome']?.toString() ?? 'Sem nome';

              final tipo =
                  data['tipo']?.toString() ?? 'Motorista';

              final ativo = data['ativo'] != false;

              return Card(
                child: ListTile(
                  leading: const Icon(Icons.person),
                  title: Text(nome),
                  subtitle: Text(
                    '$tipo • ${ativo ? 'Ativo' : 'Inativo'}',
                  ),
                  trailing: const Icon(Icons.edit),
                ),
              );
            },
          );
        },
      ),
    );
  }
} 