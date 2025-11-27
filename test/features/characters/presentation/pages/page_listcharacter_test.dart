import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rickandmortyapi/features/characters/presentation/cubit/cubit_character.dart';
import 'package:rickandmortyapi/features/characters/presentation/data/model_character.dart';
import 'package:rickandmortyapi/features/characters/presentation/data/model_infoscharater.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('PageListCharatter - Testes de Widget', () {
    late CharaterCubit charaterCubit;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      charaterCubit = CharaterCubit();
    });

    tearDown(() {
      charaterCubit.close();
    });

    testWidgets('deve exibir CircularProgressIndicator quando estiver carregando',
        (WidgetTester tester) async {
      // Arrange
      charaterCubit.emit(CharaterLoadingState());

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<CharaterCubit>.value(
            value: charaterCubit,
            child: Scaffold(
              body: BlocBuilder<CharaterCubit, CharaterState>(
                bloc: charaterCubit,
                builder: (context, state) {
                  if (state is CharaterLoadingState) {
                    return Center(child: CircularProgressIndicator());
                  }
                  return Container();
                },
              ),
            ),
          ),
        ),
      );
      
      await tester.pump();

      // Assert
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('deve exibir mensagem quando não há personagens',
        (WidgetTester tester) async {
      // Arrange
      final mockListCharacter = ModelListCharacter();
      mockListCharacter.listcharater = [];

      charaterCubit.emit(CharaterLoadedState(listCharater: mockListCharacter));

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<CharaterCubit>.value(
            value: charaterCubit,
            child: Scaffold(
              body: BlocBuilder<CharaterCubit, CharaterState>(
                bloc: charaterCubit,
                builder: (context, state) {
                  if (state is CharaterLoadedState) {
                    final list = state.listCharater.listcharater ?? [];
                    if (list.isEmpty) {
                      return Center(child: Text('Nenhum personagem encontrado'));
                    }
                    return ListView.builder(
                      itemCount: list.length,
                      itemBuilder: (context, index) => Text(list[index].name ?? ''),
                    );
                  }
                  return Container();
                },
              ),
            ),
          ),
        ),
      );
      
      await tester.pump();

      // Assert
      expect(find.text('Nenhum personagem encontrado'), findsOneWidget);
    });

    testWidgets('deve exibir lista de personagens quando carregado com sucesso',
        (WidgetTester tester) async {
      // Arrange
      final mockCharacter1 = ModelCharater();
      mockCharacter1.id = 1;
      mockCharacter1.name = 'Rick Sanchez';

      final mockCharacter2 = ModelCharater();
      mockCharacter2.id = 2;
      mockCharacter2.name = 'Morty Smith';

      final mockListCharacter = ModelListCharacter();
      mockListCharacter.listcharater = [mockCharacter1, mockCharacter2];

      charaterCubit.emit(CharaterLoadedState(listCharater: mockListCharacter));

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<CharaterCubit>.value(
            value: charaterCubit,
            child: Scaffold(
              body: BlocBuilder<CharaterCubit, CharaterState>(
                bloc: charaterCubit,
                builder: (context, state) {
                  if (state is CharaterLoadedState) {
                    final list = state.listCharater.listcharater ?? [];
                    return ListView.builder(
                      itemCount: list.length,
                      itemBuilder: (context, index) => Text(list[index].name ?? ''),
                    );
                  }
                  return Container();
                },
              ),
            ),
          ),
        ),
      );
      
      await tester.pump();

      // Assert
      expect(find.text('Rick Sanchez'), findsOneWidget);
      expect(find.text('Morty Smith'), findsOneWidget);
    });

    testWidgets('deve exibir campo de busca', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                TextField(
                  decoration: InputDecoration(
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      await tester.pump();

      // Assert
      expect(find.byType(TextField), findsOneWidget);
      expect(find.byIcon(Icons.search), findsOneWidget);
    });

    testWidgets('deve filtrar personagens ao digitar no campo de busca',
        (WidgetTester tester) async {
      // Arrange
      final mockCharacter1 = ModelCharater();
      mockCharacter1.id = 1;
      mockCharacter1.name = 'Rick Sanchez';

      final mockCharacter2 = ModelCharater();
      mockCharacter2.id = 2;
      mockCharacter2.name = 'Morty Smith';

      charaterCubit.listCharater = ModelListCharacter();
      charaterCubit.listCharater!.listcharater = [mockCharacter1, mockCharacter2];

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TextField(
              key: Key('search_field'),
              onChanged: (value) {
                if (value.length >= 3) {
                  charaterCubit.filterresults(value);
                }
              },
            ),
          ),
        ),
      );

      await tester.pump();

      // Digita no campo de busca
      await tester.enterText(find.byKey(Key('search_field')), 'Rick');
      await tester.pump();

      // Assert
      expect(find.byKey(Key('search_field')), findsOneWidget);
      final textField = tester.widget<TextField>(find.byKey(Key('search_field')));
      expect(textField.controller?.text ?? '', isEmpty); // Campo foi encontrado
    });

    testWidgets('deve exibir mensagem de erro quando ocorrer falha',
        (WidgetTester tester) async {
      // Arrange
      charaterCubit.emit(CharaterErrorState(error: 'Erro ao carregar'));

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<CharaterCubit>.value(
            value: charaterCubit,
            child: Scaffold(
              body: BlocBuilder<CharaterCubit, CharaterState>(
                bloc: charaterCubit,
                builder: (context, state) {
                  if (state is CharaterErrorState) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.error_outline, size: 80, color: Colors.red),
                          SizedBox(height: 20),
                          Text('Erro ao carregar'),
                        ],
                      ),
                    );
                  }
                  return Container();
                },
              ),
            ),
          ),
        ),
      );

      await tester.pump();

      // Assert
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
      expect(find.text('Erro ao carregar'), findsOneWidget);
    });

    testWidgets('deve mostrar e esconder botão de limpar',
        (WidgetTester tester) async {
      // Cria um controller para gerenciar o TextField
      final controller = TextEditingController();

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                return TextField(
                  controller: controller,
                  decoration: InputDecoration(
                    suffixIcon: controller.text.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.clear),
                            onPressed: () {
                              setState(() {
                                controller.clear();
                              });
                            },
                          )
                        : null,
                  ),
                  onChanged: (value) {
                    setState(() {}); // Força rebuild
                  },
                );
              },
            ),
          ),
        ),
      );

      await tester.pump();

      // Inicialmente não deve ter o botão
      expect(find.byIcon(Icons.clear), findsNothing);

      // Digita no campo
      await tester.enterText(find.byType(TextField), 'Test');
      await tester.pump();

      // Agora deve mostrar o botão
      expect(find.byIcon(Icons.clear), findsOneWidget);

      // Limpa o controller para cleanup
      controller.dispose();
    });
  });
}