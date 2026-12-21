import '../models/item.dart';

class BonusItens {
  static String _normalizar(String texto) {
    return texto
        .toLowerCase()
        .replaceAll(RegExp(r'[áàãâä]'), 'a')
        .replaceAll(RegExp(r'[éèêë]'), 'e')
        .replaceAll(RegExp(r'[íìîï]'), 'i')
        .replaceAll(RegExp(r'[óòõôö]'), 'o')
        .replaceAll(RegExp(r'[úùûü]'), 'u')
        .replaceAll('ç', 'c');
  }

  static int _buscar(Item? item, String nome) {
    if (item == null || item.efeito.trim().isEmpty || nome.trim().isEmpty) {
      return 0;
    }

    final efeito = _normalizar(item.efeito);
    final atributo = _normalizar(nome.trim());
    final regex = RegExp(
      '(^|[^a-z0-9])${RegExp.escape(atributo)}\\s*([+-]\\s*\\d+)(?!\\d)',
    );

    var total = 0;

    for (final match in regex.allMatches(efeito)) {
      final valor = match.group(2)!.replaceAll(' ', '');
      total += int.tryParse(valor) ?? 0;
    }

    return total;
  }

  static int bonusCaracteristica(Item? item, String nome) {
    const nomes = {
      'forca': 'forca',
      'habilidade': 'habilidade',
      'resistencia': 'resistencia',
      'armadura': 'armadura',
      'defesa especial': 'defesa especial',
      'poder de fogo': 'poder de fogo',
    };

    final normalizado = _normalizar(nome.trim());
    final chave = nomes[normalizado];

    return chave == null ? 0 : _buscar(item, chave);
  }

  static int bonusPoder(Item? item, String tipo) {
    return _buscar(item, tipo);
  }
}
