import 'package:flutter/material.dart';
import 'package:hupier/core/widgets/app_text_field.dart';

class AddAccountPage extends StatelessWidget {
  const AddAccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Thêm ví')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          child: Form(
            child: Column(
              spacing: 6,
              children: [
                AppTextField(label: 'label'),
                AppTextField(label: 'label'),
                AppTextField(label: 'label'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
