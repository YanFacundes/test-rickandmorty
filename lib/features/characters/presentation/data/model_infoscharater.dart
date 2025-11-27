import 'package:rickandmortyapi/features/characters/presentation/data/model_character.dart';

class ModelListCharacter {
  int? count;
  int? pages;
  String? next;
  String? prev;
  List<ModelCharater>? listcharater;

  ModelListCharacter({
    this.count, 
    this.pages, 
    this.next, 
    this.prev, 
    this.listcharater
    });

    getListCharater(dynamic json){
      listcharater = [];

      for (var infoCharater in json) {
        listcharater!.add(ModelCharater.fromJson(infoCharater)); 
      }
    }
}

