import 'package:shared_preferences/shared_preferences.dart';

class CustomSharedPreferences{

  CustomSharedPreferences();

  Future<String> getLoginToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = (prefs.getString('loginToken') ?? "");
    return token;
  }
  Future<void> setLoginToken(String token) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('loginToken', token);
  }

}
