import 'package:appointments_projects_app/Profile/Bloc/UserInfo/user_info_bloc.dart';
import 'package:appointments_projects_app/Profile/Bloc/UserInfo/user_info_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class WelcomeHeader extends StatelessWidget {
  const WelcomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return BlocBuilder<UserInfoBloc, UserInfoState>(
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              state.name == null ? "Welcome" : "Welcome, ${state.name}",
              style: text.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              MaterialLocalizations.of(context).formatFullDate(DateTime.now()),
              style: text.bodySmall,
            ),
          ],
        );
      },
    );
  }
}
