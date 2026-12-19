import '../models/loan.dart';
import '../services/api_service.dart';
import 'data_cubit.dart';
class LoanCubit extends DataCubit<Loan> {
  final ApiService api;
  LoanCubit(this.api);
  @override Future<List<Loan>> fetch()=>api.loans();
  Future<Loan?> detail(int id)=>show(()=>api.loan(id));
  Future<bool> borrow(int bookId,String date)=>change(()=>api.borrow(bookId,date));
  Future<bool> giveBack(int id,String date)=>change(()=>api.returnLoan(id,date));
  Future<bool> remove(int id)=>change(()=>api.deleteLoan(id));
}
