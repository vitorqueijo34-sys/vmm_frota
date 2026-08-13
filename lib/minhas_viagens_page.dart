import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class PaginaMinhasViagens extends StatelessWidget {
  const PaginaMinhasViagens({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) {
      return const Scaffold(
        body: Center(
          child: Text('Utilizador não autenticado.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Minhas viagens'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('viagens')
            .where('motoristaUid', isEqualTo: uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Erro ao carregar viagens: ${snapshot.error}',
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final viagens = snapshot.data!.docs.toList();

          // Ordena pelas viagens mais recentes.
          viagens.sort((a, b) {
            final dataA =
                a.data() as Map<String, dynamic>;
            final dataB =
                b.data() as Map<String, dynamic>;

            final inicioA =
                dataA['inicioEm'] as Timestamp?;
            final inicioB =
                dataB['inicioEm'] as Timestamp?;

            if (inicioA == null || inicioB == null) {
              return 0;
            }

            return inicioB.compareTo(inicioA);
          });

          if (viagens.isEmpty) {
            return const Center(
              child: Text(
                'Ainda não existem viagens registadas.',
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: viagens.length,
            separatorBuilder: (_, index) =>
                const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final data =
                  viagens[index].data()
                      as Map<String, dynamic>;

              final rota =
                  data['rota']?.toString() ?? '-';

              final matricula =
                  data['matricula']?.toString() ?? '-';

              final kmInicial =
                  data['kmInicial']?.toString() ?? '-';

              final kmFinal =
                  data['kmFinal']?.toString() ?? '-';

              final kmPercorridos =
                  data['kmPercorridos']?.toString() ?? '-';
final litrosGasoleo =
    data['litrosGasoleo']?.toString() ?? '-';
    final stops =
    data['stops']?.toString() ?? '-';

final undels =
    data['undels']?.toString() ?? '-';

final motivoUndel =
    data['motivoUndel']?.toString() ?? '-';
              final estado =
                  data['estado']?.toString() ?? '-';

              final concluida = estado == 'concluida';

              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.route),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              rota,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight:
                                    FontWeight.bold,
                              ),
                            ),
                          ),
                          Chip(
                            label: Text(
                              concluida
                                  ? 'Concluída'
                                  : 'Em curso',
                            ),
                          ),
                        ],
                      ),

                      const Divider(height: 28),

                      Text(
                        'Matrícula: $matricula',
                      ),
                      const SizedBox(height: 8),

                      Text(
                        'Km iniciais: $kmInicial',
                      ),
                      const SizedBox(height: 8),

                      Text(
                        'Km finais: $kmFinal',
                      ),
                      const SizedBox(height: 8),

                      Text(
                        'Km percorridos: $kmPercorridos',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),

Text(
  'Litros abastecidos: $litrosGasoleo L',
  style: const TextStyle(
    fontWeight: FontWeight.bold,
  ),
  ),
  const SizedBox(height: 8),

Text(
  'STOPS: $stops',
),

const SizedBox(height: 8),

Text(
  "UNDEL'S: $undels",
),

const SizedBox(height: 8),

Text(
  'MOTIVO UNDEL: $motivoUndel',
),
                    ],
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