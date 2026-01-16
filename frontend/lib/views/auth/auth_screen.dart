import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_service.dart';
import '../../widgets/custom_input.dart';
import '../../widgets/primary_button.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen>
    with SingleTickerProviderStateMixin {
  bool _isLoading = false;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 80),
            Image.network(
              'https://logos-world.net/wp-content/uploads/2022/03/AW-Logo.png',
              height: 80,
            ),
            const SizedBox(height: 20),
            Text(
              "AW Store Mobile",
              style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.orange.shade900,
              ),
            ),
            const SizedBox(height: 30),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: TabBar(
                controller: _tabController,
                indicatorColor: Colors.orange.shade800,
                labelColor: Colors.orange.shade800,
                unselectedLabelColor: Colors.grey,
                labelStyle: GoogleFonts.poppins(fontWeight: FontWeight.bold),
                tabs: const [
                  Tab(text: "LOGIN"),
                  Tab(text: "REGISTER"),
                ],
              ),
            ),

            SizedBox(
              height: 500,
              child: TabBarView(
                controller: _tabController,
                children: [_buildLoginForm(), _buildRegisterForm()],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginForm() {
    final emailController = TextEditingController();
    final passwordController = TextEditingController();

    return Padding(
      padding: const EdgeInsets.all(30),
      child: Column(
        children: [
          CustomInput(
            controller: emailController,
            label: "Email",
            icon: Icons.email_outlined,
          ),
          const SizedBox(height: 20),
          CustomInput(
            controller: passwordController,
            label: "Password",
            icon: Icons.lock_outline,
            isPassword: true,
          ),
          const SizedBox(height: 40),
          PrimaryButton(
            label: "Masuk Sekarang",
            isLoading: _isLoading,
            onPressed: () =>
                _loginLogic(emailController.text, passwordController.text),
          ),
        ],
      ),
    );
  }

  Widget _buildRegisterForm() {
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final passwordController = TextEditingController();

    return Padding(
      padding: const EdgeInsets.all(30),
      child: Column(
        children: [
          CustomInput(
            controller: nameController,
            label: "Nama Lengkap",
            icon: Icons.person_outline,
          ),
          const SizedBox(height: 20),
          CustomInput(
            controller: emailController,
            label: "Email",
            icon: Icons.email_outlined,
          ),
          const SizedBox(height: 20),
          CustomInput(
            controller: passwordController,
            label: "Password",
            icon: Icons.lock_outline,
            isPassword: true,
          ),
          const SizedBox(height: 40),
          PrimaryButton(
            label: "Daftar Akun",
            isLoading: _isLoading,
            onPressed: () => _registerLogic(
              nameController.text,
              emailController.text,
              passwordController.text,
            ),
          ),
        ],
      ),
    );
  }

  void _loginLogic(String email, String pass) async {
    if (email.isEmpty || pass.isEmpty) {
      _showError("Email dan Password wajib diisi");
      return;
    }

    setState(() => _isLoading = true);

    print('Login with $email and $pass');
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final res = await auth.login(email.toLowerCase().trim(), pass);
    print('Login result: $res');

    setState(() => _isLoading = false);

    if (res == "SUCCESS") {
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      _showError(res);
    }
  }

  void _registerLogic(String name, String email, String pass) async {
    if (name.isEmpty || email.isEmpty || pass.length < 6) {
      _showError("Lengkapi data & password minimal 6 karakter");
      return;
    }

    setState(() => _isLoading = true);

    final cleanEmail = email.toLowerCase().trim();

    final res = await ApiService().register(name, cleanEmail, pass);

    setState(() => _isLoading = false);

    if (res == "true") {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Registrasi Berhasil! Silakan Login"),
          backgroundColor: Colors.green,
        ),
      );
      _tabController.animateTo(0);
    } else {
      _showError(res);
    }
  }

  void _showError(String msg, {String? res}) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(res ?? msg)));
  }
}
