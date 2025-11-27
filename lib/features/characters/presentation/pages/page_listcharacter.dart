import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:rickandmortyapi/core/class_stylesxcolors.dart';
import 'package:rickandmortyapi/core/widgets/comp_backpage.dart';
import 'package:rickandmortyapi/features/characters/widgets/comp_cardbuttom.dart';
import 'package:rickandmortyapi/features/characters/widgets/comp_filter.dart';
import 'package:rickandmortyapi/core/widgets/comp_pilltag.dart';
import 'package:rickandmortyapi/features/characters/presentation/cubit/cubit_character.dart';
import 'package:rickandmortyapi/features/characters/presentation/pages/page_details.dart';
import 'package:rickandmortyapi/features/characters/presentation/pages/page_favorites.dart';
import 'package:rickandmortyapi/features/characters/widgets/error_handler.dart';

class PageListCharatter extends StatefulWidget {
  const PageListCharatter({super.key});

  @override
  State<PageListCharatter> createState() => _PageListCharatterState();
}

class _PageListCharatterState extends State<PageListCharatter> {
  late CharaterCubit charaterCubit;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    charaterCubit = CharaterCubit();
    charaterCubit.getListCharaters(null);
    
    
    _searchController.addListener(() {
      if (_searchController.text.length >= 3) {
        filterresults(_searchController.text);
      }    else if (_searchController.text.isEmpty) {
        filterresults(null);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    charaterCubit.close();
    super.dispose();
  }

  chargenewpage(String newurl){
    charaterCubit.getListCharaters(newurl);
  }

  filterresults(String? text){
    charaterCubit.filterresults(text);
  }
  

  @override
  Widget build(BuildContext context) {
    StyleText styleText = StyleText();

    return CompBackpage(
      child: BlocConsumer<CharaterCubit, CharaterState>(
        bloc: charaterCubit,
        listener: (context, state) {
          if (state is CharaterErrorState) {
            ErrorHandler.showErrorSnackBar(context, state);
          }
        },
        builder: (context, state) {
          if (state is CharaterInitialState || state is CharaterLoadingState) {
            return Center(
              child: CircularProgressIndicator(color: Colors.white),
            );
          }

          if (state is CharaterErrorState) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 80,
                    color: Colors.red,
                  ),
                  SizedBox(height: 20),
                  Text(
                    "Erro ao carregar",
                    style: styleText.menutitletext,
                  ),
                  SizedBox(height: 10),
                  if (state.hasOfflineData)
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => PageFavorites(),
                          ),
                        );
                      },
                      icon: Icon(Icons.star),
                      label: Text('Ver Favoritos Offline'),
                    ),
                ],
              ),
            );
          }

          if (state is CharaterLoadedState) {
            final listcharater = state.listCharater.listcharater ?? [];
                    
            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Text(
                    state.filter ? "Filters characters" : "Characters",
                    textAlign: TextAlign.center,
                    style: styleText.menutitletext,
                  ),
                ),
                
                
                if(!state.filter)
                navigatePersons(state),
                
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(right: 30, left: 30, bottom: 20, top: state.filter ? 20 : 0),
                    child: ComponentFilter(searchController: _searchController),
                  ),
                ),
                
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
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
                          mark: char.favorite,
                          setFavorite: (result) {
                            charaterCubit.setfavorite(index);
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
                
                navigatePersons(state),
              ],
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

  SliverToBoxAdapter navigatePersons(CharaterLoadedState state) {
    return SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            spacing: 30,                        
                            children: [
                              if(state.listCharater.prev != null)
                              PillTag(icon: 
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 5),
                                  child: FaIcon(FontAwesomeIcons.backward, color: Colors.white70,),
                              ), onTap: () => chargenewpage(state.listCharater.prev!),),
                              PillTag(label: 'Favorites', icon: Padding(
                                padding: const EdgeInsets.only(left: 8),
                                child: FaIcon(FontAwesomeIcons.solidStar, color: Colors.white70, size: 18,),
                              ), onTap: () {
                                Navigator.push(context, MaterialPageRoute(builder: (context) => const PageFavorites()));
                              },),
                              if(state.listCharater.next != null)
                              PillTag(icon: 
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 5),
                                  child: FaIcon(FontAwesomeIcons.forward, color: Colors.white70,),
                              ), onTap: () => chargenewpage(state.listCharater.next!),),
                            ],
                          ),
                        )
                      );
  }
}
