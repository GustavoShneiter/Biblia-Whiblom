class SpiritualLevel {
  final String name;
  final int requiredBlueDays;
  final String description;

  const SpiritualLevel({
    required this.name,
    required this.requiredBlueDays,
    required this.description,
  });
}

class SpiritualLevelCatalog {
  static const List<SpiritualLevel> levels = [
    SpiritualLevel(
      name: 'Discípulo',
      requiredBlueDays: 0,
      description: 'Primeiros passos de constância e atenção espiritual.',
    ),
    SpiritualLevel(
      name: 'Servo',
      requiredBlueDays: 7,
      description: 'Prática diária de serviço, oração e domínio próprio.',
    ),
    SpiritualLevel(
      name: 'Vigilante',
      requiredBlueDays: 21,
      description: 'Cuidado consciente com escolhas, palavras e atitudes.',
    ),
    SpiritualLevel(
      name: 'Guardião',
      requiredBlueDays: 45,
      description: 'Firmeza para proteger hábitos bons ao longo da rotina.',
    ),
    SpiritualLevel(
      name: 'Sentinela',
      requiredBlueDays: 75,
      description: 'Maturidade para perceber riscos antes que cresçam.',
    ),
    SpiritualLevel(
      name: 'Guerreiro da Fé',
      requiredBlueDays: 120,
      description: 'Perseverança espiritual cultivada com disciplina e graça.',
    ),
  ];
}
