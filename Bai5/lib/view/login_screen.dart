import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/user_provider.dart';
import 'v_sinhvien.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  int _selectedTab = 1;
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _showSnack(String msg, {Color bg = Colors.black}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(children: [
          const Icon(Icons.info_outline, color: Colors.white, size: 16),
          const SizedBox(width: 8),
          Expanded(child: Text(msg, style: const TextStyle(color: Colors.white))),
        ]),
        backgroundColor: bg,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.only(
          bottom: MediaQuery.of(context).size.height - 120,
          left: 16,
          right: 16,
        ),
      ),
    );
  }

  Future<void> _onSignIn() async {
    final provider = context.read<UserProvider>();
    provider.clearError();
    final ok = await provider.login(_emailCtrl.text.trim(), _passCtrl.text);
    if (!mounted) return;
    if (ok) {
      _showSnack('Đăng nhập thành công', bg: Colors.green);
      await Future.delayed(const Duration(milliseconds: 600));
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const SinhVienScreen()),
      );
    } else {
      _showSnack(provider.errorMessage ?? 'Đăng nhập thất bại');
    }
  }

  Future<void> _onRegister() async {
    final provider = context.read<UserProvider>();
    provider.clearError();
    final ok = await provider.register(_emailCtrl.text.trim(), _passCtrl.text);
    if (!mounted) return;
    if (ok) {
      _showSnack('Đăng ký thành công, vui lòng đăng nhập', bg: Colors.green);
      setState(() => _selectedTab = 0);
    } else {
      _showSnack(provider.errorMessage ?? 'Đăng ký thất bại');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: _buildAppBar(),
      body: Stack(
        children: [
          _buildBackground(),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: _buildCard(),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return PreferredSize(
      preferredSize: const Size.fromHeight(56),
      child: Container(
        decoration: const BoxDecoration(
          color: Color(0xFFFFD000),
          border: Border(bottom: BorderSide(color: Colors.black, width: 2)),
        ),
        child: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('😊', style: TextStyle(fontSize: 22)),
              SizedBox(width: 8),
              Text(
                'HELLO!',
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.w900,
                  fontSize: 22,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          centerTitle: true,
        ),
      ),
    );
  }

  Widget _buildBackground() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFF8E8F8),
            Color(0xFFE8E0F8),
            Color(0xFFF8E0E8),
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            bottom: -40,
            left: -40,
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.pink.withOpacity(0.35),
              ),
            ),
          ),
          Positioned(
            top: 60,
            right: -30,
            child: Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.purple.withOpacity(0.25),
              ),
            ),
          ),
          Positioned(
            top: 10,
            right: 30,
            child: Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFFC0004A),
              ),
              child: const Center(
                child: Text('✦', style: TextStyle(color: Colors.white, fontSize: 22)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.black, width: 2.5),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(2, 4))],
      ),
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      child: _selectedTab == 0 ? _buildSignInContent() : _buildRegisterContent(),
    );
  }

  Widget _buildSignInContent() {
    return Consumer<UserProvider>(
      builder: (_, provider, __) => Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFFE8D8F8),
            ),
            child: const Icon(Icons.login, color: Color(0xFF6B21A8), size: 32),
          ),
          const SizedBox(height: 16),
          const Text(
            'WELCOME BACK',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Colors.black, letterSpacing: 1),
          ),
          const SizedBox(height: 6),
          const Text(
            'Enter your credentials to access your account.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey, fontSize: 13),
          ),
          const SizedBox(height: 24),
          _buildLabel('EMAIL ADDRESS'),
          const SizedBox(height: 6),
          _buildTextField(
            controller: _emailCtrl,
            hint: 'name@example.com',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 16),
          const Align(alignment: Alignment.centerLeft, child: Text('PASSWORD', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, letterSpacing: 0.8))),
          const SizedBox(height: 6),
          _buildPasswordField(),
          const SizedBox(height: 24),
          _buildActionRow(provider, isSignIn: true),
          const SizedBox(height: 20),
          _buildDivider(),
          const SizedBox(height: 12),

        ],
      ),
    );
  }

  Widget _buildRegisterContent() {
    return Consumer<UserProvider>(
      builder: (_, provider, __) => Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFFE8D8F8),
            ),
            child: const Icon(Icons.person_add, color: Color(0xFF6B21A8), size: 32),
          ),
          const SizedBox(height: 16),
          const Text(
            'CREATE ACCOUNT',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Colors.black, letterSpacing: 1),
          ),
          const SizedBox(height: 6),
          const Text(
            'Join the club and start your journey!',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey, fontSize: 13),
          ),
          const SizedBox(height: 24),
          _buildLabel('EMAIL ADDRESS'),
          const SizedBox(height: 6),
          _buildTextField(
            controller: _emailCtrl,
            hint: 'name@example.com',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 16),
          _buildLabel('PASSWORD'),
          const SizedBox(height: 6),
          _buildPasswordField(),
          const SizedBox(height: 24),
          _buildActionRow(provider, isSignIn: false),
          const SizedBox(height: 20),
          _buildDivider(),
          const SizedBox(height: 12),

        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12, letterSpacing: 0.8),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
        prefixIcon: Icon(icon, color: Colors.grey, size: 20),
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: const BorderSide(color: Colors.grey),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: const BorderSide(color: Colors.black, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildPasswordField() {
    return TextField(
      controller: _passCtrl,
      obscureText: _obscure,
      decoration: InputDecoration(
        hintText: 'Value',
        hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
        prefixIcon: const Icon(Icons.lock_outline, color: Colors.grey, size: 20),
        suffixIcon: IconButton(
          icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility, color: Colors.grey, size: 20),
          onPressed: () => setState(() => _obscure = !_obscure),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: const BorderSide(color: Colors.grey),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: const BorderSide(color: Colors.black, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildActionRow(UserProvider provider, {required bool isSignIn}) {
    final loading = provider.isLoading;
    return Row(
      children: [
        Expanded(
          child: isSignIn
              ? ElevatedButton(
                  onPressed: loading ? null : _onSignIn,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFD000),
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    elevation: 0,
                    side: const BorderSide(color: Colors.black, width: 1.5),
                  ),
                  child: loading
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('SIGN IN', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1)),
                )
              : OutlinedButton(
                  onPressed: loading ? null : () => setState(() => _selectedTab = 0),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: BorderSide(color: Colors.grey.shade400, width: 1.5),
                  ),
                  child: const Text('SIGN IN', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1)),
                ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: isSignIn
              ? OutlinedButton(
                  onPressed: loading ? null : () => setState(() => _selectedTab = 1),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: BorderSide(color: Colors.grey.shade400, width: 1.5),
                  ),
                  child: const Text('REGISTER', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1)),
                )
              : ElevatedButton(
                  onPressed: loading ? null : _onRegister,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFD000),
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    elevation: 0,
                    side: const BorderSide(color: Colors.black, width: 1.5),
                  ),
                  child: loading
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('REGISTER', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1)),
                ),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Row(
      children: List.generate(
        30,
        (i) => Expanded(
          child: Container(
            height: 1.5,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            color: i.isEven ? Colors.grey.shade400 : Colors.transparent,
          ),
        ),
      ),
    );
  }


  Widget _buildBottomNav() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.black, width: 1.5)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 32),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(index: 0, icon: Icons.login, label: 'LOGIN'),
              _buildNavItem(index: 1, icon: Icons.person_add, label: 'SIGN UP'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({required int index, required IconData icon, required String label}) {
    final active = _selectedTab == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedTab = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: active ? const Color(0xFFFFD000) : Colors.transparent,
          borderRadius: BorderRadius.circular(30),
          border: active ? Border.all(color: Colors.black, width: 1.5) : null,
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: Colors.black87),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: active ? FontWeight.w800 : FontWeight.w500,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}