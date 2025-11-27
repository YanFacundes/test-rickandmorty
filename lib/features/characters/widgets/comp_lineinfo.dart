import 'package:flutter/material.dart';
import 'package:rickandmortyapi/core/class_stylesxcolors.dart';

class CompLineInfo extends StatelessWidget {
  const CompLineInfo({
    super.key, required this.label, required this.description,
  });

  final String? label;
  final String? description;

  @override
  Widget build(BuildContext context) {
    StyleText textStyle = StyleText();

    return Container(
      color: Colors.black12,
      child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 5),
              child: Text(label ?? "-", style: textStyle.subtitletext,),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 5),
              child: Text(description ?? "", style: textStyle.desctext,),
            ),
            Divider(
              height: 10,
              thickness: 0.5,
              color: Colors.white,
            ),
          ],
        ),
    );
  }
}