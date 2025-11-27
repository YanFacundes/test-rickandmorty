import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rickandmortyapi/features/characters/presentation/data/model_character.dart';
import 'package:rickandmortyapi/features/characters/presentation/data/model_infoscharater.dart';
import 'package:rickandmortyapi/features/characters/presentation/data/http_listcharater.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class CharaterState {}

class CharaterInitialState extends CharaterState {}

class CharaterLoadingState extends CharaterState {}

class CharaterLoadedState extends CharaterState {
  final ModelListCharacter listCharater;
  final bool filter;
  CharaterLoadedState({required this.listCharater, this.filter = false});
}

class CharaterErrorState extends CharaterState {
  final String error;
  final ErrorType errorType;
  final bool hasOfflineData;
  
  CharaterErrorState({
    required this.error,
    this.errorType = ErrorType.generic,
    this.hasOfflineData = false,
  });
}

enum ErrorType {
  network,
  generic,
  noData,
  storage,
}

class CharaterCubit extends Cubit<CharaterState> {
  ModelListCharacter? listCharater;
  static const String _favoritesKey = 'favorites_characters';

  CharaterCubit() : super(CharaterInitialState());
  
  Future<List<ModelCharater>> loadFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? favoritesJson = prefs.getString(_favoritesKey);
      
