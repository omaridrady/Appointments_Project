import 'package:appointments_projects_app/Profile/Bloc/UserInfo/user_info_bloc.dart';
import 'package:appointments_projects_app/Profile/Bloc/UserInfo/user_info_state.dart';
import 'package:appointments_projects_app/Profile/View/Widgets/profile_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// How long each appointment of the professor is.
/// It can't be changed here: the API has no method to edit it.
class SlotDurationCard extends StatelessWidget {
  const SlotDurationCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocBuilder<UserInfoBloc, UserInfoState>(
      builder: (context, state) {
        final prof = state.prof;
        if (prof == null) return const SizedBox.shrink();

        return ProfilePanel(
          child: Row(
            children: [
              Icon(
                Icons.schedule_outlined,
                size: 20,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  "Slot duration",
                  style: theme.textTheme.titleMedium,
                ),
              ),
              Text(
                "${prof.slotDuration} minutes",
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),
        );
      },
    );
  }
}
