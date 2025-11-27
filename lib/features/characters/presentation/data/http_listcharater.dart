import 'package:http/http.dart' as http;
import 'package:rickandmortyapi/features/characters/presentation/data/model_infoscharater.dart';
import 'dart:convert';


Future<ModelListCharacter> httpListCharater(String? pageurl) async{

  String link = pageurl ?? 'https://rickandmortyapi.com/api/character'; 
  

  try {
    var url = Uri.parse(link);
    var resposta = await http.get(url, headers: {"Content-Type": "application/json",},);

    if (resposta.statusCode == 200) {
      final retornoms = jsonDecode(resposta.body);

      ModelListCharacter infolistcharater = 
      ModelListCharacter(
        count: retornoms['info']['count'],
        pages: retornoms['info']['pages'],
        next: retornoms['info']['next'],
        prev: retornoms['info']['prev'],
      );

      infolistcharater.getListCharater(retornoms['results']);

      return infolistcharater;
    
    } else {
      throw Exception();
    }
  } catch (e) {
    throw Exception(e);
  }
} 

