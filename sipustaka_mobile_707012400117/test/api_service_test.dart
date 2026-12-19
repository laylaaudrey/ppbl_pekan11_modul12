import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sipustaka_mobile_nim/services/api_service.dart';
import 'package:sipustaka_mobile_nim/services/api_exception.dart';
import 'package:sipustaka_mobile_nim/models/upload_file.dart';
import 'package:sipustaka_mobile_nim/cubits/auth_cubit.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('login menyimpan token, me memakai Bearer dan logout menghapus token', () async {
    final api=ApiService(baseUrl:'http://test/api',client:MockClient((r) async {
      if(r.url.path.endsWith('/auth/login')) {
        expect(r.method,'POST');
        expect(jsonDecode(r.body)['email'],'a@example.com');
        return http.Response(jsonEncode({'access_token':'fake-token','user':{'id':1,'name':'A','email':'a@example.com'}}),200);
      }
      expect(r.headers['authorization'],'Bearer fake-token');
      if(r.url.path.endsWith('/auth/me'))return http.Response('{"id":1,"name":"A","email":"a@example.com"}',200);
      return http.Response('{"message":"Logout berhasil"}',200);
    }));
    final c=AuthCubit(api);
    final states=<bool>[];
    final sub=c.stream.listen((s)=>states.add(s.loading));
    expect(await c.login('a@example.com','password123'),true);
    expect(c.state.user?.id,1);
    expect(await api.getToken(),'fake-token');
    await c.restore();
    expect(c.state.user?.email,'a@example.com');
    await c.logout();
    expect(await api.getToken(),isNull);
    expect(c.state.user,isNull);
    await Future<void>.delayed(Duration.zero);
    expect(states,containsAllInOrder([true,false,true,false,true,false]));
    await sub.cancel();await c.close();
  });

  for(final code in [401,403,404,409,422]) {
    test('HTTP $code diterjemahkan menjadi ApiException',() async {
      final body=code==422?'{"message":"invalid","errors":{"email":["Alamat tidak valid"]}}':'{"message":"Pesan backend"}';
      final api=ApiService(baseUrl:'http://test/api',client:MockClient((r)async=>http.Response(body,code)));
      await expectLater(api.request('GET','/example'),throwsA(isA<ApiException>()
        .having((e)=>e.statusCode,'status',code)
        .having((e)=>e.message,'message',code==422?'Alamat tidak valid':'Pesan backend')));
    });
  }

  test('gagal koneksi menjadi ApiException status 0',()async{
    final api=ApiService(baseUrl:'http://test/api',client:MockClient((r)async=>throw http.ClientException('offline')));
    await expectLater(api.request('GET','/example'),throwsA(isA<ApiException>().having((e)=>e.statusCode,'status',0)));
  });

  test('edit data menggunakan POST multipart dan _method PATCH',()async{
    final api=ApiService(baseUrl:'http://test/api',client:MockClient((r)async{
      expect(r.method,'POST');
      expect(r.url.path.endsWith('/1'),true);
      expect(r.headers['authorization'],'Bearer fake-token');
      expect(r.headers['content-type'],contains('multipart/form-data'));
      expect(r.body,contains('name="_method"'));
      expect(r.body,contains('PATCH'));
      expect(r.body,contains('name="cover"'));
      return http.Response('{"id":1}',200);
    }));
    await api.saveToken('fake-token');
    await api.saveBook({'judul':'Buku latihan','penulis':'Penulis','penerbit':'Penerbit','tahun_terbit':'2025','stok':'5'},id:1,cover:UploadFile('uji.jpg',Uint8List.fromList([1,2,3]),'image/jpeg'));
  });
}
