import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';

class NovoMotoristaPage extends StatefulWidget {
  const NovoMotoristaPage({super.key});

  @override
  State<NovoMotoristaPage> createState() => _NovoMotoristaPageState();
}

class _NovoMotoristaPageState extends State<NovoMotoristaPage> {
  final nomeController = TextEditingController();
  final utilizadorController = TextEditingController();
  final passwordController = TextEditingController();

  bool ativo = true;
  bool guardarEmCurso = false;
  bool utilizadorAlteradoManualmente = false;
  bool esconderPassword = true;

  String removerAcentos(String texto) {
    const comAcento = 'áàãâäéèêëíìîïóòõôöúùûüçÁÀÃÂÄÉÈÊËÍÌÎÏÓÒÕÔÖÚÙÛÜÇ';
    const semAcento = 'aaaaaeeeeiiiiooooouuuucAAAAAEEEEIIIIOOOOOUUUUC';

    var resultado = texto;

    for (var i = 0; i < comAcento.length; i++) {
      resultado = resultado.replaceAll(
        comAcento[i],
        semAcento[i],
      );
    }

    return resultado;
  }

  String gerarUtilizador(String nome) {
    final limpo = removerAcentos(nome)
        .toLowerCase()
        .trim()
        .replaceAll(RegExp(r'[^a-z0-9 ]'), '')
        .replaceAll(RegExp(r'\s+'), ' ');

    if (limpo.isEmpty) {
      return '';
    }

    final partes = limpo.split(' ');

    if (partes.length == 1) {
      return partes.first;
    }

    return '${partes.first}.${partes.last}';
  }

  void atualizarUtilizador(String nome) {
    if (utilizadorAlteradoManualmente) {
      return;
    }

    utilizadorController.text = gerarUtilizador(nome);
  }

  Future<bool> utilizadorExiste(String utilizador) async {
    final resultado = await FirebaseFirestore.instance
        .collection('motoristas')
        .where('utilizador', isEqualTo: utilizador)
        .limit(1)
        .get();

    return resultado.docs.isNotEmpty;
  }

  Future<void> guardar() async {
    final nome = nomeController.text.trim();
    final utilizador = utilizadorController.text
        .trim()
        .toLowerCase();

    final password = passwordController.text;

    if (nome.isEmpty) {
      mostrarErro('Introduza o nome do motorista.');
      return;
    }

    if (utilizador.isEmpty) {
      mostrarErro('Introduza o utilizador.');
      return;
    }

    if (!RegExp(r'^[a-z0-9._]+$').hasMatch(utilizador)) {
      mostrarErro(
        'O utilizador só pode conter letras, números, ponto e underscore.',
      );
      return;
    }

    if (password.length < 6) {
      mostrarErro(
        'A palavra-passe deve ter pelo menos 6 caracteres.',
      );
      return;
    }

    setState(() {
      guardarEmCurso = true;
    });

    FirebaseApp? appSecundaria;

    try {
      if (await utilizadorExiste(utilizador)) {
        mostrarErro('Este utilizador já existe.');
        return;
      }

      // O motorista não precisa de conhecer este e-mail.
      // Serve apenas internamente para o Firebase Authentication.
      final emailTecnico = '$utilizador@vmm.local';

      final nomeApp =
          'criacao_motorista_${DateTime.now().microsecondsSinceEpoch}';

      appSecundaria = await Firebase.initializeApp(
        name: nomeApp,
        options: DefaultFirebaseOptions.currentPlatform,
      );

      final authSecundario = FirebaseAuth.instanceFor(
        app: appSecundaria,
      );

      final credencial =
          await authSecundario.createUserWithEmailAndPassword(
        email: emailTecnico,
        password: password,
      );

      final uid = credencial.user!.uid;

      await FirebaseFirestore.instance
          .collection('motoristas')
          .doc(uid)
          .set({
        'nome': nome,
        'utilizador': utilizador,
        'emailTecnico': emailTecnico,
        'tipo': 'Motorista',
        'ativo': ativo,
        'criadoEm': FieldValue.serverTimestamp(),
      });

      await authSecundario.signOut();

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Motorista criado com sucesso.',
          ),
        ),
      );

      Navigator.of(context).pop();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        mostrarErro('Este utilizador já possui uma conta.');
      } else if (e.code == 'weak-password') {
        mostrarErro('A palavra-passe é demasiado simples.');
      } else {
        mostrarErro(
          'Não foi possível criar o login do motorista.',
        );
      }
  
    } catch (e) {
      mostrarErro(
        'Erro ao guardar: $e',
      );
    } finally {
      if (appSecundaria != null) {
        unawaited(appSecundaria.delete());
      }

      if (mounted) {
        setState(() {
          guardarEmCurso = false;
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
    nomeController.dispose();
    utilizadorController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Novo motorista'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 600,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Dados do motorista',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'O utilizador é sugerido automaticamente a partir do nome.',
                ),
                const SizedBox(height: 28),

                TextField(
                  controller: nomeController,
                  textCapitalization: TextCapitalization.words,
                  onChanged: atualizarUtilizador,
                  decoration: const InputDecoration(
                    labelText: 'Nome',
                    hintText: 'Ex.: André Palas',
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 18),

                TextField(
                  controller: utilizadorController,
                  onChanged: (_) {
                    utilizadorAlteradoManualmente = true;
                  },
                  decoration: const InputDecoration(
                    labelText: 'Utilizador',
                    hintText: 'andre.palas',
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 18),

                TextField(
                  controller: passwordController,
                  obscureText: esconderPassword,
                  decoration: InputDecoration(
                    labelText: 'Palavra-passe inicial',
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          esconderPassword =
                              !esconderPassword;
                        });
                      },
                      icon: Icon(
                        esconderPassword
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Motorista ativo'),
                  subtitle: const Text(
                    'Se estiver inativo, não deverá utilizar a aplicação.',
                  ),
                  value: ativo,
                  onChanged: (valor) {
                    setState(() {
                      ativo = valor;
                    });
                  },
                ),

                const SizedBox(height: 28),

                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed:
                        guardarEmCurso ? null : guardar,
                    icon: guardarEmCurso
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.save),
                    label: Text(
                      guardarEmCurso
                          ? 'A guardar...'
                          : 'GUARDAR MOTORISTA',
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