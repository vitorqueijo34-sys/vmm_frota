import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
class PaginaAvarias extends StatelessWidget {
  const PaginaAvarias({super.key});
Future<void> gerarPdf(
  List<QueryDocumentSnapshot> avarias,
) async {
  final pdf = pw.Document();

  pdf.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      build: (context) {
        return [
          pw.Text(
            'RELATÓRIO DE AVARIAS',
            style: pw.TextStyle(
              fontSize: 22,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 20),

          ...avarias.map((doc) {
            final data =
                doc.data() as Map<String, dynamic>;

            final matricula =
                data['matricula']?.toString() ?? '-';

            final marca =
                data['marca']?.toString() ?? '-';

            final modelo =
                data['modelo']?.toString() ?? '-';

            final descricao =
                data['descricao']?.toString() ?? '-';

            final resolvida =
                data['resolvida'] == true;
final estadoAvaria =
    data['estadoAvaria']?.toString() ??
        (resolvida ? 'resolvida' : 'pendente');

final observacaoResolucao =
    data['observacaoResolucao']?.toString() ?? '';

final ultimaIntervencaoEm =
    data['ultimaIntervencaoEm'] as Timestamp?;
    final dataIntervencao = ultimaIntervencaoEm == null
    ? '-'
    : '${ultimaIntervencaoEm.toDate().day.toString().padLeft(2, '0')}/'
        '${ultimaIntervencaoEm.toDate().month.toString().padLeft(2, '0')}/'
        '${ultimaIntervencaoEm.toDate().year}';
            final criadaEm =
                data['criadaEm'] as Timestamp?;

            final dataHora = criadaEm == null
                ? '-'
                : '${criadaEm.toDate().day.toString().padLeft(2, '0')}/'
                    '${criadaEm.toDate().month.toString().padLeft(2, '0')}/'
                    '${criadaEm.toDate().year}';

            return pw.Container(
              margin: const pw.EdgeInsets.only(
                bottom: 16,
              ),
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(),
                borderRadius:
                    pw.BorderRadius.circular(6),
              ),
              child: pw.Column(
                crossAxisAlignment:
                    pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'Matrícula: $matricula',
                    style: pw.TextStyle(
                      fontWeight:
                          pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text('Marca: $marca'),
                  pw.Text('Modelo: $modelo'),
                  pw.Text('Data: $dataHora'),
                  pw.SizedBox(height: 6),
                  pw.Text(
                    'Avaria: $descricao',
           ),         
           pw.SizedBox(height: 10),

pw.Text(
  'Estado: ${estadoAvaria == 'parcial'
      ? 'Parcialmente reparada'
      : estadoAvaria == 'resolvida'
          ? 'Resolvida'
          : 'Pendente'}',
),
if (ultimaIntervencaoEm != null) ...[
  pw.SizedBox(height: 7),
  pw.Text(
    'Última intervenção: $dataIntervencao',
  ),
],

if (observacaoResolucao.isNotEmpty) ...[
  pw.SizedBox(height: 7),
  pw.Text(
    'Observação: $observacaoResolucao',
  ),
],
                ],
              ),
            );
          }),
        ];
      },
    ),
  );

  final Uint8List bytes =
      Uint8List.fromList(await pdf.save());

  await Printing.layoutPdf(
    onLayout: (_) async => bytes,
  );
}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Avarias'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('avarias')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Erro ao carregar avarias: ${snapshot.error}',
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final avarias = snapshot.data!.docs.toList();

          avarias.sort((a, b) {
            final dataA =
                a.data() as Map<String, dynamic>;
            final dataB =
                b.data() as Map<String, dynamic>;

            final criadaA =
                dataA['criadaEm'] as Timestamp?;
            final criadaB =
                dataB['criadaEm'] as Timestamp?;

            if (criadaA == null && criadaB == null) {
              return 0;
            }

            if (criadaA == null) return 1;
            if (criadaB == null) return -1;

            return criadaB.compareTo(criadaA);
          });

          if (avarias.isEmpty) {
            return const Center(
              child: Text(
                'Ainda não existem avarias registadas.',
              ),
            );
          }

          return Column(
  children: [
    Padding(
      padding: const EdgeInsets.all(20),
      child: SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: () => gerarPdf(avarias),
          icon: const Icon(Icons.picture_as_pdf),
          label: const Text('GERAR PDF'),
        ),
      ),
    ),
    Expanded(
      child: ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: avarias.length,
            separatorBuilder: (_, index) =>
                const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final doc = avarias[index];

              final data =
                  doc.data() as Map<String, dynamic>;

              final matricula =
                  data['matricula']?.toString() ?? '-';

              final marca =
                  data['marca']?.toString() ?? '-';

              final modelo =
                  data['modelo']?.toString() ?? '-';

              final descricao =
                  data['descricao']?.toString() ?? '-';

              final resolvida =
                  data['resolvida'] == true;

              final criadaEm =
                  data['criadaEm'] as Timestamp?;

              final dataHora = criadaEm == null
                  ? '-'
                  : '${criadaEm.toDate().day.toString().padLeft(2, '0')}/'
                      '${criadaEm.toDate().month.toString().padLeft(2, '0')}/'
                      '${criadaEm.toDate().year} '
                      '${criadaEm.toDate().hour.toString().padLeft(2, '0')}:'
                      '${criadaEm.toDate().minute.toString().padLeft(2, '0')}';

              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.build_circle,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              matricula,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight:
                                    FontWeight.bold,
                              ),
                            ),
                          ),
                          Chip(
                            label: Text(
                              resolvida
                                  ? 'Resolvida'
                                  : 'Pendente',
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 28),
                      Text(
                        'Marca: $marca',
                      ),
                      const SizedBox(height: 7),
                      Text(
                        'Modelo: $modelo',
                      ),
                      const SizedBox(height: 7),
                      Text(
                        'Data: $dataHora',
                      ),
                      const SizedBox(height: 7),
                      Text(
                        'Avaria: $descricao',
                        style: const TextStyle(
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Align(
                        alignment:
                            Alignment.centerRight,
                        child: FilledButton.tonalIcon(
  onPressed: () async {
    String estadoEscolhido = resolvida
        ? 'resolvida'
        : 'pendente';

    DateTime dataIntervencao = DateTime.now();

    final observacaoController =
        TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text(
                'Atualizar avaria',
              ),
              content: SizedBox(
                width: 450,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: estadoEscolhido,
                      decoration:
                          const InputDecoration(
                        labelText: 'Estado',
                        border:
                            OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'pendente',
                          child: Text('Pendente'),
                        ),
                        DropdownMenuItem(
                          value: 'parcial',
                          child: Text(
                            'Parcialmente reparada',
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'resolvida',
                          child: Text('Resolvida'),
                        ),
                      ],
                      onChanged: (valor) {
                        if (valor == null) return;

                        setDialogState(() {
                          estadoEscolhido = valor;
                        });
                      },
                    ),

                    const SizedBox(height: 16),

                    OutlinedButton.icon(
                      onPressed: () async {
                        final escolhida =
                            await showDatePicker(
                          context: dialogContext,
                          initialDate:
                              dataIntervencao,
                          firstDate:
                              DateTime(2020),
                          lastDate:
                              DateTime(2100),
                        );

                        if (escolhida != null) {
                          setDialogState(() {
                            dataIntervencao =
                                escolhida;
                          });
                        }
                      },
                      icon: const Icon(
                        Icons.calendar_today,
                      ),
                      label: Text(
                        'Data: '
                        '${dataIntervencao.day.toString().padLeft(2, '0')}/'
                        '${dataIntervencao.month.toString().padLeft(2, '0')}/'
                        '${dataIntervencao.year}',
                      ),
                    ),

                    const SizedBox(height: 16),

                    TextField(
                      controller:
                          observacaoController,
                      maxLines: 4,
                      decoration:
                          const InputDecoration(
                        labelText:
                            'Observação da intervenção',
                        hintText:
                            'Ex.: Substituído sensor; falta reparar porta lateral',
                        border:
                            OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(dialogContext)
                        .pop();
                  },
                  child:
                      const Text('Cancelar'),
                ),
                FilledButton(
                  onPressed: () async {
                    final observacao =
                        observacaoController
                            .text
                            .trim();

                    await FirebaseFirestore
                        .instance
                        .collection('avarias')
                        .doc(doc.id)
                        .update({
                      'estadoAvaria':
                          estadoEscolhido,
                      'resolvida':
                          estadoEscolhido ==
                              'resolvida',
                      'ultimaIntervencaoEm':
                          Timestamp.fromDate(
                        dataIntervencao,
                      ),
                      'observacaoResolucao':
                          observacao,
                      'resolvidaEm':
                          estadoEscolhido ==
                                  'resolvida'
                              ? Timestamp.fromDate(
                                  dataIntervencao,
                                )
                              : null,
                    });

                    if (!dialogContext.mounted) {
                      return;
                    }

                    Navigator.of(dialogContext)
                        .pop();
                  },
                  child: const Text('Guardar'),
                ),
              ],
            );
          },
        );
      },
    );

    observacaoController.dispose();
  },
  icon: const Icon(Icons.edit),
  label: const Text(
    'ATUALIZAR AVARIA',
  ),
),
                        
                      ),
                    ],
                  ),
                ),
              );
                          },
            ),
          ),
        ],
      );
    },
  ),
);
  }
}