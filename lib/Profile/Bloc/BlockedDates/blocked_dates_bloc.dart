import 'package:appointments_projects_app/Helpers/api_error.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Profile/Bloc/BlockedDates/blocked_dates_event.dart';
import 'package:appointments_projects_app/Profile/Bloc/BlockedDates/blocked_dates_state.dart';
import 'package:appointments_projects_app/Profile/Data/profile_service.dart';
import 'package:appointments_projects_app/models/dto_blocked_date.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BlockedDatesBloc extends Bloc<BlockedDatesEvent, BlockedDatesState> {
  BlockedDatesBloc({required String uid}) : super(const BlockedDatesState()) {
    on<LoadBlockedDates>((event, emit) async {
      emit(state.copyWith(status: enStatus.loading));
      try {
        final blockedDates = await ProfileService.getBlockedDates(uid);
        emit(
          state.copyWith(status: enStatus.success, blockedDates: blockedDates),
        );
      } catch (e) {
        emit(
          state.copyWith(
            status: enStatus.failure,
            errorMessage: () => ApiError.messageFor(e),
          ),
        );
      }
    });

    on<AddBlockedDate>((event, emit) async {
      emit(state.copyWith(addStatus: enStatus.loading));
      try {
        final added = await ProfileService.addBlockedDate(
          DtoBlockedDate(id: 0, date: event.date), // the API sets the real id
          uid,
        );
        final list = [...state.blockedDates, added]
          ..sort((a, b) => a.date.compareTo(b.date));
        emit(state.copyWith(addStatus: enStatus.success, blockedDates: list));
      } catch (e) {
        emit(
          state.copyWith(
            addStatus: enStatus.failure,
            errorMessage: () => ApiError.messageFor(e),
          ),
        );
      }
    });

    on<DeleteBlockedDate>((event, emit) async {
      emit(state.copyWith(deleteStatus: enStatus.loading));
      try {
        await ProfileService.deleteBlockedDate(event.id);
        final list = state.blockedDates.where((b) => b.id != event.id).toList();
        emit(
          state.copyWith(deleteStatus: enStatus.success, blockedDates: list),
        );
      } catch (e) {
        emit(
          state.copyWith(
            deleteStatus: enStatus.failure,
            errorMessage: () => ApiError.messageFor(e),
          ),
        );
      }
    });
  }
}
