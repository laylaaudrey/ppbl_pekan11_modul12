class Book {
  final int id,tahunTerbit,stok;
  final String judul,penulis,penerbit;
  final String? coverUrl,updatedAt;
  const Book({required this.id,required this.judul,required this.penulis,required this.penerbit,
    required this.tahunTerbit,required this.stok,this.coverUrl,this.updatedAt});
  factory Book.fromJson(Map<String,dynamic> j)=>Book(
    id:int.parse(j['id'].toString()),judul:j['judul'].toString(),penulis:j['penulis'].toString(),
    penerbit:j['penerbit'].toString(),tahunTerbit:int.parse(j['tahun_terbit'].toString()),
    stok:int.parse(j['stok'].toString()),coverUrl:j['cover_url']?.toString(),updatedAt:j['updated_at']?.toString());
  String? get coverPath=>coverUrl==null||coverUrl!.isEmpty?null:'/books/$id/cover?v=${Uri.encodeComponent(updatedAt??'')}';
}
