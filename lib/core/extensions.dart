import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// filtrer la première lettre d’un mot ou de chaque mot dans une phrase.
extension StringExt on String {
  String get initials {
    final parts = trim().split(' ');
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  // Met la première lettre en majuscule si la chaîne n’est pas vide.
  
  String get capitalizeFirst =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';

// Vérifier l’adresse e-mail en s’assurant qu’elle contient un arobase et se termine par .com.
  bool get isValidEmail =>
      RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(this);
}

// Cette extension permet de formater un timestamp pour l’affichage dans le chat.
extension TimestampExt on Timestamp {
  String get chatTime {
    final dt = toDate();
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 1) return 'now'; // Si la différence est moins 1 min , on renvoie « now »
    if (diff.inHours < 1) return '${diff.inMinutes}m';
    if (diff.inDays < 1) return DateFormat('HH:mm').format(dt);
    if (diff.inDays < 7) return DateFormat('EEE').format(dt);
    return DateFormat('dd/MM/yy').format(dt);
  }

// formater la date complète j, mois, année, h et min 
  String get fullTime => DateFormat('HH:mm').format(toDate());

// fonction qui utilise condition permet de =>comment afficher temps dans conversation
  String get dateLabel {
    final dt = toDate();
    final now = DateTime.now();
    if (now.difference(dt).inDays == 0) return 'Today';
    if (now.difference(dt).inDays == 1) return 'Yesterday';
    return DateFormat('MMMM d, yyyy').format(dt);
  }
 // / Vérifie si c'est le même j ,le même mois et la même année
  bool isSameDay(Timestamp other) {
    final a = toDate(); final b = other.toDate();
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}

// Accès simplifié aux infos contextuelles dimensions d’écran, thème, etc.

extension ContextExt on BuildContext {
  double get screenWidth  => MediaQuery.of(this).size.width;
  double get screenHeight => MediaQuery.of(this).size.height;
  bool get isSmallScreen  => screenWidth < 360;
  ThemeData get theme     => Theme.of(this);
  TextTheme get textTheme => Theme.of(this).textTheme;
  ColorScheme get colors  => Theme.of(this).colorScheme;

  //méthode permet d’afficher rapidement un SnackBar (msg/notif  tomporaire)  

  void showSnack(String msg, {bool error = false}) {
    ScaffoldMessenger.of(this).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: error ? Colors.red.shade800 : null,
    ));
  }
}