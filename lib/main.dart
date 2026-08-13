import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'motoristas_page.dart';
import 'firebase_options.dart';
import 'carrinhas_page.dart';
import 'minha_carrinha_page.dart' as minha_carrinha;
import 'rotas_page.dart';
import 'iniciar_viagem_page.dart';
import 'terminar_viagem_page.dart';
import 'minhas_viagens_page.dart';
import 'relatorios_page.dart';
import 'avarias_page.dart';
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const VmmFrotaApp());
}

class VmmFrotaApp extends StatelessWidget {
  const VmmFrotaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'VMM Frota',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF0E6F86),
      ),
      home: const LoginPage(),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
 final emailController = TextEditingController();
final passwordController = TextEditingController();


  bool loading = false;
  String? errorMessage;

  Future<void> login() async {
    final entrada = emailController.text.trim().toLowerCase();

final email = entrada.contains('@')
    ? entrada
    : '$entrada@vmm.local';

final password = passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      setState(() {
        errorMessage = 'Preencha o e-mail e a palavra-passe.';
      });
      return;
    }

    setState(() {
      loading = true;
      errorMessage = null;
    });

    try {
      final credential =
          await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = credential.user!.uid;

      final doc = await FirebaseFirestore.instance
          .collection('motoristas')
          .doc(uid)
          .get();

      if (!mounted) return;

      if (!doc.exists) {
        setState(() {
          errorMessage = 'Utilizador sem perfil no sistema.';
        });
        return;
      }

      final data = doc.data()!;

      final nome = data['nome']?.toString() ?? '';
      final tipo = data['tipo']?.toString() ?? '';

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => HomePage(
            nome: nome,
            tipo: tipo,
          ),
        ),
      );
    } on FirebaseAuthException {
      if (!mounted) return;

      setState(() {
        errorMessage = 'E-mail ou palavra-passe incorretos.';
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'Não foi possível iniciar sessão.';
      });
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SizedBox(
          width: 400,
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.local_shipping,
                  size: 72,
                ),
                const SizedBox(height: 20),
                const Text(
                  'VMM Frota',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 36),
                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'E-mail',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  onSubmitted: (_) => login(),
                  decoration: const InputDecoration(
                    labelText: 'Palavra-passe',
                    border: OutlineInputBorder(),
                  ),
                ),
                if (errorMessage != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    errorMessage!,
                    style: const TextStyle(
                      color: Colors.red,
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: loading ? null : login,
                    child: loading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : const Text('ENTRAR'),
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

class HomePage extends StatelessWidget {
  final String nome;
  final String tipo;

  const HomePage({
    super.key,
    required this.nome,
    required this.tipo,
  });

  Future<void> logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();

    if (!context.mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => const LoginPage(),
      ),
    );
  }

 Widget dashboardCard({
  required BuildContext context,
  required IconData icon,
  required String titulo,
  required String subtitulo,
}) {
  return SizedBox(
    width: 260,
    height: 150,
    child: Card(
      child: InkWell(
        onTap: () {
          if (titulo == 'Motoristas') {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const MotoristasPage(),
              ),
            );
            return;
          }

          if (titulo == 'Carrinhas') {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const CarrinhasPage(),
              ),
            );
            return;
          }
if (titulo == 'Carrinhas') {
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => const CarrinhasPage(),
    ),
  );
  return;
}
if (titulo == 'Rotas') {
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => const RotasPage(),
    ),
  );
  return;
}
if (titulo == 'Minha carrinha') {
  Navigator.of(context).push(
    MaterialPageRoute(
     builder: (_) => const minha_carrinha.MinhaCarrinhaPage(),
    ),
  );
  return;
}
if (titulo == 'Iniciar viagem') {
  Navigator.of(context).push(
    MaterialPageRoute(
    builder: (_) => PaginaIniciarViagem( 
  motoristaNome: nome,
),
      ),
  );
  return;
}
if (titulo == 'Terminar viagem') {
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => const PaginaTerminarViagem(),
    ),
  );
  return;
}
if (titulo == 'Minhas viagens') {
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => const PaginaMinhasViagens(),
    ),
  );
  return;
}
if (titulo == 'Minhas viagens') {
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => const PaginaMinhasViagens(),
    ),
  );
  return;
}
if (titulo == 'Relatórios') {
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => const PaginaRelatorios(),
    ),
  );
  return;
}
if (titulo == 'Avarias') {
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => const PaginaAvarias(),
    ),
  );
  return;
}
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('$titulo - módulo em desenvolvimento'),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                icon,
                size: 36,
                color: const Color(0xFF0E6F86),
              ),
              const Spacer(),
              Text(
                titulo,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(subtitulo),
            ],
          ),
        ),
      ),
    ),
  );
}

@override
Widget build(BuildContext context) {
  final isAdmin = tipo == 'Administrador';

  return Scaffold(
    appBar: AppBar(
      title: const Text(
        'VMM Frota',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      actions: [
        IconButton(
          tooltip: 'Terminar sessão',
          onPressed: () => logout(context),
          icon: const Icon(Icons.logout),
        ),
        const SizedBox(width: 12),
      ],
    ),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1150),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Olá, $nome',
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                tipo,
                style: const TextStyle(fontSize: 17),
              ),
              const SizedBox(height: 32),

              if (isAdmin)
                Wrap(
                  spacing: 20,
                  runSpacing: 20,
                  children: [
                    dashboardCard(
                      context: context,
                      icon: Icons.people,
                      titulo: 'Motoristas',
                      subtitulo: 'Adicionar e editar motoristas',
                    ),
                    dashboardCard(
                      context: context,
                      icon: Icons.local_shipping,
                      titulo: 'Carrinhas',
                      subtitulo: 'Matrículas e QR Codes',
                    ),
                    dashboardCard(
                      context: context,
                      icon: Icons.route,
                      titulo: 'Rotas',
                      subtitulo: 'Adicionar e alterar rotas',
                    ),
                    dashboardCard(
                      context: context,
                      icon: Icons.alt_route,
                      titulo: 'Viagens',
                      subtitulo: 'Consultar todas as viagens',
                    ),
                    dashboardCard(
                      context: context,
                      icon: Icons.bar_chart,
                      titulo: 'Relatórios',
                      subtitulo: 'Km, litros e estatísticas',
                    ),
                    dashboardCard(
  context: context,
  icon: Icons.build,
  titulo: 'Avarias',
  subtitulo: 'Consultar e gerir avarias',
),
                  ],
                )
              else
                Wrap(
                  spacing: 20,
                  runSpacing: 20,
                  children: [
                    dashboardCard(
                      context: context,
                      icon: Icons.local_shipping,
                      titulo: 'Minha carrinha',
                      subtitulo: 'Consultar carrinha atribuída',
                    ),
                    dashboardCard(
                      context: context,
                      icon: Icons.route,
                      titulo: 'Minha rota',
                      subtitulo: 'Consultar rota atribuída',
                    ),
                    dashboardCard(
                      context: context,
                      icon: Icons.play_circle,
                      titulo: 'Iniciar viagem',
                      subtitulo: 'Registar uma nova viagem',
                    ),
                    dashboardCard(
  context: context,
  icon: Icons.stop_circle,
  titulo: 'Terminar viagem',
  subtitulo: 'Registar km finais da viagem',
),
                    dashboardCard(
                      context: context,
                      icon: Icons.history,
                      titulo: 'Minhas viagens',
                      subtitulo: 'Consultar o meu histórico',
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
}