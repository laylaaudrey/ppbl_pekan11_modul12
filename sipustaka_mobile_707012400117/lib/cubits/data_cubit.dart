import 'package:flutter_bloc/flutter_bloc.dart';
import 'data_state.dart';

// Semua operasi jaringan memiliki pola loading -> try -> data/error.
abstract class DataCubit<T> extends Cubit<DataState<T>> {
  DataCubit() : super(DataState<T>());
  Future<List<T>> fetch();
  Future<void> load() async {
    if (state.loading || isClosed) return;
    final before = state;
    emit(DataState<T>(items:before.items,loading:true));
    try {
      final items=await fetch();
      if (!isClosed) emit(DataState<T>(items:items));
    } catch (e) {
      if (!isClosed) emit(DataState<T>(items:before.items,error:e.toString()));
    }
  }
  Future<T?> show(Future<T> Function() action) async {
    if (state.loading || isClosed) return null;
    final before=state;
    emit(DataState<T>(items:before.items,loading:true));
    try {
      final value=await action();
      if (isClosed) return null;
      emit(DataState<T>(items:before.items,detail:value)); return value;
    } catch (e) {
      if (!isClosed) emit(DataState<T>(items:before.items,error:e.toString())); return null;
    }
  }
  Future<bool> change(Future<void> Function() action) async {
    if (state.loading || isClosed) return false;
    final before=state;
    emit(DataState<T>(items:before.items,loading:true));
    try {
      await action();
    } catch (e) {
      if (!isClosed) emit(DataState<T>(items:before.items,error:e.toString())); return false;
    }
    if (isClosed) return true;
    try {
      final items=await fetch();
      if (!isClosed) emit(DataState<T>(items:items));
    } catch (e) {
      if (!isClosed) emit(DataState<T>(items:const [],error:'Perubahan tersimpan, daftar gagal dimuat: $e'));
    }
    return true;
  }
}
