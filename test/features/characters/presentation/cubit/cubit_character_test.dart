import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rickandmortyapi/features/characters/presentation/cubit/cubit_character.dart';
import 'package:rickandmortyapi/features/characters/presentation/data/model_character.dart';
import 'package:rickandmortyapi/features/characters/presentation/data/model_infoscharater.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('CharaterCubit - Testes Unitários', () {
    late CharaterCubit charaterCubit;

    setUp(() {
      charaterCubit = CharaterCubit();
      SharedPreferences.setMockInitialValues({});
    });

    tearDown(() {
      charaterCubit.close();
    });

    test('Estado inicial deve ser CharaterInitialState', () {
      expect(charaterCubit.state, isA<CharaterInitialState>());
    });

    group('filterresults', () {
      test('deve filtrar personagens por nome corretamente', () async {
        // Arrange
        final mockCharacter1 = ModelCharater();
        mockCharacter1.id = 1;
        mockCharacter1.name = 'Rick Sanchez';
        mockCharacter1.status = 'Alive';

        final mockCharacter2 = ModelCharater();
        mockCharacter2.id = 2;
        mockCharacter2.name = 'Morty Smith';
        mockCharacter2.status = 'Alive';

        final mockCharacter3 = ModelCharater();
        mockCharacter3.id = 3;
        mockCharacter3.name = 'Summer Smith';
        mockCharacter3.status = 'Alive';

        charaterCubit.listCharater = ModelListCharacter();
        charaterCubit.listCharater!.listcharater = [
          mockCharacter1,
          mockCharacter2,
          mockCharacter3,
        ];

        // Act
        await charaterCubit.filterresults('Smith');

        // Assert
        final state = charaterCubit.state as CharaterLoadedState;
        expect(state.listCharater.listcharater?.length, 2);
        expect(state.listCharater.listcharater?[0].name, 'Morty Smith');
        expect(state.listCharater.listcharater?[1].name, 'Summer Smith');
        expect(state.filter, true);
      });

      test('deve retornar lista vazia quando não houver correspondência', () async {
        // Arrange
        final mockCharacter1 = ModelCharater();
        mockCharacter1.id = 1;
        mockCharacter1.name = 'Rick Sanchez';

        charaterCubit.listCharater = ModelListCharacter();
        charaterCubit.listCharater!.listcharater = [mockCharacter1];

        // Act
        await charaterCubit.filterresults('Pickle');

        // Assert
        final state = charaterCubit.state as CharaterLoadedState;
        expect(state.listCharater.listcharater?.length, 0);
      });

      test('deve ignorar maiúsculas/minúsculas na busca', () async {
        // Arrange
        final mockCharacter = ModelCharater();
        mockCharacter.id = 1;
        mockCharacter.name = 'Rick Sanchez';

        charaterCubit.listCharater = ModelListCharacter();
        charaterCubit.listCharater!.listcharater = [mockCharacter];

        // Act
        await charaterCubit.filterresults('rick');

        // Assert
        final state = charaterCubit.state as CharaterLoadedState;
        expect(state.listCharater.listcharater?.length, 1);
      });

      test('deve retornar lista completa quando filtro for null', () async {
        // Arrange
        final mockCharacter1 = ModelCharater();
        mockCharacter1.id = 1;
        mockCharacter1.name = 'Rick';

        final mockCharacter2 = ModelCharater();
        mockCharacter2.id = 2;
        mockCharacter2.name = 'Morty';

        charaterCubit.listCharater = ModelListCharacter();
        charaterCubit.listCharater!.listcharater = [mockCharacter1, mockCharacter2];

        // Act
        await charaterCubit.filterresults(null);

        // Assert
        final state = charaterCubit.state as CharaterLoadedState;
        expect(state.listCharater.listcharater?.length, 2);
        expect(state.filter, false);
      });
    });

    group('toggleFavorite', () {
      test('deve adicionar personagem aos favoritos', () async {
        // Arrange
        SharedPreferences.setMockInitialValues({});
        
        final character = ModelCharater();
        character.id = 1;
        character.name = 'Rick Sanchez';
        character.status = 'Alive';
        character.favorite = false;

        // Act
        await charaterCubit.toggleFavorite(character);

        // Assert
        expect(character.favorite, true);
        
        final favorites = await charaterCubit.getFavorites();
        expect(favorites.length, 1);
        expect(favorites[0].id, 1);
      });

      test('deve remover personagem dos favoritos', () async {
        // Arrange
        SharedPreferences.setMockInitialValues({});
        
        final character = ModelCharater();
        character.id = 1;
        character.name = 'Rick Sanchez';
        character.favorite = true;

        await charaterCubit.toggleFavorite(character);
        
        // Act
        await charaterCubit.toggleFavorite(character);

        // Assert
        expect(character.favorite, false);
        
        final favorites = await charaterCubit.getFavorites();
        expect(favorites.length, 0);
      });
    });
  });

  group('CharaterCubit - BlocTest', () {
    late CharaterCubit charaterCubit;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      charaterCubit = CharaterCubit();
    });

    tearDown(() {
      charaterCubit.close();
    });

    blocTest<CharaterCubit, CharaterState>(
      'deve emitir [CharaterLoadingState, CharaterLoadedState] quando filtrar',
      build: () {
        final mockCharacter = ModelCharater();
        mockCharacter.id = 1;
        mockCharacter.name = 'Rick Sanchez';

        charaterCubit.listCharater = ModelListCharacter();
        charaterCubit.listCharater!.listcharater = [mockCharacter];
        
        return charaterCubit;
      },
      act: (cubit) => cubit.filterresults('Rick'),
      expect: () => [
        isA<CharaterLoadingState>(),
        isA<CharaterLoadedState>(),
      ],
    );
  });
}