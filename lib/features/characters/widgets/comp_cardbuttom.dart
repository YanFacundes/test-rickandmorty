import 'package:flutter/material.dart';
import 'package:rickandmortyapi/core/class_stylesxcolors.dart';
import 'package:rickandmortyapi/features/characters/widgets/comp_buttonfavorite.dart';

class CardButtom extends StatelessWidget {
  const CardButtom({
    super.key, 
    required this.onTap, 
    this.mark, 
    this.setFavorite,
    this.title, 
    this.subtitle, 
    this.urlimage, 
    this.size = 100
  });

  final VoidCallback onTap;
  final void Function(bool)? setFavorite;
  final bool? mark;
  final String? urlimage;
  final String? title;
  final String? subtitle;
  final double size;

  @override
  Widget build(BuildContext context) {
    StyleText textstyles = StyleText();

    return Card(
      borderOnForeground: false,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          children: [
            Container(
              alignment: Alignment.bottomCenter,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _buildImage(),
                  
                  if (title != null)
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        width: double.maxFinite,
                        height: size / 2.2,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(20), 
                            topRight: Radius.circular(20)
                          ),
                          color: Colors.black54
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              limitToTwoWords(title), 
                              style: textstyles.titletext, 
                              maxLines: 1,
                            ),
                            
                            if(subtitle != "unknown")
                              Text(
                                subtitle ?? '', 
                                style: textstyles.subtitletext,
                              )
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),

            if(mark != null && setFavorite != null)    
              Positioned( 
                right: 0,
                child: ButtonFavorite(
                  markfavorite: (result) => setFavorite!(result), 
                  mark: mark!,
                ), 
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildImage() {
    if (_isValidUrl(urlimage)) {
      return Image.network(
        urlimage!,
        fit: BoxFit.cover,
        colorBlendMode: BlendMode.srcATop,
        color: const Color.fromARGB(68, 0, 0, 0),
        errorBuilder: (context, error, stackTrace) {
          debugPrint('Erro ao carregar imagem de rede: $error');
          return _buildFallbackImage();
        },
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Center(
            child: CircularProgressIndicator(
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded /
                      loadingProgress.expectedTotalBytes!
                  : null,
              color: Colors.white,
            ),
          );
        },
      );
    }
    
    return _buildFallbackImage();
  }

  Widget _buildFallbackImage() {
    return Image.asset(
      "assets/rickoffline.png",
      fit: BoxFit.cover,
      colorBlendMode: BlendMode.srcATop,
      color: const Color.fromARGB(68, 0, 0, 0),
      errorBuilder: (context, error, stackTrace) {
        debugPrint('Erro ao carregar imagem de fallback: $error');
        return Container(
          color: Colors.grey[800],
          child: Center(
            child: Icon(
              Icons.person,
              size: 80,
              color: Colors.white24,
            ),
          ),
        );
      },
    );
  }

  bool _isValidUrl(String? url) {
    if (url == null || url.isEmpty) {
      return false;
    }
    
    try {
      final uri = Uri.parse(url);
      return uri.hasScheme && 
             (uri.scheme == 'http' || uri.scheme == 'https') &&
             uri.host.isNotEmpty;
    } catch (e) {
      debugPrint('URL inválida: $url - Erro: $e');
      return false;
    }
  }

  String limitToTwoWords(String? text) {
    if (text == null) {
      return '';
    }

    final words = text.trim().split(RegExp(r'\s+'));
    if (words.length <= 2) return text;
    return "${words[0]} ${words[1]}";
  }
}

