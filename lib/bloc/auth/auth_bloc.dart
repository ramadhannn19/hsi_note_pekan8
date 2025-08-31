import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hsinote/enum/status_enum.dart';
import 'package:hsinote/model/user_model.dart';
import 'package:hsinote/service/user/user_service.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this.service) : super(AuthState.initial()) {
    // REGISTER USER
    on<RegisterAuthEvent>((event, emit) async {
      try {
        print('Registering user: ${event.name}');
        emit(state.copyWith(status: StatusEnum.loading));

        // simulasi proses loading
        await Future.delayed(const Duration(milliseconds: 500));

        final user = await service.register(
          name: event.name,
          email: event.email,
          password: event.password,
        );

        emit(state.copyWith(status: StatusEnum.success, user: user));
      } on Exception catch (e) {
        _handleAuthError(e, emit);
      }
    });

    // CEK STATUS LOGIN / AMBIL USER
    on<CheckAuthEvent>((event, emit) async {
      try {
        print('Checking current user session...');
        emit(state.copyWith(status: StatusEnum.loading));

        await Future.delayed(const Duration(milliseconds: 300));

        final user = await service.user();

        emit(state.copyWith(status: StatusEnum.success, user: user));
      } on Exception catch (e) {
        _handleAuthError(e, emit);
      }
    });

    // LOGIN USER
    on<LoginAuthEvent>((event, emit) async {
      try {
        print('Attempting login for email: ${event.email}');
        emit(state.copyWith(status: StatusEnum.loading));

        await Future.delayed(const Duration(milliseconds: 400));

        final user = await service.login(
          email: event.email,
          password: event.password,
        );

        print('Login successful for: ${user?.email}');
        emit(state.copyWith(status: StatusEnum.success, user: user));
      } on Exception catch (e) {
        _handleAuthError(e, emit);
      }
    });

    // LOGOUT USER
    on<LogoutAuthEvent>((event, emit) async {
      try {
        print('Logging out user...');
        await service.logout();

        emit(AuthState.initial());
      } on Exception catch (e) {
        _handleAuthError(e, emit);
      }
    });
  }

  final UserService service;

  // Helper function untuk handle error agar kode lebih rapi
  void _handleAuthError(Exception e, Emitter<AuthState> emit) {
    print('Authentication error: $e');
    emit(state.copyWith(status: StatusEnum.failure, error: e));
  }
}
