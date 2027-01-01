import 'package:appointments_projects_app/Auth/presentation/widget/create_account_button.dart';
import 'package:appointments_projects_app/Auth/presentation/widget/name_text_field.dart';
import 'package:appointments_projects_app/Auth/presentation/widget/phone_text_field.dart';
import 'package:flutter/material.dart';

class GuestLoginScreen extends StatefulWidget {
  const GuestLoginScreen({super.key});

  @override
  State<GuestLoginScreen> createState() => _GuestLoginScreenState();
}

class _GuestLoginScreenState extends State<GuestLoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("guest")),
      body: Padding(
        padding: const EdgeInsets.symmetric(vertical: 50.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [

              SizedBox(height: 15),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: Theme.of(context).colorScheme.surfaceContainer,
                  ),

                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Log-In",
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 24),
                          ),

                          SizedBox(height: 20),
                          Text(
                            "FULL NAME",
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.8,
                              ),
                          ),
                          SizedBox(height: 10),
                          NameTextField(nameController: _nameController),
                          SizedBox(height: 10),
                          Text(
                            "Phone",
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.8,
                              ),
                          ),
                          SizedBox(height: 10,),
                          PhoneTextField(phoneController: _phoneController),
                          SizedBox(height: 10),
                          CreateAccountButton(
                            formKey: _formKey,
                            phone: _phoneController.text,
                            nameController: _nameController,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