      if (favoritesJson != null && favoritesJson.isNotEmpty) {
        final List<dynamic> favoritesList = json.decode(favoritesJson);
        return favoritesList
            .map((item) => ModelCharater.fromJson(item))
            .toList();
      }
      return [];
    } catch (e) {
      emit(CharaterErrorState(
        error: 'Erro ao carregar favoritos: ${e.toString()}',
        errorType: ErrorType.storage,
      ));
      return [];
    }
  }

  Future<void> toggleFavorite(ModelCharater character) async {
    try {
      if (character.id == null || character.name == null) {
        emit(CharaterErrorState(
          error: 'Personagem com dados incompletos',
          errorType: ErrorType.generic,
        ));
        return;
      }

      final prefs = await SharedPreferences.getInstance();
      final String? favoritesJson = prefs.getString(_favoritesKey);
      
      List<ModelCharater> favorites = [];
      
      if (favoritesJson != null && favoritesJson.isNotEmpty) {
        try {
          final List<dynamic> favoritesList = json.decode(favoritesJson);
          favorites = favoritesList
              .map((item) => ModelCharater.fromJson(item))
              .toList();
        } catch (e) {
          favorites = [];
        }
      }
      
      final existingIndex = favorites.indexWhere((fav) => fav.id == character.id);
      
      if (existingIndex != -1) {
        favorites.removeAt(existingIndex);
        character.favorite = false;
      } else {
        character.favorite = true;
        favorites.add(character);
      }
      
      final List<Map<String, dynamic>> favoritesJsonList = 
          favorites.map((char) => char.toJson()).toList();
      
      await prefs.setString(_favoritesKey, json.encode(favoritesJsonList));
      
    } catch (e) {
      emit(CharaterErrorState(
        error: 'Erro ao salvar favorito: ${e.toString()}',
        errorType: ErrorType.storage,
      ));
      rethrow;
    }
  }

  Future<void> saveFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      final favorites = listCharater?.listcharater
          ?.where((char) => char.favorite == true)
          .toList() ?? [];
      
      final List<Map<String, dynamic>> favoritesJson = 
          favorites.map((char) => char.toJson()).toList();
      
      await prefs.setString(_favoritesKey, json.encode(favoritesJson));
      
    } catch (e) {
      emit(CharaterErrorState(
        error: 'Erro ao salvar favoritos: ${e.toString()}',
        errorType: ErrorType.storage,
      ));
    }
  }

  Future<void> syncFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? favoritesJson = prefs.getString(_favoritesKey);
      
      if (favoritesJson != null && 
          favoritesJson.isNotEmpty && 
          listCharater?.listcharater != null) {
        final List<dynamic> favoritesList = json.decode(favoritesJson);
        final favoriteIds = favoritesList
            .map((item) => item['id'] as int?)
            .where((id) => id != null)
            .toSet();
        
        for (var char in listCharater!.listcharater!) {
          char.favorite = favoriteIds.contains(char.id);
        }
      }
    } catch (e) {
      emit(CharaterErrorState(
        error: 'Erro ao sincronizar favoritos: ${e.toString()}',
        errorType: ErrorType.storage,
      ));
    }
  }

  Future<void> getListCharaters(String? nextpage) async {
    emit(CharaterLoadingState());
    
    try {
      listCharater = await httpListCharater(nextpage);
      
      if (listCharater == null || listCharater!.listcharater == null) {
        final hasOffline = await _hasOfflineData();
        emit(CharaterErrorState(
          error: 'Não foi possível carregar os personagens',
          errorType: ErrorType.noData,
          hasOfflineData: hasOffline,
        ));
        return;
      }
      
      await syncFavorites();
      
      emit(CharaterLoadedState(listCharater: listCharater!));
      
    } on NetworkException catch (e) {
      final hasOffline = await _hasOfflineData();
      emit(CharaterErrorState(
        error: 'Sem conexão com a internet. ${hasOffline ? "Você pode acessar seus favoritos." : ""}',
        errorType: ErrorType.network,
        hasOfflineData: hasOffline,
      ));
    } catch (e) {
      final hasOffline = await _hasOfflineData();
      emit(CharaterErrorState(
        error: 'Erro ao carregar personagens: ${e.toString()}',
        errorType: ErrorType.generic,
        hasOfflineData: hasOffline,
      ));
    }
  }

  Future<void> filterresults(String? filter) async {
    if (listCharater == null) {
      emit(CharaterErrorState(
        error: 'Nenhum dado disponível para filtrar',
        errorType: ErrorType.noData,
      ));
      return;
    }

    emit(CharaterLoadingState());

    try {
      if (filter == null || filter.trim().isEmpty) {
        emit(CharaterLoadedState(listCharater: listCharater!));
        return;
      }

      ModelListCharacter filterlist = ModelListCharacter();
      filterlist.count = listCharater?.count; 
      filterlist.next = listCharater?.next; 
      filterlist.prev = listCharater?.prev;

      filterlist.listcharater = listCharater?.listcharater?.where((char) {
        return char.name?.toLowerCase().contains(filter.toLowerCase()) ?? false;
      }).toList();

      emit(CharaterLoadedState(listCharater: filterlist, filter: true));
      
    } catch (e) {
      emit(CharaterErrorState(
        error: 'Erro ao filtrar personagens: ${e.toString()}',
        errorType: ErrorType.generic,
      ));
    }
  }

  Future<void> filterresultsfavorites(String? filterfavorites, ModelListCharacter favoriteslist) async {
    emit(CharaterLoadingState());

    try {
      if (filterfavorites == null || filterfavorites.trim().isEmpty) {
        emit(CharaterLoadedState(listCharater: favoriteslist));
        return;
      }

      ModelListCharacter filterlist = ModelListCharacter();
      filterlist.count = favoriteslist.count; 
      filterlist.next = favoriteslist.next; 
      filterlist.prev = favoriteslist.prev;

      filterlist.listcharater = favoriteslist.listcharater?.where((char) {
        return char.name?.toLowerCase().contains(filterfavorites.toLowerCase()) ?? false;
      }).toList();

      emit(CharaterLoadedState(listCharater: filterlist, filter: true));
      
    } catch (e) {
      emit(CharaterErrorState(
        error: 'Erro ao filtrar favoritos: ${e.toString()}',
        errorType: ErrorType.generic,
      ));
    }
  }

  Future<void> setfavorite(int index) async {
    try {
      final character = listCharater?.listcharater?[index];
      
      if (character == null) {
        emit(CharaterErrorState(
          error: 'Personagem não encontrado',
          errorType: ErrorType.generic,
        ));
        return;
      }
      
      final newFavoriteState = !(character.favorite ?? false);
      character.favorite = newFavoriteState;
      
      await toggleFavorite(character);
      
      emit(CharaterLoadedState(listCharater: listCharater!));
      
    } catch (e) {
      emit(CharaterErrorState(
        error: 'Erro ao marcar favorito: ${e.toString()}',
        errorType: ErrorType.storage,
      ));
    }
  }

  Future<List<ModelCharater>> getFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? favoritesJson = prefs.getString(_favoritesKey);
      
      if (favoritesJson != null && favoritesJson.isNotEmpty) {
        final List<dynamic> favoritesList = json.decode(favoritesJson);
        return favoritesList
            .map((item) => ModelCharater.fromJson(item))
            .toList();
      }
      return [];
      
    } catch (e) {
      emit(CharaterErrorState(
        error: 'Erro ao obter favoritos: ${e.toString()}',
        errorType: ErrorType.storage,
      ));
      return [];
    }
  }

  Future<void> clearFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_favoritesKey);
    
      if (listCharater?.listcharater != null) {
        for (var char in listCharater!.listcharater!) {
          char.favorite = false;
        }
      }

      emit(CharaterLoadedState(listCharater: listCharater!));
      
    } catch (e) {
      emit(CharaterErrorState(
        error: 'Erro ao limpar favoritos: ${e.toString()}',
        errorType: ErrorType.storage,
      ));
    }
  }

  Future<void> loadAndShowFavorites() async {
    emit(CharaterLoadingState());
    
    try {
      final favorites = await getFavorites();
      
      ModelListCharacter favoritesListCharacter = ModelListCharacter();
      favoritesListCharacter.listcharater = favorites;
      favoritesListCharacter.count = favorites.length;
      
      emit(CharaterLoadedState(listCharater: favoritesListCharacter));
      
    } catch (e) {
      emit(CharaterErrorState(
        error: 'Erro ao carregar favoritos: ${e.toString()}',
        errorType: ErrorType.storage,
        hasOfflineData: false,
      ));
    }
  }

  Future<bool> _hasOfflineData() async {
    try {
      final favorites = await getFavorites();
      return favorites.isNotEmpty;
    } catch (e) {
      return false;
    }
  }
}

class NetworkException implements Exception {
  final String message;
  NetworkException(this.message);
  
  @override
  String toString() => message;
}
