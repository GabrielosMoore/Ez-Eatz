import 'package:flutter/widgets.dart';
import 'package:flutter/material.dart';

// ignore: must_be_immutable
class FormInputField extends StatefulWidget {
  final String header;
  final String hint;
  final String initial;
  final String errorText;
  final TextInputType keyboardType;
  final bool obscure;
  final Function validate;
  final Function onSave;
  final Function onChanged;
  TextEditingController controller = TextEditingController();

  FormInputField(
      {Key key,
      this.header,
      this.hint,
      this.obscure = false,
      this.initial = "",
      this.keyboardType = TextInputType.text,
      this.validate,
      this.onSave,
      this.onChanged,
      this.errorText})
      : super(key: key);

  @override
  State<StatefulWidget> createState() {
    return _FormInputState();
  }
}

class _FormInputState extends State<FormInputField> {
  TextStyle style = TextStyle(
    fontSize: 16.0,
  );

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    widget.controller = TextEditingController(text: widget.initial);
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: EdgeInsets.symmetric(vertical: 10.0),
          child: Text(
            widget.header,
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(0.0, 0.0, 0.0, 12.0),
          child: TextFormField(
            onChanged: widget.onChanged,
            obscureText: widget.obscure,
            style: style,
            keyboardType: widget.keyboardType,
            decoration: InputDecoration(
              contentPadding: EdgeInsets.fromLTRB(20.0, 7.0, 20.0, 7.0),
              hintText: widget.hint,
              errorText: widget.errorText,
              hintStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(32.0),
                borderSide: BorderSide(
                  width: 0,
                  style: BorderStyle.none,
                ),
              ),
              fillColor: Colors.grey[300],
              filled: true,
              // errorText:  function(widget.controller.text)
            ),
          ),
        ),
      ],
    );
  }
}
