import 'dart:math';

class Reacao {
  final String nome;
  final int amigavel;
  final int neutro;
  final int agressivo;

  const Reacao(this.nome, this.amigavel, this.neutro, this.agressivo);

  String get distribuicao => '$amigavel/$neutro/$agressivo';
  String get descricao => '$nome ($distribuicao)';

  static const List<Reacao> todas = [
    Reacao('Bondoso', 6, 0, 0),
    Reacao('Gentil', 5, 1, 0),
    Reacao('Entusiasmado', 5, 0, 1),
    Reacao('Dócil', 4, 2, 0),
    Reacao('Firme', 4, 1, 1),
    Reacao('Volúvel', 4, 0, 2),
    Reacao('Calmo', 3, 3, 0),
    Reacao('Sociável', 3, 2, 1),
    Reacao('Audacioso', 3, 1, 2),
    Reacao('Psicopata', 3, 0, 3),
    Reacao('Reservado', 2, 4, 0),
    Reacao('Cauteloso', 2, 3, 1),
    Reacao('Equilibrado', 2, 2, 2),
    Reacao('Travesso', 2, 1, 3),
    Reacao('Atrevido', 2, 0, 4),
    Reacao('Preguiçoso', 1, 5, 0),
    Reacao('Desconfiado', 1, 4, 1),
    Reacao('Protetor', 1, 3, 2),
    Reacao('Irritadiço', 1, 2, 3),
    Reacao('Arrogante', 1, 1, 4),
    Reacao('Bravo', 1, 0, 5),
    Reacao('Indiferente', 0, 6, 0),
    Reacao('Tímido', 0, 5, 1),
    Reacao('Observador', 0, 4, 2),
    Reacao('Durão', 0, 3, 3),
    Reacao('Hostil', 0, 2, 4),
    Reacao('Furioso', 0, 1, 5),
    Reacao('Violento', 0, 0, 6),
  ];

  static Reacao porNome(String? nome, {String padrao = 'Equilibrado'}) {
    final procurado = (nome ?? '').trim().toLowerCase();
    for (final reacao in todas) {
      if (reacao.nome.toLowerCase() == procurado) return reacao;
    }
    return todas.firstWhere((r) => r.nome == padrao);
  }

  static String sortear({
    required String tipica1,
    required String tipica2,
    Random? random,
  }) {
    final rng = random ?? Random();
    final primeira = porNome(tipica1, padrao: 'Bravo').nome;
    final segunda = porNome(tipica2, padrao: 'Atrevido').nome;
    final tipicas = <String>{primeira, segunda}.toList();
    if (rng.nextInt(100) < 90) {
      return tipicas[rng.nextInt(tipicas.length)];
    }
    final outras = todas.where((r) => !tipicas.contains(r.nome)).toList();
    return outras[rng.nextInt(outras.length)].nome;
  }
}
