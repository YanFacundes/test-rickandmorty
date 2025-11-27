import 'package:flutter/material.dart';
import 'package:rickandmortyapi/core/class_stylesxcolors.dart';
import 'package:rickandmortyapi/core/widgets/comp_backpage.dart';
import 'package:rickandmortyapi/features/characters/widgets/comp_cardbuttom.dart';
import 'package:rickandmortyapi/features/characters/widgets/comp_lineinfo.dart';
import 'package:rickandmortyapi/features/characters/presentation/data/model_character.dart';
import 'package:intl/intl.dart';

class PageDetails extends StatefulWidget {
  const PageDetails({super.key, required this.infocharater});

  final ModelCharater infocharater;

  @override
  State<PageDetails> createState() => _PageDetailsState();
}

class _PageDetailsState extends State<PageDetails> {
  StyleText textStyle = StyleText();
  ModelCharater get infocharater => widget.infocharater;

  @override
  Widget build(BuildContext context) {
    final dateform = DateFormat("dd-MM-yyyy");

    return CompBackpage(
      child: Stack(
        children: [
          Column(
            children: [
              SizedBox(
                height: 150,
                width: 150,
                child: CardButtom(
                  onTap: (){},
                  urlimage: infocharater.image,
                ),
              ),
              Divider(color: Colors.transparent,),
              Text(infocharater.name ?? "", style: textStyle.menutitletext,),
              Divider(color: Colors.transparent,),
              CompLineInfo(label: 'Name', description: infocharater.name),
              CompLineInfo(label: 'Status', description: infocharater.status),
              CompLineInfo(label: 'Gender', description: infocharater.gender),
              CompLineInfo(label: 'Species', description: infocharater.species),
              CompLineInfo(label: 'Location', description: infocharater.location),
              CompLineInfo(label: 'Origin', description: infocharater.origin),
              CompLineInfo(label: 'Created at', description: infocharater.created != null ? dateform.format(infocharater.created!) : "-"),
            ],
          ),
        ],
      ));
  }
}