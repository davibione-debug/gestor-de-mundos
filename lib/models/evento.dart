import 'item.dart';
import 'criatura.dart';
import 'npc.dart';
import 'encontro.dart';
import 'encontro_npc.dart';
import 'grupo.dart';
import 'grupo_npc.dart';
import 'periodo_dia.dart';

class Evento {
  final String id;
  final String nome;
  final String descricao;
  final String? cadastroBaseId;

  // Campos legados preservados para compatibilidade com Eventos antigos.
  final String localizacao;
  final String localizacaoTipo;
  final String localizacaoId;
  final int? legua;
  final List<String> aliados;
  final List<String> inimigos;
  final Criatura? criatura;
  final String nivelCriatura;

  final String efeito;
  final String inicio;
  final String duracao;
  final List<Item> itens;

  // Sistema de encontros equivalente ao Ponto de Interesse.
  final int nivelMinCriatura;
  final int nivelMaxCriatura;
  final Grupo encontrosCriaturas;
  final GrupoNPC encontrosAliados;
  final GrupoNPC encontrosInimigos;

  const Evento({
    required this.id,
    required this.nome,
    required this.descricao,
    this.cadastroBaseId,
    this.localizacao = '',
    this.localizacaoTipo = 'nenhuma',
    this.localizacaoId = '',
    this.legua,
    this.efeito = '',
    this.inicio = '',
    this.duracao = '',
    this.aliados = const [],
    this.inimigos = const [],
    this.criatura,
    this.nivelCriatura = '',
    this.itens = const [],
    this.nivelMinCriatura = 0,
    this.nivelMaxCriatura = 0,
    this.encontrosCriaturas = const Grupo(
      id: '',
      nome: '',
      diurno: [],
      noturno: [],
      pesca: [],
      surfe: [],
    ),
    this.encontrosAliados = const GrupoNPC(),
    this.encontrosInimigos = const GrupoNPC(),
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'nome': nome,
        'descricao': descricao,
        'cadastroBaseId': cadastroBaseId,
        'localizacao': localizacao,
        'localizacaoTipo': localizacaoTipo,
        'localizacaoId': localizacaoId,
        'legua': legua,
        'efeito': efeito,
        'inicio': inicio,
        'duracao': duracao,
        'aliados': List<String>.from(aliados),
        'inimigos': List<String>.from(inimigos),
        'criatura': criatura?.toMap(),
        'nivelCriatura': nivelCriatura,
        'itens': itens.map((item) => item.toMap()).toList(),
        'nivelMinCriatura': nivelMinCriatura,
        'nivelMaxCriatura': nivelMaxCriatura,
        'encontrosCriaturas': _grupoToMap(encontrosCriaturas),
        'encontrosAliados': _grupoNPCToMap(encontrosAliados),
        'encontrosInimigos': _grupoNPCToMap(encontrosInimigos),
      };

  factory Evento.fromMap(Map<String, dynamic> mapa) {
    Criatura? criatura;
    final criaturaRaw = mapa['criatura'];
    if (criaturaRaw is Map) {
      criatura = Criatura.fromMap(Map<String, dynamic>.from(criaturaRaw));
    }

    final tipo = mapa['localizacaoTipo']?.toString() ?? '';
    return Evento(
      id: mapa['id']?.toString() ?? '',
      nome: mapa['nome']?.toString() ?? '',
      descricao: mapa['descricao']?.toString() ?? '',
      cadastroBaseId: _textoNulo(mapa['cadastroBaseId']),
      localizacao: mapa['localizacao']?.toString() ?? '',
      localizacaoTipo: tipo.isEmpty ? 'nenhuma' : tipo,
      localizacaoId: mapa['localizacaoId']?.toString() ?? '',
      legua: _intNulo(mapa['legua']),
      efeito: mapa['efeito']?.toString() ?? '',
      inicio: mapa['inicio']?.toString() ?? '',
      duracao: mapa['duracao']?.toString() ?? '',
      aliados: _listaTexto(mapa['aliados'], mapa['npc']),
      inimigos: _listaTexto(mapa['inimigos']),
      criatura: criatura,
      nivelCriatura:
          mapa['nivelCriatura']?.toString() ?? criatura?.nivel.toString() ?? '',
      itens: _itensFromList(mapa['itens']),
      nivelMinCriatura: _int(mapa['nivelMinCriatura']),
      nivelMaxCriatura: _int(mapa['nivelMaxCriatura']),
      encontrosCriaturas: _grupoFromMap(mapa['encontrosCriaturas']),
      encontrosAliados: _grupoNPCFromMap(mapa['encontrosAliados']),
      encontrosInimigos: _grupoNPCFromMap(mapa['encontrosInimigos']),
    );
  }

  static Map<String, dynamic> _grupoToMap(Grupo grupo) => {
        'id': grupo.id,
        'nome': grupo.nome,
        'diurno': grupo.diurno.map(_encontroToMap).toList(),
        'noturno': grupo.noturno.map(_encontroToMap).toList(),
        'pesca': grupo.pesca.map(_encontroToMap).toList(),
        'surfe': grupo.surfe.map(_encontroToMap).toList(),
      };

  static Map<String, dynamic> _grupoNPCToMap(GrupoNPC grupo) => {
        'diurno': grupo.diurno.map(_encontroNPCToMap).toList(),
        'noturno': grupo.noturno.map(_encontroNPCToMap).toList(),
        'pesca': grupo.pesca.map(_encontroNPCToMap).toList(),
        'surfe': grupo.surfe.map(_encontroNPCToMap).toList(),
      };

  static Map<String, dynamic> _encontroToMap(Encontro e) => {
        'criatura': e.criatura.toMap(),
        'condicao': e.condicao,
        'raro': e.raro,
        'periodo': e.periodo?.name,
        'leguaMin': e.leguaMin,
        'leguaMax': e.leguaMax,
        'nivelFixo': e.nivelFixo,
        'fichaFixada': e.fichaFixada,
      };

  static Map<String, dynamic> _encontroNPCToMap(EncontroNPC e) => {
        'npc': e.npc.toMap(),
        'raro': e.raro,
        'periodo': e.periodo?.name,
        'leguaMin': e.leguaMin,
        'leguaMax': e.leguaMax,
      };

  static Grupo _grupoFromMap(dynamic valor) {
    if (valor is! Map) {
      return const Grupo(
          id: '', nome: '', diurno: [], noturno: [], pesca: [], surfe: []);
    }
    final m = Map<String, dynamic>.from(valor);
    return Grupo(
      id: m['id']?.toString() ?? '',
      nome: m['nome']?.toString() ?? '',
      diurno: _encontrosFromList(m['diurno']),
      noturno: _encontrosFromList(m['noturno']),
      pesca: _encontrosFromList(m['pesca']),
      surfe: _encontrosFromList(m['surfe']),
    );
  }

  static GrupoNPC _grupoNPCFromMap(dynamic valor) {
    if (valor is! Map) return const GrupoNPC();
    final m = Map<String, dynamic>.from(valor);
    return GrupoNPC(
      diurno: _encontrosNPCFromList(m['diurno']),
      noturno: _encontrosNPCFromList(m['noturno']),
      pesca: _encontrosNPCFromList(m['pesca']),
      surfe: _encontrosNPCFromList(m['surfe']),
    );
  }

  static List<Encontro> _encontrosFromList(dynamic valor) {
    if (valor is! List) return [];
    return valor
        .whereType<Map>()
        .map((raw) {
          final m = Map<String, dynamic>.from(raw);
          final c = m['criatura'];
          if (c is! Map) return null;
          return Encontro(
            criatura: Criatura.fromMap(Map<String, dynamic>.from(c)),
            condicao: m['condicao']?.toString() ?? '',
            raro: _bool(m['raro']),
            periodo: _periodo(m['periodo']),
            leguaMin: _intNulo(m['leguaMin']),
            leguaMax: _intNulo(m['leguaMax']),
            nivelFixo: _intNulo(m['nivelFixo']),
            fichaFixada: _bool(m['fichaFixada']),
          );
        })
        .whereType<Encontro>()
        .toList();
  }

  static List<EncontroNPC> _encontrosNPCFromList(dynamic valor) {
    if (valor is! List) return [];
    return valor
        .whereType<Map>()
        .map((raw) {
          final m = Map<String, dynamic>.from(raw);
          final n = m['npc'];
          if (n is! Map) return null;
          return EncontroNPC(
            npc: NPC.fromMap(Map<String, dynamic>.from(n)),
            raro: _bool(m['raro']),
            periodo: _periodo(m['periodo']),
            leguaMin: _intNulo(m['leguaMin']),
            leguaMax: _intNulo(m['leguaMax']),
          );
        })
        .whereType<EncontroNPC>()
        .toList();
  }

  static PeriodoDia? _periodo(dynamic valor) {
    final texto = valor?.toString();
    for (final p in PeriodoDia.values) {
      if (p.name == texto || p.texto == texto) return p;
    }
    return null;
  }

  static List<String> _listaTexto(dynamic valor, [dynamic legado]) {
    if (valor is List) {
      return valor
          .map((item) => item.toString().trim())
          .where((item) => item.isNotEmpty)
          .toSet()
          .toList();
    }
    if (legado != null && legado.toString().trim().isNotEmpty) {
      return [legado.toString().trim()];
    }
    return [];
  }

  static List<Item> _itensFromList(dynamic valor) {
    if (valor is! List) return [];
    return valor
        .whereType<Map>()
        .map((item) => Item.fromMap(Map<String, dynamic>.from(item)))
        .toList();
  }

  static int _int(dynamic valor) => _intNulo(valor) ?? 0;
  static int? _intNulo(dynamic valor) {
    if (valor == null) return null;
    if (valor is int) return valor;
    if (valor is num) return valor.round();
    return int.tryParse(valor.toString().trim());
  }

  static bool _bool(dynamic valor) =>
      valor == true || valor?.toString() == 'true';
  static String? _textoNulo(dynamic valor) {
    if (valor == null) return null;
    final texto = valor.toString().trim();
    return texto.isEmpty || texto == '-' ? null : texto;
  }
}
