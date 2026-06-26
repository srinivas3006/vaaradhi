import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:varadhi/core/state/auth_cubit.dart';


class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _showOtpScreen = false;
  
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final List<TextEditingController> _otpControllers = List.generate(4, (_) => TextEditingController());

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    for (var c in _otpControllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _verifyAndSubmitOtp() async {
    // Verify input fields are populated
    String otp = _otpControllers.map((c) => c.text).join();
    if (otp.length == 4) {
      // Upstream State Persistence Update
      await context.read<AuthCubit>().register(
        '${_phoneController.text}@varadhi.app', 
        'varadhi123', 
        _nameController.text, 
        _phoneController.text,
      );
      
      if (mounted) {
        final authState = context.read<AuthCubit>().state;
        if (authState.error != null) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(authState.error!)));
        } else {
          Navigator.pop(context);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final orangeThemeColor = const Color(0xFFFF5A00);

    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Branded Platform Icon Anchor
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
                
                // Prominent Call-to-Action Localization Headers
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

                if (!_showOtpScreen) ...[
                  // REGISTRATION MODE TREE (Form Entry fields)
                  Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("పూర్తి పేరు", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _nameController,
                          decoration: _inputDecoration(hint: "మీ పేరును నమోదు చేయండి", icon: Icons.person_outline),
                        ),
                        const SizedBox(height: 20),
                        const Text("మొబైల్ సంఖ్య", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: _inputDecoration(hint: "మీ మొబైల్ నంబర్ ఇక్కడ ఇవ్వండి", icon: Icons.phone_android_outlined),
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
                            onPressed: () {
                              if (_nameController.text.isNotEmpty && _phoneController.text.isNotEmpty) {
                                setState(() => _showOtpScreen = true);
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all fields')));
                              }
                            },
                            child: const Text("ఓటిపి పంపండి", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ],
                    ),
                  )
                ] else ...[
                  // VERIFICATION CODE MODE TREE (4-Digit numeric square inputs)
                  Column(
                    children: [
                      Text("మేము పంపిన 4-అంకెల OTP కోడ్ను నమోదు చేయండి", style: TextStyle(color: Colors.grey[700], fontSize: 13)),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: List.generate(4, (index) => SizedBox(
                          width: 56,
                          child: TextField(
                            controller: _otpControllers[index],
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,
                            maxLength: 1,
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                            decoration: InputDecoration(
                              counterText: "",
                              enabledBorder: OutlineInputBorder(borderSide: const BorderSide(color: Colors.grey), borderRadius: BorderRadius.circular(8)),
                              focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: orangeThemeColor, width: 2), borderRadius: BorderRadius.circular(8)),
                            ),
                            onChanged: (value) {
                              if (value.isNotEmpty && index < 3) {
                                FocusScope.of(context).nextFocus();
                              } else if (value.isEmpty && index > 0) {
                                FocusScope.of(context).previousFocus();
                              }
                            },
                          ),
                        )),
                      ),
                      const SizedBox(height: 32),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          onPressed: _verifyAndSubmitOtp,
                          child: const Text("ధృవీకరించండి", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      TextButton(
                        onPressed: () => setState(() => _showOtpScreen = false),
                        child: Text("వెనక్కి వెళ్ళండి", style: TextStyle(color: orangeThemeColor)),
                      )
                    ],
                  )
                ]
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
