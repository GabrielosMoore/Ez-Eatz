import 'package:ezeatsrestaurant/helper/styles.dart';
import 'package:flare_flutter/flare_actor.dart';
import 'package:flutter/material.dart';

class FullPageLoading extends StatelessWidget {
  final String text;

  FullPageLoading({this.text});

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      Opacity(
        opacity: 0.8,
        child: const ModalBarrier(dismissible: false, color: Colors.grey),
      ),
      Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            SizedBox(
              width: 100,
              height: 100,
              child: FlareActor(
                "assets/flares/anim_busy.flr",
                animation: "Untitled",
                alignment: Alignment.center,
                fit: BoxFit.contain,
              ),
            ),
            Text(this.text, style: whiteHeading4(),),
          ],
        ),
      ),
    ]);
  }

}