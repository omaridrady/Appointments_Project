import 'package:appointments_projects_app/Auth/presentation/bloc/auth_bloc.dart';
import 'package:appointments_projects_app/Auth/presentation/bloc/auth_state.dart';
import 'package:appointments_projects_app/Auth/presentation/widget/create_account_button.dart';
import 'package:appointments_projects_app/Auth/presentation/widget/email_text_field.dart';
import 'package:appointments_projects_app/Auth/presentation/widget/name_text_field.dart';
import 'package:appointments_projects_app/Auth/presentation/widget/password_text_field.dart';
import 'package:flutter/material.dart';
import 'package:appointments_projects_app/Auth/presentation/bloc/auth_event.dart';
import 'package:appointments_projects_app/Auth/presentation/widget/education_level_drop_list.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:appointments_projects_app/Helpers/app_snack_bar.dart';

class ProfRegisterScreen extends StatefulWidget {
  const ProfRegisterScreen({super.key});

  @override
  State<ProfRegisterScreen> createState() => _ProfRegisterScreenState();
}

class _ProfRegisterScreenState extends State<ProfRegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  String _officeLocation = "";

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();

    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final color = Theme.of(context).colorScheme;
    return Scaffold(
      body: BlocListener<AuthBloc, AuthState>(
        listenWhen: (previous, current) =>
            !previous.isRegistered && current.isRegistered,
        listener: (context, state) {
          AppSnackBar.success(
            context,
            "Account created. Check your email to verify your account.",
          );

          Navigator.pop(context);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 50.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24.0,
                    vertical: 30,
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      color: color.surfaceContainer,
                    ),

                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Create Account",
                              style: text.titleLarge?.copyWith(fontSize: 24),
                            ),

                            SizedBox(height: 20),
                            Text(
                              "FULL NAME",
                              style: text.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.8,
                              ),
                            ),
                            SizedBox(height: 10),
                            NameTextField(nameController: _nameController),
                            SizedBox(height: 10),
                            Text(
                              "EMAIL ADDRESS",
                              style: text.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.8,
                              ),
                            ),
                            SizedBox(height: 10),

                            //email field
                            EmailTextField(emailController: _emailController),
                            SizedBox(height: 10),
                            Text(
                              "PASSWORD",
                              style: text.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.8,
                              ),
                            ),
                            SizedBox(height: 10),

                            //password field
                            PasswordTextField(
                              passwordController: _passwordController,
                            ),

                            SizedBox(height: 20),
                            SizedBox(height: 10),
                            SizedBox(height: 10),
                            Text(
                              "EDUCATION LEVEL",
                              style: text.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.8,
                              ),
                            ),
                            SizedBox(height: 10),

                            EducationLevelDropList(
                              value: context
                                  .read<AuthBloc>()
                                  .state
                                  .educationalLevel,
                              onChanged: (value) {
                                context.read<AuthBloc>().add(
                                  EducationLevelChanged(
                                    educationalLevel: value,
                                  ),
                                );
                              },
                            ),
                            Text(
                              "OFFICE LOCATION",
                              style: text.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.8,
                              ),
                            ),
                            SizedBox(height: 10),

                            TextFormField(
                              decoration: const InputDecoration(
                                hintText: "e.g. Office B-214",
                                prefixIcon: Icon(Icons.location_on_outlined),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return "Office location is required";
                                }
                                return null;
                              },
                              onChanged: (value) {
                                setState(() {
                                  _officeLocation = value.trim();
                                });
                              },
                            ),
                            SizedBox(height: 20),

                            CreateAccountButton(
                              formKey: _formKey,
                              emailController: _emailController,
                              passwordController: _passwordController,
                              nameController: _nameController,
                              officLocation: _officeLocation,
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
      ),
    );
  }
}
