import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Profile/Bloc/BlockedDates/blocked_dates_event.dart';
import 'package:appointments_projects_app/Profile/Bloc/BlockedDates/blocked_dates_state.dart';
import 'package:appointments_projects_app/Profile/Data/profile_service.dart';
import 'package:appointments_projects_app/models/dto_blocked_date.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BlockedDatesBloc extends Bloc<BlockedDatesEvent, BlockedDatesState> {
  BlockedDatesBloc({required String uId}) : super(BlockedDatesState(uId: uId)) {
    on<LoadBlockedDates>((event, emit) async {
      emit(state.copyWith(status: enStatus.loading, errorMessage: () => null));
      try {
        final blockedDates = await ProfileService.getBlockedDates(state.uId);
        emit(
          state.copyWith(status: enStatus.success, blockedDates: blockedDates),
        );
      } catch (e) {
        emit(_failure(e));
      }
    });

    on<AddBlockedDate>((event, emit) async {
      emit(state.copyWith(status: enStatus.loading, errorMessage: () => null));
      try {
        final added = await ProfileService.addBlockedDate(
          DtoBlockedDate(id: 0, date: event.date), // the API sets the real id
          state.uId,
        );
        final list = [...state.blockedDates, added]
          ..sort((a, b) => a.date.compareTo(b.date));
        emit(state.copyWith(status: enStatus.success, blockedDates: list));
      } catch (e) {
        emit(_failure(e));
      }
    });

    on<DeleteBlockedDate>((event, emit) async {
      emit(state.copyWith(status: enStatus.loading, errorMessage: () => null));
      try {
        await ProfileService.deleteBlockedDate(event.id);
        final list = state.blockedDates.where((b) => b.id != event.id).toList();
        emit(state.copyWith(status: enStatus.success, blockedDates: list));
      } catch (e) {
        emit(_failure(e));
      }
    });
  }

  BlockedDatesState _failure(Object e) => state.copyWith(
    status: enStatus.failure,
    errorMessage: () => e.toString().replaceFirst("Exception: ", ""),
  );
}
