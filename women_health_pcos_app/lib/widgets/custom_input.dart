import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class CustomInput extends StatelessWidget {
  final String hint;
  final TextEditingController controller;
  final IconData icon;
  final bool isPassword;
  final bool isVisible;
  final VoidCallback? toggle;
  final String? Function(String?)? validator;

  const CustomInput({
    super.key,
    required this.hint,
    required this.controller,
    required this.icon,
    this.isPassword = false,
    this.isVisible = false,
    this.toggle,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        obscureText: isPassword ? !isVisible : false,
        validator: validator,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: Icon(icon),
          suffixIcon: isPassword
              ? IconButton(
                  icon: Icon(
                      isVisible ? Icons.visibility : Icons.visibility_off),
                  onPressed: toggle,
                )
              : null,
          filled: true,
          fillColor: AppColors.inputFill,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}