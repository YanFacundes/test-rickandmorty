import 'package:flutter/material.dart';

class ButtonFavorite extends StatefulWidget {
  const ButtonFavorite({
    super.key,
    required this.markfavorite,
    this.mark = false
  });
  
  final void Function(bool) markfavorite;
  final bool mark;

  @override
  State<ButtonFavorite> createState() => _ButtonFavoriteState();
}

class _ButtonFavoriteState extends State<ButtonFavorite> {
  late bool mark; 

  @override
  void initState() {
    super.initState();
    mark = widget.mark;
  }

  @override
  void didUpdateWidget(ButtonFavorite oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mark != widget.mark) {
      setState(() {
        mark = widget.mark;
      });
    }
  }

  void markfavorite(){
    setState(() {
      mark = !mark;
    });
    widget.markfavorite(mark);
  }

  @override
  Widget build(BuildContext context) {
    final colorstar = mark ? Colors.yellow : Colors.white54;
    
    return IconButton(
      onPressed: markfavorite,
      iconSize: 34,
      icon: Icon(Icons.star, color: colorstar),
    );
  }
}