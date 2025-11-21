import 'package:flutter/material.dart';

//UserProvider keeps track of which user type is currently logged in (Employee or Admin).
class UserProvider extends ChangeNotifier{
  String _user = '';

  String get user => _user;

  void setUser(String user){
    _user = user;
    notifyListeners();
  }
}