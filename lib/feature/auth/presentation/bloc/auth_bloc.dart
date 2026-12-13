import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:planmyweekend/core/usecases/usecase.dart';
import 'package:planmyweekend/feature/auth/domain/entities/user_entity.dart';
import 'package:planmyweekend/feature/auth/domain/usecases/get_current_user.dart';
import 'package:planmyweekend/feature/auth/domain/usecases/login_user.dart';
import 'package:planmyweekend/feature/auth/domain/usecases/logout_user.dart';
import 'package:planmyweekend/feature/auth/domain/usecases/register_user.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUser loginUser;
  final RegisterUser registerUser;
  final LogoutUser logoutUser;
  final GetCurrentUser getCurrentUser;

  AuthBloc({
    required this.loginUser,
    required this.registerUser,
    required this.logoutUser,
    required this.getCurrentUser,
  }) : super(const AuthInitial()) {
    on<AppStartedEvent>(_onAppStarted);
    on<LoginRequestedEvent>(_onLogin);
    on<RegisterRequestedEvent>(_onRegister);
    on<LogoutRequestedEvent>(_onLogout);
  }

  Future<void> _onAppStarted(
    AppStartedEvent event,
    Emitter<AuthState> emit,
  ) async {
    final result = await getCurrentUser(const NoParams());
    result.fold(
      (_) => emit(const Unauthenticated()),
      (user) =>
          emit(user == null ? const Unauthenticated() : Authenticated(user)),
    );
  }

  Future<void> _onLogin(
    LoginRequestedEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    final result = await loginUser(
      LoginParams(email: event.email, password: event.password),
    );
    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (user) => emit(Authenticated(user)),
    );
  }

  Future<void> _onRegister(
    RegisterRequestedEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    final result = await registerUser(
      RegisterParams(
        name: event.name,
        email: event.email,
        password: event.password,
      ),
    );
    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (user) => emit(Authenticated(user)),
    );
  }

  Future<void> _onLogout(
    LogoutRequestedEvent event,
    Emitter<AuthState> emit,
  ) async {
    await logoutUser(const NoParams());
    emit(const Unauthenticated());
  }
}
