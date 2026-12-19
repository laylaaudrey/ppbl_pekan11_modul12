import 'book.dart';
class Loan {
  final int id,bookId,userId;
  final String tanggalPinjam,status;
  final String? tanggalKembali;
  final Book? book;
  const Loan({required this.id,required this.bookId,required this.userId,required this.tanggalPinjam,
    required this.status,this.tanggalKembali,this.book});
  factory Loan.fromJson(Map<String,dynamic> j)=>Loan(
    id:int.parse(j['id'].toString()),bookId:int.parse(j['book_id'].toString()),
    userId:int.parse(j['user_id'].toString()),tanggalPinjam:j['tanggal_pinjam'].toString().split('T').first,
    tanggalKembali:j['tanggal_kembali']?.toString().split('T').first,status:j['status'].toString(),
    book:j['book'] is Map?Book.fromJson(Map<String,dynamic>.from(j['book'] as Map)):null);
}
