import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'config/app_theme.dart';
import 'cubits/auth_cubit.dart';
import 'services/api_service.dart';
import 'pages/home_page.dart';
void main(){
  WidgetsFlutterBinding.ensureInitialized();
  final api=ApiService();
  runApp(RepositoryProvider.value(value:api,child:BlocProvider(
    create:(_)=>AuthCubit(api)..restore(),child:const SiPustakaApp())));
}
class SiPustakaApp extends StatelessWidget {
  const SiPustakaApp({super.key});
  @override Widget build(BuildContext context)=>MaterialApp(
    title:'SiPustaka',debugShowCheckedModeBanner:false,theme:AppTheme.light,home:const HomePage());
}
