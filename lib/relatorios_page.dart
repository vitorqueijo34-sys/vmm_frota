import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:excel/excel.dart';

class PaginaRelatorios extends StatefulWidget {
  const PaginaRelatorios({super.key});

  @override
  State<PaginaRelatorios> createState() =>
      _PaginaRelatoriosState();
}

class _PaginaRelatoriosState
    extends State<PaginaRelatorios> {
  String? rotaSelecionada;
String? motoristaSelecionado;
String? matriculaSelecionada;
DateTime? dataInicial;
DateTime? dataFinal;
  Future<void> exportarExcel(
  List<QueryDocumentSnapshot> viagens,
) async {
  final excel = Excel.createExcel();
  final sheet = excel['Relatório'];

  sheet.appendRow([
    TextCellValue('Motorista'),
    TextCellValue('Rota'),
    TextCellValue('Matrícula'),
    TextCellValue('Data'),
    TextCellValue('Km iniciais'),
    TextCellValue('Km finais'),
    TextCellValue('Km percorridos'),
    TextCellValue('Litros abastecidos'),
    TextCellValue('Consumo L/100 km'),
    TextCellValue('STOPS'),
TextCellValue("UNDEL'S"),
TextCellValue('MOTIVO UNDEL'),
    TextCellValue('Estado'),
  ]);

  for (final viagem in viagens) {
    final data =
        viagem.data() as Map<String, dynamic>;

    final motorista =
        data['motoristaNome']?.toString() ?? '';

    final rota =
        data['rota']?.toString() ?? '';

    final matricula =
        data['matricula']?.toString() ?? '';
final stops =
    data['stops']?.toString() ?? '';

final undels =
    data['undels']?.toString() ?? '';

final motivoUndel =
    data['motivoUndel']?.toString() ?? '';
    final kmInicial =
        (data['kmInicial'] as num?)?.toDouble();

    final kmFinal =
        (data['kmFinal'] as num?)?.toDouble();

    final kmPercorridos =
        (data['kmPercorridos'] as num?)?.toDouble();

    final litros =
        (data['litrosGasoleo'] as num?)?.toDouble();

    final consumo =
        litros != null &&
                kmPercorridos != null &&
                kmPercorridos > 0
            ? (litros / kmPercorridos) * 100
            : null;

    final inicioEm =
        data['inicioEm'] as Timestamp?;

    final dataHora = inicioEm == null
        ? ''
        : '${inicioEm.toDate().day.toString().padLeft(2, '0')}/'
            '${inicioEm.toDate().month.toString().padLeft(2, '0')}/'
            '${inicioEm.toDate().year} '
            '${inicioEm.toDate().hour.toString().padLeft(2, '0')}:'
            '${inicioEm.toDate().minute.toString().padLeft(2, '0')}';

    final estado =
        data['estado']?.toString() ?? '';

    sheet.appendRow([
      TextCellValue(motorista),
      TextCellValue(rota),
      TextCellValue(matricula),
      TextCellValue(dataHora),
      DoubleCellValue(kmInicial ?? 0),
      DoubleCellValue(kmFinal ?? 0),
      DoubleCellValue(kmPercorridos ?? 0),
      DoubleCellValue(litros ?? 0),
      DoubleCellValue(consumo ?? 0),
      TextCellValue(stops),
TextCellValue(undels),
TextCellValue(motivoUndel),
      TextCellValue(estado),
    ]);
  }

  final ficheiro = excel.encode();

  if (ficheiro == null) {
    return;
  }

 final diretorio = await getDownloadsDirectory();

if (diretorio == null) {
  throw Exception(
    'Não foi possível localizar a pasta Downloads.',
  );
}

final caminho =
    '${diretorio.path}${Platform.pathSeparator}relatorio_vmm_frota.xlsx';

final arquivo = File(caminho);

await arquivo.writeAsBytes(
  ficheiro,
  flush: true,
);

if (!mounted) return;

ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(
    content: Text(
      'Excel guardado em: $caminho',
    ),
  ),
);
}
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Relatórios'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('viagens')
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
final rotas = viagens
    .map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return data['rota']?.toString() ?? '';
    })
    .where((rota) => rota.isNotEmpty)
    .toSet()
    .toList()
  ..sort();
