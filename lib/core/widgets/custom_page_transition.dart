import 'package:flutter/material.dart';

enum PageTransitionType { slide, fade, scale, rotation }

class CustomPageRoute<T> extends PageRouteBuilder<T> {
  final Widget page;
  final PageTransitionType transitionType;

  CustomPageRoute({
    required this.page,
    this.transitionType = PageTransitionType.slide, // default
  }) : super(
         pageBuilder: (context, animation, secondaryAnimation) => page,
         transitionDuration: const Duration(milliseconds: 400),
         reverseTransitionDuration: const Duration(milliseconds: 300),
         transitionsBuilder: (context, animation, secondaryAnimation, child) {
           switch (transitionType) {
             case PageTransitionType.fade:
               return FadeTransition(opacity: animation, child: child);

             case PageTransitionType.scale:
               return ScaleTransition(
                 scale: CurvedAnimation(
                   parent: animation,
                   curve: Curves.easeInOut,
                 ),
                 child: child,
               );

             case PageTransitionType.rotation:
               return RotationTransition(
                 turns: Tween<double>(begin: 0.8, end: 1.0).animate(
                   CurvedAnimation(parent: animation, curve: Curves.easeInOut),
                 ),
                 child: child,
               );

             case PageTransitionType.slide:
               const begin = Offset(1.0, 0.0); // right to left
               const end = Offset.zero;
               const curve = Curves.easeInOut;

               var tween = Tween(
                 begin: begin,
                 end: end,
               ).chain(CurveTween(curve: curve));

               return SlideTransition(
                 position: animation.drive(tween),
                 child: child,
               );
           }
         },
       );
}
