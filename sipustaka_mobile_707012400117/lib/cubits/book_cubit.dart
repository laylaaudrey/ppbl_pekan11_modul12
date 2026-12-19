import '../models/book.dart';
import '../models/upload_file.dart';
import '../services/api_service.dart';
import 'data_cubit.dart';
class BookCubit extends DataCubit<Book> {
  final ApiService api;
  BookCubit(this.api);
  @override Future<List<Book>> fetch()=>api.books();
  Future<Book?> detail(int id)=>show(()=>api.book(id));
  Future<bool> save(Map<String,String> fields,{int? id,UploadFile? cover})=>
    change(()=>api.saveBook(fields,id:id,cover:cover));
  Future<bool> remove(int id)=>change(()=>api.deleteBook(id));
}
