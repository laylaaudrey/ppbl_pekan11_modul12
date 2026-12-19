import 'package:flutter_bloc/flutter_bloc.dart';
import '../services/api_service.dart';
import '../services/api_exception.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final ApiService api;
  AuthCubit(this.api) : super(const AuthState());
  Future<void> restore() async {
    emit(const AuthState(loading: true));
    try {
      if (await api.getToken() == null) {
        emit(const AuthState()); return;
      }
      emit(AuthState(user: await api.me()));
    } on ApiException catch (e) {
      if (e.statusCode == 401 || e.statusCode == 403) await api.clearToken();
      emit(AuthState(error: e.toString()));
    } catch (e) { emit(AuthState(error: e.toString())); }
  }
  Future<bool> login(String email, String password) async {
    emit(const AuthState(loading: true));
    try {
      emit(AuthState(user: await api.login(email,password)));
      return true;
    } catch (e) { emit(AuthState(error:e.toString())); return false; }
  }
  Future<bool> register(String name, String email, String password) async {
    emit(const AuthState(loading: true));
    try {
      await api.register(name,email,password);
      emit(const AuthState()); return true;
    } catch (e) { emit(AuthState(error:e.toString())); return false; }
  }
  Future<void> logout() async {
    emit(AuthState(loading:true,user:state.user));
    try { await api.logout(); emit(const AuthState()); }
    catch (e) { emit(AuthState(error: 'Token lokal dihapus. $e')); }
  }
}
