import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:rickandmortyapi/core/class_stylesxcolors.dart';
import 'package:rickandmortyapi/core/widgets/comp_backpage.dart';
import 'package:rickandmortyapi/features/characters/widgets/comp_cardbuttom.dart';
import 'package:rickandmortyapi/features/characters/presentation/cubit/cubit_character.dart';
import 'package:rickandmortyapi/features/characters/presentation/pages/page_details.dart';

class PageFavorites extends StatefulWidget {
  const PageFavorites({super.key});

  @override
  State<PageFavorites> createState() => _PageFavoritesState();
}

class _PageFavoritesState extends State<PageFavorites> {
  late CharaterCubit charaterCubit;

  @override
  void initState() {
    super.initState();
    charaterCubit = CharaterCubit();
    charaterCubit.loadAndShowFavorites();
  }

  @override
  void dispose() {
    charaterCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    StyleText styleText = StyleText();

    return CompBackpage(
      child: BlocBuilder<CharaterCubit, CharaterState>(
            bloc: charaterCubit,
            builder: (context, state) {
          
              if (state is CharaterInitialState || state is CharaterLoadingState) {
                return Center(
                  child: CircularProgressIndicator(color: Colors.white,),
                );
              }
          
              if (state is CharaterLoadedState) {
                final listcharater = state.listCharater.listcharater ?? [];
                
                if (listcharater.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FaIcon(FontAwesomeIcons.star, size: 80, color: Colors.white54),
                        SizedBox(height: 20),
                        Text(
                          "No favorites yet",
                          style: styleText.menutitletext,
                        ),
                        SizedBox(height: 10),
                        Text(
                          "Start adding your favorite characters!",
                          style: TextStyle(color: Colors.white54),
                        ),
                      ],
                    ),
                  );
                }
                    
                return CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Text(
                        state.filter ? "Filtered Favorites" : "Favorites Characters",
                        textAlign: TextAlign.center,
                        style: styleText.menutitletext,
                      ),
                    ),
                    
                    
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
                      sliver: SliverGrid(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final char = listcharater[index];
                            return CardButtom(
                              urlimage: char.image,
                              title: char.name,
                              subtitle: char.status,
                              onTap: () {
                                Navigator.push(context, MaterialPageRoute(builder: (context) => PageDetails(infocharater: char,)));
                              },
                            );
                          },
                          childCount: listcharater.length,
                        ),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisSpacing: 15,
                          mainAxisSpacing: 15,
                          crossAxisCount: 2,
                        ),
                      ),
                    ),
                    
                  ],
                );
              }
              
              if (state is CharaterErrorState) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, size: 80, color: Colors.red),
                      SizedBox(height: 20),
                      Text(
                        "Error loading favorites",
                        style: styleText.menutitletext,
                      ),
                    ],
                  ),
                );
              }
              
              return Center(
                child: Text(
                  "No character available",
                  style: styleText.menutitletext,
                ),
              );

            },
          ),
    );
  }
}