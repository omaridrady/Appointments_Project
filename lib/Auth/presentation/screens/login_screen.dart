import 'package:appointments_projects_app/Appointment/Bloc/appointment_bloc.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_event.dart';
import 'package:appointments_projects_app/Auth/presentation/bloc/auth_bloc.dart';
import 'package:appointments_projects_app/Auth/presentation/bloc/auth_state.dart';
import 'package:appointments_projects_app/Auth/presentation/screens/forget_password.dart';
import 'package:appointments_projects_app/Auth/presentation/screens/prof_register_screen.dart';
import 'package:appointments_projects_app/Auth/presentation/screens/student_register_screen.dart';
import 'package:appointments_projects_app/Auth/presentation/widget/email_text_field.dart';
import 'package:appointments_projects_app/Auth/presentation/widget/login_button.dart';
import 'package:appointments_projects_app/Auth/presentation/widget/password_text_field.dart';
import 'package:appointments_projects_app/Helpers/Navigation/pages_navigator.dart';
import 'package:appointments_projects_app/Profile/Bloc/BlockedDates/blocked_dates_bloc.dart';
import 'package:appointments_projects_app/Profile/Bloc/BlockedDates/blocked_dates_event.dart';
import 'package:appointments_projects_app/Profile/Bloc/OfficeHours/office_hours_bloc.dart';
import 'package:appointments_projects_app/Profile/Bloc/OfficeHours/office_hours_event.dart';
import 'package:appointments_projects_app/Profile/Bloc/Settings/settings_bloc.dart';
import 'package:appointments_projects_app/Profile/Bloc/Settings/settings_event.dart';
import 'package:appointments_projects_app/Profile/Bloc/Skills/skills_bloc.dart';
import 'package:appointments_projects_app/Profile/Bloc/Skills/skills_event.dart';
import 'package:appointments_projects_app/Profile/Bloc/UserInfo/user_info_bloc.dart';
import 'package:appointments_projects_app/Profile/Bloc/UserInfo/user_info_event.dart';
import 'package:appointments_projects_app/models/user_type.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:appointments_projects_app/Helpers/app_snack_bar.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.read<AuthBloc>().state.userType.name)),
      body: BlocListener<AuthBloc, AuthState>(
        listenWhen: (prev, current) =>
            prev.errorMessage != current.errorMessage ||
            current.isSuccess == true,
        listener: (context, state) {
          if (state.errorMessage != null) {
            AppSnackBar.error(context, state.errorMessage!);
          }

          if (state.isSuccess) {
            // The pages read the user from the SettingsBloc.
            context.read<SettingsBloc>().add(
              SetUser(userId: state.userId!, userType: state.userType),
            );

            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (context) {
                  // Only professors have office hours and blocked dates,
                  // and only students have skills.
                  return MultiBlocProvider(
                    providers: [
                      BlocProvider<AppointmentBloc>(
                        create: (context) => AppointmentBloc(
                          uid: state.userId!,
                          userType: state.userType,
                        )..add(LoadAppointments()),
                      ),
                      BlocProvider<UserInfoBloc>(
                        create: (context) => UserInfoBloc(
                          uid: state.userId!,
                          userType: state.userType,
                        )..add(LoadUserInfo()),
                      ),
                      if (state.userType == enUserType.professor) ...[
                        BlocProvider<OfficeHoursBloc>(
                          create: (context) =>
                              OfficeHoursBloc(uid: state.userId!)
                                ..add(LoadOfficeHours()),
                        ),
                        BlocProvider<BlockedDatesBloc>(
                          create: (context) =>
                              BlockedDatesBloc(uid: state.userId!)
                                ..add(LoadBlockedDates()),
                        ),
                      ],
                      if (state.userType == enUserType.student)
                        BlocProvider<SkillsBloc>(
                          create: (context) =>
                              SkillsBloc(uid: state.userId!)..add(LoadSkills()),
                        ),
                    ],
                    child: const PagesNavigator(),
                  );
                },
              ),
              (route) => false,
            );
          }
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 50.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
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
                              style: Theme.of(
                                context,
                              ).textTheme.titleLarge?.copyWith(fontSize: 24),
                            ),
                            SizedBox(height: 20),
                            Text(
                              "EMAIL ADDRESS",
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.8,
                                  ),
                            ),
                            SizedBox(height: 10),

                            //email field
                            EmailTextField(emailController: _emailController),
                            SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "PASSWORD",
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.8,
                                      ),
                                ),
                                TextButton(
                                  onPressed: () {
                                    final bloc = context.read<AuthBloc>();

                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            BlocProvider.value(
                                              value: bloc,
                                              child: const ForgetPassword(),
                                            ),
                                      ),
                                    );
                                  },
                                  child: Text("Forgot Password?"),
                                ),
                              ],
                            ),
                            SizedBox(height: 5),

                            //password field
                            PasswordTextField(
                              passwordController: _passwordController,
                            ),
                            SizedBox(height: 20),
                            LoginButton(
                              formKey: _formKey,
                              emailController: _emailController,
                              passwordController: _passwordController,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Don't have an account?"),
                    TextButton(
                      onPressed: () {
                        final bloc = context.read<AuthBloc>();
                        final Widget screen =
                            bloc.state.userType == enUserType.student
                            ? StudentRegisterScreen()
                            : ProfRegisterScreen();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) =>
                                BlocProvider.value(value: bloc, child: screen),
                          ),
                        );
                      },
                      child: Text("Sign up for free"),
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
