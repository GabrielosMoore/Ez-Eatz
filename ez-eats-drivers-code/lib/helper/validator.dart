import 'dart:async';

mixin Validators{
  var emailValidator = StreamTransformer<String, String>.fromHandlers(
      handleData: (email, sink){
        bool emailValid = RegExp(r"^[a-zA-Z0-9.]+@[a-zA-Z0-9]+\.[a-zA-Z]+").hasMatch(email);
        if (emailValid){
          sink.add(email);
        } else {
          sink.addError("Please enter a valid email");
        }
      }
  );

  var passwordValidator = StreamTransformer<String, String>.fromHandlers(
      handleData: (password, sink){
        bool passwordValid = password.length > 6;
        if (passwordValid){
          sink.add(password);
        } else {
          sink.addError("Please enter a valid password");
        }
      }
  );
}