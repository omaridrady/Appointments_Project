import 'package:appointments_projects_app/Helpers/app_snack_bar.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// A BlocListener for ONE status of a bloc (add, edit, delete...).
/// It shows the error when the operation fails, and the success message
/// (if there is one) when it succeeds.
BlocListener<B, S> statusListener<B extends StateStreamable<S>, S>({
  required enStatus Function(S state) status,
  required String? Function(S state) errorMessage,
  String? successMessage,
  void Function(BuildContext context, S state)? onSuccess,
}) {
  return BlocListener<B, S>(
    listenWhen: (previous, current) => status(previous) != status(current),
    listener: (context, state) {
      if (status(state) == enStatus.failure) {
        AppSnackBar.error(
          context,
          errorMessage(state) ?? "Something went wrong",
        );
      }
      if (status(state) == enStatus.success) {
        if (successMessage != null) {
          AppSnackBar.success(context, successMessage);
        }
        onSuccess?.call(context, state);
      }
    },
  );
}