final motoristas = viagens
    .map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return data['motoristaNome']?.toString() ?? '';
    })
    .where((nome) => nome.isNotEmpty)
    .toSet()
    .toList()
  ..sort();
  final matriculas = viagens
    .map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return data['matricula']?.toString() ?? '';
    })
    .where((matricula) => matricula.isNotEmpty)
    .toSet()
    .toList()
  ..sort();
final viagensFiltradas = viagens.where((doc) {
  final data = doc.data() as Map<String, dynamic>;

  final rotaOk = rotaSelecionada == null ||
      data['rota']?.toString() == rotaSelecionada;

  final motoristaOk = motoristaSelecionado == null ||
      data['motoristaNome']?.toString() ==
          motoristaSelecionado;
final matriculaOk = matriculaSelecionada == null ||
    data['matricula']?.toString() ==
        matriculaSelecionada;
      final inicioEm = data['inicioEm'] as Timestamp?;
final dataViagem = inicioEm?.toDate();

final dataInicialOk = dataInicial == null ||
    (dataViagem != null &&
        !dataViagem.isBefore(
          DateTime(
            dataInicial!.year,
            dataInicial!.month,
            dataInicial!.day,
          ),
        ));

final dataFinalOk = dataFinal == null ||
    (dataViagem != null &&
        dataViagem.isBefore(
          DateTime(
            dataFinal!.year,
            dataFinal!.month,
            dataFinal!.day + 1,
          ),
        ));  
  return rotaOk &&
    motoristaOk &&
    matriculaOk &&
    dataInicialOk &&
    dataFinalOk;
}).toList();
          viagens.sort((a, b) {
            final dataA =
                a.data() as Map<String, dynamic>;
            final dataB =
                b.data() as Map<String, dynamic>;

            final inicioA =
                dataA['inicioEm'] as Timestamp?;
            final inicioB =
                dataB['inicioEm'] as Timestamp?;

            if (inicioA == null && inicioB == null) {
              return 0;
            }

            if (inicioA == null) return 1;
            if (inicioB == null) return -1;

            return inicioB.compareTo(inicioA);
          });

          if (viagensFiltradas.isEmpty) {
            return const Center(
              child: Text(
                'Ainda não existem viagens registadas.',
              ),
            );
          }

          double totalKm = 0;
          double totalLitros = 0;

          for (final viagem in viagensFiltradas) {
            final data =
                viagem.data() as Map<String, dynamic>;

            final km =
                (data['kmPercorridos'] as num?)
                    ?.toDouble();

            final litros =
                (data['litrosGasoleo'] as num?)
                    ?.toDouble();
if (km != null) {
  totalKm += km;
}

if (litros != null) {
  totalLitros += litros;
}
}

          final consumoMedio =
              totalKm > 0
                  ? (totalLitros / totalKm) * 100
                  : 0.0;

          return Column(
            children: [
                Padding(
  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
  child: DropdownButtonFormField<String>(
    initialValue: rotaSelecionada,
    decoration: const InputDecoration(
      labelText: 'Filtrar por rota',
      border: OutlineInputBorder(),
      prefixIcon: Icon(Icons.route),
    ),
    items: [
      const DropdownMenuItem<String>(
        value: null,
        child: Text('Todas as rotas'),
      ),
      ...rotas.map(
        (rota) => DropdownMenuItem<String>(
          value: rota,
          child: Text(rota),
        ),
      ),
    ],
    onChanged: (valor) {
      setState(() {
        rotaSelecionada = valor;
      });
    },
  ),
),
Padding(
  padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
  child: DropdownButtonFormField<String>(
    initialValue: motoristaSelecionado,
    decoration: const InputDecoration(
      labelText: 'Filtrar por motorista',
      border: OutlineInputBorder(),
      prefixIcon: Icon(Icons.person),
    ),
    items: [
      const DropdownMenuItem<String>(
        value: null,
        child: Text('Todos os motoristas'),
      ),
      ...motoristas.map(
        (motorista) => DropdownMenuItem<String>(
          value: motorista,
          child: Text(motorista),
        ),
      ),
    ],
    onChanged: (valor) {
      setState(() {
        motoristaSelecionado = valor;
      });
    },
  ),
),

const SizedBox(height: 8),
Padding(
  padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
  child: DropdownButtonFormField<String>(
    initialValue: matriculaSelecionada,
    decoration: const InputDecoration(
      labelText: 'Filtrar por matrícula',
      border: OutlineInputBorder(),
      prefixIcon: Icon(Icons.local_shipping),
    ),
    items: [
      const DropdownMenuItem<String>(
        value: null,
        child: Text('Todas as matrículas'),
      ),
      ...matriculas.map(
        (matricula) => DropdownMenuItem<String>(
          value: matricula,
          child: Text(matricula),
        ),
      ),
    ],
    onChanged: (valor) {
      setState(() {
        matriculaSelecionada = valor;
      });
    },
  ),
),
Padding(
  padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
  child: Wrap(
    spacing: 12,
    runSpacing: 12,
    children: [
      OutlinedButton.icon(
        onPressed: () async {
          final data = await showDatePicker(
            context: context,
            initialDate: dataInicial ?? DateTime.now(),
            firstDate: DateTime(2020),
            lastDate: DateTime(2100),
          );

          if (data != null) {
            setState(() {
              dataInicial = data;
            });
          }
        },
        icon: const Icon(Icons.calendar_today),
        label: Text(
          dataInicial == null
              ? 'Data inicial'
              : '${dataInicial!.day.toString().padLeft(2, '0')}/'
                  '${dataInicial!.month.toString().padLeft(2, '0')}/'
                  '${dataInicial!.year}',
        ),
      ),
      OutlinedButton.icon(
        onPressed: () async {
          final data = await showDatePicker(
            context: context,
            initialDate: dataFinal ?? DateTime.now(),
            firstDate: DateTime(2020),
            lastDate: DateTime(2100),
          );

          if (data != null) {
            setState(() {
              dataFinal = data;
            });
          }
        },
        icon: const Icon(Icons.event),
        label: Text(
          dataFinal == null
              ? 'Data final'
              : '${dataFinal!.day.toString().padLeft(2, '0')}/'
                  '${dataFinal!.month.toString().padLeft(2, '0')}/'
                  '${dataFinal!.year}',
        ),
      ),
      TextButton.icon(
        onPressed: () {
          setState(() {
            dataInicial = null;
            dataFinal = null;
          });
        },
        icon: const Icon(Icons.clear),
        label: const Text('Limpar datas'),
      ),
      FilledButton.tonalIcon(
  onPressed: () {
    setState(() {
      rotaSelecionada = null;
      motoristaSelecionado = null;
      matriculaSelecionada = null;
      dataInicial = null;
      dataFinal = null;
    });
  },
  icon: const Icon(Icons.filter_alt_off),
  label: const Text('Limpar todos os filtros'),
),
    ],
  ),
),
Padding(
  padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
  child: SizedBox(
    width: double.infinity,
    child: FilledButton.icon(
      onPressed: viagensFiltradas.isEmpty
          ? null
          : () => exportarExcel(viagensFiltradas),
      icon: const Icon(Icons.table_view),
      label: const Text('EXPORTAR EXCEL'),
    ),
  ),
),
const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    _resumoCard(
                      icon: Icons.route,
                      titulo: 'Total de km',
                      valor:
                          '${totalKm.toStringAsFixed(0)} km',
                    ),
                    _resumoCard(
                      icon: Icons.local_gas_station,
                      titulo: 'Total de litros',
                      valor:
                          '${totalLitros.toStringAsFixed(1)} L',
                    ),
                    _resumoCard(
                      icon: Icons.speed,
                      titulo: 'Consumo médio',
                      valor:
                          '${consumoMedio.toStringAsFixed(2)} L/100 km',
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    20,
                    0,
                    20,
                    20,
                  ),
                  itemCount: viagensFiltradas.length,
                  separatorBuilder: (_, index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final data =
    viagensFiltradas[index].data()
        as Map<String, dynamic>;

                    final motorista =
                        data['motoristaNome']
                                ?.toString() ??
                            'Sem nome';

                    final rota =
                        data['rota']?.toString() ?? '-';

                    final matricula =
                        data['matricula']
                                ?.toString() ??
                            '-';
final inicioViagem = data['inicioEm'] as Timestamp?;

final dataHora = inicioViagem == null
    ? '-'
    : '${inicioViagem.toDate().day.toString().padLeft(2, '0')}/'
        '${inicioViagem.toDate().month.toString().padLeft(2, '0')}/'
        '${inicioViagem.toDate().year} '
        '${inicioViagem.toDate().hour.toString().padLeft(2, '0')}:'
        '${inicioViagem.toDate().minute.toString().padLeft(2, '0')}';
                    final kmInicial =
                        data['kmInicial']
                                ?.toString() ??
                            '-';

                    final kmFinal =
                        data['kmFinal']
                                ?.toString() ??
                            '-';

                    final km =
                        (data['kmPercorridos'] as num?)
                            ?.toDouble();

                    final litros =
                        (data['litrosGasoleo'] as num?)
                            ?.toDouble();

                    final estado =
                        data['estado']?.toString() ?? '-';

                    final consumo =
                        litros != null &&
                                km != null &&
                                km > 0
                            ? (litros / km) * 100
                            : null;
final stops =
    data['stops']?.toString() ?? '-';

final undels =
    data['undels']?.toString() ?? '-';

final motivoUndel =
    data['motivoUndel']?.toString() ?? '-';
                    final concluida =
                        estado == 'concluida';

                    return Card(
                      child: Padding(
                        padding:
                            const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.person,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    motorista,
                                    style:
                                        const TextStyle(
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
                            Text('Rota: $rota'),
                            const SizedBox(height: 7),

Text(
  'Data: $dataHora',
),
                            const SizedBox(height: 7),

                            Text(
                              'Matrícula: $matricula',
                            ),
                            const SizedBox(height: 7),
                            Text(
                              'Km iniciais: $kmInicial',
                            ),
                            const SizedBox(height: 7),
                            Text(
                              'Km finais: $kmFinal',
                            ),
                            const SizedBox(height: 7),
                            Text(
                              'Km percorridos: ${km?.toStringAsFixed(0) ?? '-'}',
                              style: const TextStyle(
                                fontWeight:
                                    FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 7),
                            Text(
                              'Litros abastecidos: ${litros?.toStringAsFixed(1) ?? '-'} L',
                            ),
                            const SizedBox(height: 7),

Text(
  'STOPS: $stops',
),

const SizedBox(height: 7),

Text(
  "UNDEL'S: $undels",
),

const SizedBox(height: 7),

Text(
  'MOTIVO UNDEL: $motivoUndel',
),
                            const SizedBox(height: 7),
                            Text(
                              'Consumo: ${consumo?.toStringAsFixed(2) ?? '-'} L/100 km',
                              style: const TextStyle(
                                fontWeight:
                                    FontWeight.bold,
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

  Widget _resumoCard({
    required IconData icon,
    required String titulo,
    required String valor,
  }) {
    return SizedBox(
      width: 230,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Icon(
                icon,
                size: 32,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(titulo),
                    const SizedBox(height: 4),
                    Text(
                      valor,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}