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

  var priceValidator = StreamTransformer<String, String>.fromHandlers(
      handleData: (name, sink){
        if(name.length > 0){
          sink.add(name);
        } else {
          sink.addError("Please enter a valid value");
        }
      }
  );
  var nameValidator = StreamTransformer<String, String>.fromHandlers(
    handleData: (name, sink){
      if(name.length > 3){
        sink.add(name);
      } else {
        sink.addError("Please enter a valid value");
      }
    }
  );

  var phoneValidator = StreamTransformer<String, String>.fromHandlers(
      handleData: (name, sink){
        if(name.length > 6){
          sink.add(name);
        } else {
          sink.addError("Please enter a valid value");
        }
      }
  );
}