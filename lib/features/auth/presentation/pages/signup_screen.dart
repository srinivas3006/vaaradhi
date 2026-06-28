import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/state/auth_cubit.dart';
import '../../../../core/widgets/location_selection_sheet.dart';
import '../../../../core/utils/device_info_util.dart';
import '../../data/models/token_request_model.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  
  String _selectedLanguage = 'te';
  
  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _submit() async {
    if (_formKey.currentState!.validate()) {
      final authCubit = context.read<AuthCubit>();
      final deviceInfo = await DeviceInfoUtil.getDeviceInfo();
      
      String? fcm = 'unknown';
      try {
        if (!kIsWeb) {
          fcm = await FirebaseMessaging.instance.getToken() ?? 'unknown';
        }
      } catch (_) {}
      
      final payload = RegisterPayload(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        passwordConfirm: _confirmPasswordController.text,
        fullName: _nameController.text.trim(),
        preferredLanguage: _selectedLanguage,
        deviceId: deviceInfo.deviceId,
        deviceName: deviceInfo.deviceName,
        deviceType: deviceInfo.deviceType,
        fcmToken: fcm,
      );

      await authCubit.register(payload);
      
      if (mounted) {
        if (authCubit.state.error != null) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(authCubit.state.error!)));
        } else if (authCubit.state.isLoggedIn) {
          LocationSelectionSheet.show(
            context,
            isDismissible: false, // Force selection on registration
            onLocationSelected: () {
              Navigator.pushNamedAndRemoveUntil(context, '/main', (route) => false);
            },
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final orangeThemeColor = const Color(0xFFFF5A00);
    final authState = context.watch<AuthCubit>().state;

    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: orangeThemeColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.campaign, color: Colors.white, size: 36),
                ),
                const SizedBox(height: 24),
                
                const Text(
                  "కొత్త ఖాతాను సృష్టించండి",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black),
                ),
                const SizedBox(height: 8),
                Text(
                  "మీ ప్రాంతీయ వార్తల కోసం రిజిస్టర్ అవ్వండి\nవారధి వార్తా ప్రతినిధిగా మారండి!",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, height: 1.4, color: Colors.grey[600], fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 32),

                Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("పూర్తి పేరు (Full Name)", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _nameController,
                        decoration: _inputDecoration(hint: "మీ పేరును నమోదు చేయండి", icon: Icons.person_outline),
                        validator: (value) => (value == null || value.isEmpty) ? 'Required field' : null,
                      ),
                      const SizedBox(height: 20),
                      
                      const Text("ఇమెయిల్ (Email)", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: _inputDecoration(hint: "మీ ఇమెయిల్ నమోదు చేయండి", icon: Icons.email_outlined),
                        validator: (value) => (value == null || !value.contains('@')) ? 'Valid Email required' : null,
                      ),
                      const SizedBox(height: 20),

                      const Text("భాష (Preferred Language)", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedLanguage,
                        decoration: const InputDecoration(
                          labelText: 'Preferred Language',
                          prefixIcon: Icon(Icons.language),
                          border: OutlineInputBorder(),
                        ),
                        items: const [  DropdownMenuItem(value: 'en', child: Text('English')),
                          DropdownMenuItem(value: 'hi', child: Text('हिंदी (Hindi)')),
                          DropdownMenuItem(value: 'te', child: Text('తెలుగు (Telugu)')),
                        ],
                        onChanged: (val) => setState(() => _selectedLanguage = val ?? 'te'),
                      ),
                      const SizedBox(height: 20),
                      
                      const Text("పాస్వర్డ్ (Password)", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: _inputDecoration(hint: "పాస్వర్డ్ నమోదు చేయండి", icon: Icons.lock_outline),
                        validator: (value) => (value == null || value.length < 6) ? 'Minimum 6 characters' : null,
                      ),
                      const SizedBox(height: 20),

                      const Text("పాస్వర్డ్ నిర్ధారించండి (Confirm Password)", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _confirmPasswordController,
                        obscureText: true,
                        decoration: _inputDecoration(hint: "మళ్లీ పాస్వర్డ్ నమోదు చేయండి", icon: Icons.lock_outline),
                        validator: (value) => (value != _passwordController.text) ? 'Passwords must match' : null,
                      ),

                      const SizedBox(height: 32),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: orangeThemeColor,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          onPressed: authState.isLoading ? null : _submit,
                          child: authState.isLoading 
                              ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                              : const Text("రిజిస్టర్ (Register)", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({required String hint, required IconData icon}) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: Colors.grey[400]),
      hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
      contentPadding: const EdgeInsets.symmetric(vertical: 14),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey[300]!)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey[300]!)),
    );
  }
}
