import 'force_day_result.dart';

class ForceVerse {
  final String reference;
  final String text;
  final ForceWinner mood;

  const ForceVerse({
    required this.reference,
    required this.text,
    required this.mood,
  });
}

class ForceVerseCatalog {
  static const List<ForceVerse> encouragement = [
    ForceVerse(
      reference: 'Isaías 41:10',
      text:
          'Não temas, porque eu sou contigo; não te assombres, porque eu sou o teu Deus.',
      mood: ForceWinner.blue,
    ),
    ForceVerse(
      reference: 'Filipenses 4:13',
      text: 'Tudo posso naquele que me fortalece.',
      mood: ForceWinner.blue,
    ),
    ForceVerse(
      reference: 'Salmo 27:1',
      text: 'O Senhor é a minha luz e a minha salvação; de quem terei medo?',
      mood: ForceWinner.blue,
    ),
  ];

  static const List<ForceVerse> reflection = [
    ForceVerse(
      reference: '1 João 1:9',
      text:
          'Se confessarmos os nossos pecados, ele é fiel e justo para nos perdoar.',
      mood: ForceWinner.red,
    ),
    ForceVerse(
      reference: 'Provérbios 28:13',
      text:
          'Quem esconde os seus pecados não prospera, mas quem os confessa e os abandona encontra misericórdia.',
      mood: ForceWinner.red,
    ),
    ForceVerse(
      reference: 'Lamentações 3:22-23',
      text:
          'As misericórdias do Senhor são a causa de não sermos consumidos; renovam-se cada manhã.',
      mood: ForceWinner.red,
    ),
  ];

  static ForceVerse forResult(ForceWinner winner, String dateKey) {
    final list = winner == ForceWinner.blue ? encouragement : reflection;
    final seed = dateKey.codeUnits.fold<int>(0, (sum, value) => sum + value);
    return list[seed % list.length];
  }
}
