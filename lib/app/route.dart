import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:hsinote/view/home/home.dart';
import 'package:hsinote/view/login/login.dart';
import 'package:hsinote/view/note/note.dart';
import 'package:hsinote/view/register/register.dart';

class AppRoute {
  static Route<dynamic> routes(RouteSettings settings) {
    final args = (settings.arguments as Map?) ?? {};

    // langsung cek nama route dan return halaman yang sesuai
    Widget page;
    if (settings.name == LoginPage.routeName) {
      page = const LoginPage();
    } else if (settings.name == RegisterPage.routeName) {
      page = const RegisterPage();
    } else if (settings.name == HomePage.routeName) {
      page = const HomePage();
    } else if (settings.name == NotePage.routeName) {
      page = NotePage(note: args['note']);
    } else {
      page = const Scaffold(body: Center(child: Text('Page not found :(')));
    }

    // selalu pake MaterialPageRoute biar sederhana
    return MaterialPageRoute(builder: (_) => page, settings: settings);
  }
}
