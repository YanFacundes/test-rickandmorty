import 'package:flutter/material.dart';

class CompBackpage extends StatelessWidget {
  const CompBackpage({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
        appBar: AppBar(
          foregroundColor: Colors.white,
          backgroundColor: Color.fromARGB(255, 0, 27, 14),
          centerTitle: true,
          title: Image.asset('assets/logo.png', scale: 0.9,),
        ),
        body: Container(
          height: double.maxFinite,
          width: double.maxFinite,
          decoration: BoxDecoration(
            gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.fromARGB(255, 0, 27, 14),
                  Color(0xFF39FF14),
                ],
                stops: [
                  0.7,
                  1.0
                ]),
          ),
          child: SafeArea(child: Padding(
          padding: const EdgeInsets.only(top: 20, left: 10, right: 10),
            child: child,
          )),
        ),
    );
  }
}