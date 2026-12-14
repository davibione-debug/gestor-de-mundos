import 'package:flutter/material.dart';

import '../bestiario/criatura_editar_screen.dart';
import '../npcs/npc_edit_screen.dart';
import '../itens/item_editar_screen.dart';
import '../../models/npc.dart';
import '../../repositories/npcs_repository.dart';

import 'package:shared_preferences/shared_preferences.dart';

import '../../models/evento.dart';
import '../../models/item.dart';
import '../../models/criatura.dart';
import '../../models/encontro.dart';
import '../../models/encontro_npc.dart';
import '../../models/grupo.dart';
import '../../models/grupo_npc.dart';
import '../../models/periodo_dia.dart';
import '../../repositories/itens_repository.dart';
import '../../repositories/criaturas_repository.dart';

class EventoEditScreen extends StatefulWidget {
  final Evento? evento;

  const EventoEditScreen({super.key, this.evento});

  @override
  State<EventoEditScreen> createState() => _EventoEditScreenState();
}

class _EventoEditScreenState extends State<EventoEditScreen> {
  final CriaturasRepository _criaturasRepository = CriaturasRepository();

  late final TextEditingController _nome;
  late final TextEditingController _descricao;
  late final TextEditingController _inicio;
  late final TextEditingController _duracao;
  late final TextEditingController _efeitos;
  late final TextEditingController _nivelMin;
  late final TextEditingController _nivelMax;

  Criatura? _criatura;
  String _nivelCriatura = '';
  String _nomeCriatura = 'Criatura';
  String _nomePersonagens = 'Personagens';
  String _nomeAliados = 'Aliados';
  String _nomeInimigos = 'Inimigos';
  List<String> _aliados = [];
  List<String> _inimigos = [];
  List<NPC> _personagensDisponiveis = [];
  List<Item> _itens = [];
  Grupo _encontrosCriaturas = const Grupo(
      id: '', nome: '', diurno: [], noturno: [], pesca: [], surfe: []);
  GrupoNPC _encontrosAliados = const GrupoNPC();
  GrupoNPC _encontrosInimigos = const GrupoNPC();

  @override
  void initState() {
    super.initState();

    final evento = widget.evento;
    _nome = TextEditingController(text: evento?.nome ?? '');
    _descricao = TextEditingController(text: evento?.descricao ?? '');
    _inicio = TextEditingController(text: evento?.inicio ?? '');
    _duracao = TextEditingController(text: evento?.duracao ?? '');
    _efeitos = TextEditingController(text: evento?.efeito ?? '');
    _nivelMin =
        TextEditingController(text: evento?.nivelMinCriatura.toString() ?? '0');
    _nivelMax =
        TextEditingController(text: evento?.nivelMaxCriatura.toString() ?? '0');

    _criatura = evento?.criatura;
    _nivelCriatura = evento?.nivelCriatura ?? '';
    _aliados = List<String>.from(evento?.aliados ?? const []);
    _inimigos = List<String>.from(evento?.inimigos ?? const []);
    _itens = List<Item>.from(evento?.itens ?? const []);
    _encontrosCriaturas = evento?.encontrosCriaturas ?? _encontrosCriaturas;
    _encontrosAliados = evento?.encontrosAliados ?? _encontrosAliados;
    _encontrosInimigos = evento?.encontrosInimigos ?? _encontrosInimigos;

    _carregarNomeCriatura();
    _carregarPersonagensLegados();
  }

  Future<void> _carregarNomeCriatura() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;

    String carregarNome(String chave, String padrao) {
      final valor = prefs.getString(chave)?.trim();
      return valor == null || valor.isEmpty ? padrao : valor;
    }

    setState(() {
      _nomeCriatura = carregarNome('nome_criatura', 'Criatura');
      _nomePersonagens = carregarNome('menu_personagens', 'Personagens');
      _nomeAliados = carregarNome('menu_aliados', 'Aliados');
      _nomeInimigos = carregarNome('menu_inimigos', 'Inimigos');
    });
  }

  @override
  void dispose() {
    _nome.dispose();
    _descricao.dispose();
    _inicio.dispose();
    _duracao.dispose();
    _efeitos.dispose();
    _nivelMin.dispose();
    _nivelMax.dispose();
    super.dispose();
  }

  Future<void> _carregarPersonagensLegados() async {
    final personagens = await NPCsRepository().carregar();
    if (!mounted) return;
    final porId = {for (final p in personagens) p.id: p};
    setState(() {
      _personagensDisponiveis = personagens;
      if (_encontrosAliados.diurno.isEmpty &&
          _encontrosAliados.noturno.isEmpty &&
          _encontrosAliados.pesca.isEmpty &&
          _encontrosAliados.surfe.isEmpty) {
        _encontrosAliados = GrupoNPC(diurno: [
          for (final id in _aliados)
            if (porId[id] != null) EncontroNPC(npc: porId[id]!),
        ]);
      }
      if (_encontrosInimigos.diurno.isEmpty &&
          _encontrosInimigos.noturno.isEmpty &&
          _encontrosInimigos.pesca.isEmpty &&
          _encontrosInimigos.surfe.isEmpty) {
        _encontrosInimigos = GrupoNPC(diurno: [
          for (final id in _inimigos)
            if (porId[id] != null) EncontroNPC(npc: porId[id]!),
        ]);
      }
      if (_encontrosCriaturas.diurno.isEmpty &&
          _encontrosCriaturas.noturno.isEmpty &&
          _encontrosCriaturas.pesca.isEmpty &&
          _encontrosCriaturas.surfe.isEmpty &&
          _criatura != null) {
        _encontrosCriaturas = Grupo(
          id: '',
          nome: '',
          diurno: [
            Encontro(
                criatura: _criatura!,
                condicao: '',
                nivelFixo: int.tryParse(_nivelCriatura))
          ],
          noturno: const [],
          pesca: const [],
          surfe: const [],
        );
      }
    });
  }

  void _adicionarEncontroCriatura(Criatura criatura) {
    setState(() {
      _encontrosCriaturas = Grupo(
        id: _encontrosCriaturas.id,
        nome: _encontrosCriaturas.nome,
        diurno: [
          ..._encontrosCriaturas.diurno,
          Encontro(criatura: criatura, condicao: '')
        ],
        noturno: _encontrosCriaturas.noturno,
        pesca: _encontrosCriaturas.pesca,
        surfe: _encontrosCriaturas.surfe,
      );
    });
  }

  void _adicionarEncontrosNPC(List<NPC> personagens, bool aliado) {
    final atual = aliado ? _encontrosAliados : _encontrosInimigos;
    final novos = personagens
        .where((p) => ![
              ...atual.diurno,
              ...atual.noturno,
              ...atual.pesca,
              ...atual.surfe,
            ].any((e) => e.npc.id == p.id))
        .map((p) => EncontroNPC(npc: p))
        .toList();
    final grupo = GrupoNPC(
      diurno: [...atual.diurno, ...novos],
      noturno: atual.noturno,
      pesca: atual.pesca,
      surfe: atual.surfe,
    );
    setState(() {
      if (aliado) {
        _encontrosAliados = grupo;
      } else {
        _encontrosInimigos = grupo;
      }
    });
  }

  Widget _listaEncontrosEditor() {
    return _secao('Faixa de níveis e encontros', [
      Row(
        children: [
          Expanded(child: _campo('Nível mínimo', _nivelMin)),
          const SizedBox(width: 10),
          Expanded(child: _campo('Nível máximo', _nivelMax)),
        ],
      ),
    ]);
  }

  Widget _cartaoEncontro({
    required String titulo,
    required String subtitulo,
    required IconData icone,
    required Color cor,
    required VoidCallback onEditar,
    required VoidCallback onExcluir,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFDFAF4),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF263F50),
          width: 2,
        ),
      ),
      child: ListTile(
        leading: Icon(icone, color: cor),
        title: Text(
          titulo,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        subtitle: subtitulo.isEmpty
            ? null
            : Text(
                subtitulo,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
        onTap: onEditar,
        trailing: Wrap(
          spacing: 0,
          children: [
            IconButton(
              tooltip: 'Editar encontro',
              icon: const Icon(Icons.edit_outlined),
              onPressed: onEditar,
            ),
            IconButton(
              tooltip: 'Excluir encontro',
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: onExcluir,
            ),
          ],
        ),
      ),
    );
  }

  String _resumoEncontroCriatura(Encontro encontro) {
    final partes = <String>[
      encontro.periodo?.texto ?? 'Qualquer período',
      encontro.raro ? 'Raro' : 'Comum',
      encontro.nivelFixo == null
          ? 'Nível aleatório na faixa'
          : 'Nível fixo ${encontro.nivelFixo}',
    ];

    if (encontro.leguaMin != null || encontro.leguaMax != null) {
      partes.add(
        'Léguas ${encontro.leguaMin ?? 0} a ${encontro.leguaMax ?? 'sem limite'}',
      );
    }

    if (encontro.condicao.trim().isNotEmpty) {
      partes.add(encontro.condicao.trim());
    }

    return partes.join(' - ');
  }

  String _resumoEncontroNPC(EncontroNPC encontro) {
    final partes = <String>[
      encontro.periodo?.texto ?? 'Qualquer período',
      encontro.raro ? 'Raro' : 'Comum',
    ];

    if (encontro.leguaMin != null || encontro.leguaMax != null) {
      partes.add(
        'Léguas ${encontro.leguaMin ?? 0} a ${encontro.leguaMax ?? 'sem limite'}',
      );
    }

    return partes.join(' - ');
  }

  Widget _buildSecaoCriaturas() {
    final encontros = [
      ..._encontrosCriaturas.diurno,
      ..._encontrosCriaturas.noturno,
      ..._encontrosCriaturas.pesca,
      ..._encontrosCriaturas.surfe,
    ];

    return _secao(_nomeCriatura, [
      if (encontros.isEmpty) const Text('Nenhum encontro cadastrado.'),
      ...encontros.map(
        (encontro) => _cartaoEncontro(
          titulo: encontro.criatura.nome,
          subtitulo: _resumoEncontroCriatura(encontro),
          icone: Icons.pets,
          cor: const Color(0xFFD64545),
          onEditar: () => _editarEncontroCriatura(encontro),
          onExcluir: () => _excluirEncontroCriatura(encontro),
        ),
      ),
      const SizedBox(height: 8),
      Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: _adicionarCriatura,
              child: const Text('Adicionar'),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: FilledButton.tonal(
              onPressed: _criarCriatura,
              child: const Text('Criar'),
            ),
          ),
        ],
      ),
    ]);
  }

  Widget _buildSecaoNPC(bool aliado) {
    final nome = aliado ? _nomeAliados : _nomeInimigos;
    final encontros = _linhasEncontrosNPC(aliado);

    return _secao(nome, [
      if (encontros.isEmpty) Text('Nenhum cadastro de ${nome.toLowerCase()}.'),
      ...encontros,
      const SizedBox(height: 8),
      Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => _adicionarPersonagem(aliado),
              child: const Text('Adicionar'),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: FilledButton.tonal(
              onPressed: () => _criarPersonagem(aliado),
              child: const Text('Criar'),
            ),
          ),
        ],
      ),
    ]);
  }

  List<Widget> _linhasEncontrosNPC(bool aliado) {
    final grupo = aliado ? _encontrosAliados : _encontrosInimigos;
    final ids = aliado ? _aliados : _inimigos;

    final encontros = <EncontroNPC>[
      ...grupo.diurno,
      ...grupo.noturno,
      ...grupo.pesca,
      ...grupo.surfe,
    ];

    for (final id in ids) {
      if (encontros.any((e) => e.npc.id == id)) continue;

      final personagem =
          _personagensDisponiveis.where((p) => p.id == id).firstOrNull;

      if (personagem != null) {
        encontros.add(EncontroNPC(npc: personagem));
      }
    }

    return encontros
        .map(
          (encontro) => _cartaoEncontro(
            titulo: encontro.npc.nome,
            subtitulo: _resumoEncontroNPC(encontro),
            icone: Icons.person_outline,
            cor: aliado ? const Color(0xFF3D73C9) : const Color(0xFFD64545),
            onEditar: () => _editarEncontroNPC(encontro, aliado),
            onExcluir: () => _excluirEncontroNPC(encontro, aliado),
          ),
        )
        .toList();
  }

  Grupo _alterarGrupoCriaturas(
    Grupo grupo,
    Encontro antigo,
    Encontro? novo,
  ) {
    List<Encontro> alterar(List<Encontro> lista) {
      final resultado = <Encontro>[];
      for (final encontro in lista) {
        if (identical(encontro, antigo)) {
          if (novo != null) resultado.add(novo);
        } else {
          resultado.add(encontro);
        }
      }
      return resultado;
    }

    return Grupo(
      id: grupo.id,
      nome: grupo.nome,
      diurno: alterar(grupo.diurno),
      noturno: alterar(grupo.noturno),
      pesca: alterar(grupo.pesca),
      surfe: alterar(grupo.surfe),
    );
  }

  GrupoNPC _alterarGrupoNPC(
    GrupoNPC grupo,
    EncontroNPC antigo,
    EncontroNPC? novo,
  ) {
    List<EncontroNPC> alterar(List<EncontroNPC> lista) {
      final resultado = <EncontroNPC>[];
      for (final encontro in lista) {
        if (identical(encontro, antigo)) {
          if (novo != null) resultado.add(novo);
        } else {
          resultado.add(encontro);
        }
      }
      return resultado;
    }

    return GrupoNPC(
      diurno: alterar(grupo.diurno),
      noturno: alterar(grupo.noturno),
      pesca: alterar(grupo.pesca),
      surfe: alterar(grupo.surfe),
    );
  }

  Future<bool> _confirmarExclusao(String mensagem) async {
    final resultado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir encontro?'),
        content: Text(mensagem),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    return resultado == true;
  }

  Future<void> _editarEncontroCriatura(Encontro encontro) async {
    final lista = await _criaturasRepository.carregar();
    if (!mounted) return;

    if (!lista.any((c) => c.id == encontro.criatura.id)) {
      lista.add(encontro.criatura);
    }

    final resultado = await showDialog<Encontro>(
      context: context,
      builder: (_) => _EncontroEventoDialog(
        criaturas: lista,
        nomeCriatura: _nomeCriatura,
        encontro: encontro,
      ),
    );

    if (resultado == null || !mounted) return;

    setState(() {
      _encontrosCriaturas = _alterarGrupoCriaturas(
        _encontrosCriaturas,
        encontro,
        resultado,
      );

      if (_criatura?.id == encontro.criatura.id) {
        _criatura = resultado.criatura;
        _nivelCriatura = resultado.nivelFixo?.toString() ?? '';
      }
    });
  }

  Future<void> _excluirEncontroCriatura(Encontro encontro) async {
    final confirmar = await _confirmarExclusao(
      'O encontro com "${encontro.criatura.nome}" será removido.',
    );

    if (!confirmar || !mounted) return;

    setState(() {
      _encontrosCriaturas = _alterarGrupoCriaturas(
        _encontrosCriaturas,
        encontro,
        null,
      );

      if (_criatura?.id == encontro.criatura.id) {
        final restantes = [
          ..._encontrosCriaturas.diurno,
          ..._encontrosCriaturas.noturno,
          ..._encontrosCriaturas.pesca,
          ..._encontrosCriaturas.surfe,
        ];

        _criatura = restantes.isEmpty ? null : restantes.first.criatura;
        _nivelCriatura = restantes.isEmpty
            ? ''
            : restantes.first.nivelFixo?.toString() ?? '';
      }
    });
  }

  Future<void> _editarEncontroNPC(
    EncontroNPC encontro,
    bool aliado,
  ) async {
    final personagens = await NPCsRepository().carregar();
    if (!mounted) return;

    if (!personagens.any((p) => p.id == encontro.npc.id)) {
      personagens.add(encontro.npc);
    }

    final resultado = await showDialog<EncontroNPC>(
      context: context,
      builder: (_) => _NPCEventoDialog(
        npcs: personagens,
        tipo: aliado ? _nomeAliados : _nomeInimigos,
        encontro: encontro,
      ),
    );

    if (resultado == null || !mounted) return;

    setState(() {
      final grupo = aliado ? _encontrosAliados : _encontrosInimigos;
      final atualizado = _alterarGrupoNPC(grupo, encontro, resultado);

      if (aliado) {
        _encontrosAliados = atualizado;
      } else {
        _encontrosInimigos = atualizado;
      }

      final ids = aliado ? _aliados : _inimigos;
      final antigoId = encontro.npc.id;
      final aindaExiste = [
        ...atualizado.diurno,
        ...atualizado.noturno,
        ...atualizado.pesca,
        ...atualizado.surfe,
      ].any((e) => e.npc.id == antigoId);

      if (!aindaExiste) {
        ids.removeWhere((id) => id == antigoId);
      }
      if (!ids.contains(resultado.npc.id)) {
        ids.add(resultado.npc.id);
      }
    });
  }

  Future<void> _excluirEncontroNPC(
    EncontroNPC encontro,
    bool aliado,
  ) async {
    final confirmar = await _confirmarExclusao(
      '"${encontro.npc.nome}" será removido deste evento.',
    );

    if (!confirmar || !mounted) return;

    setState(() {
      final grupo = aliado ? _encontrosAliados : _encontrosInimigos;
      final atualizado = _alterarGrupoNPC(grupo, encontro, null);

      if (aliado) {
        _encontrosAliados = atualizado;
      } else {
        _encontrosInimigos = atualizado;
      }

      final restantes = [
        ...atualizado.diurno,
        ...atualizado.noturno,
        ...atualizado.pesca,
        ...atualizado.surfe,
      ];

      if (!restantes.any((e) => e.npc.id == encontro.npc.id)) {
        final ids = aliado ? _aliados : _inimigos;
        ids.removeWhere((id) => id == encontro.npc.id);
      }
    });
  }

  Widget _campo(String titulo, TextEditingController controller,
      {int linhas = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: controller,
        minLines: linhas,
        maxLines: linhas == 1 ? 1 : null,
        decoration: InputDecoration(
          labelText: titulo,
          border: const OutlineInputBorder(),
          alignLabelWithHint: linhas > 1,
        ),
      ),
    );
  }

  Widget _secao(String titulo, List<Widget> filhos) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFDFAF4), // Fundo bege
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: const Color(0xFF263F50), // Borda escura
          width: 2,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A000000), // Sombra sólida
            offset: Offset(0, 3),
            blurRadius: 0,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: Color(0xFF172F3D),
            ),
          ),
          const SizedBox(height: 14),
          ...filhos,
        ],
      ),
    );
  }

  Future<T?> _escolher<T>({
    required String titulo,
    required List<T> opcoes,
    required String Function(T) rotulo,
  }) {
    return showDialog<T>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(titulo),
        content: SizedBox(
          width: double.maxFinite,
          child: opcoes.isEmpty
              ? const Text('Nenhum cadastro disponível.')
              : ListView(
                  shrinkWrap: true,
                  children: opcoes
                      .map((opcao) => ListTile(
                            title: Text(rotulo(opcao)),
                            onTap: () => Navigator.pop(context, opcao),
                          ))
                      .toList(),
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
        ],
      ),
    );
  }

  Future<void> _adicionarCriatura() async {
    final lista = await _criaturasRepository.carregar();
    if (!mounted) return;
    if (lista.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nenhuma criatura cadastrada.')),
      );
      return;
    }
    final resultado = await showDialog<Encontro>(
      context: context,
      builder: (_) =>
          _EncontroEventoDialog(criaturas: lista, nomeCriatura: _nomeCriatura),
    );
    if (resultado == null || !mounted) return;
    setState(() {
      _encontrosCriaturas = Grupo(
        id: _encontrosCriaturas.id,
        nome: _encontrosCriaturas.nome,
        diurno: [..._encontrosCriaturas.diurno, resultado],
        noturno: _encontrosCriaturas.noturno,
        pesca: _encontrosCriaturas.pesca,
        surfe: _encontrosCriaturas.surfe,
      );
      _criatura ??= resultado.criatura;
      if (_nivelCriatura.isEmpty)
        _nivelCriatura = resultado.criatura.nivel.toString();
    });
  }

  Future<void> _criarCriatura() async {
    final nova = Criatura(
      nome: '',
      numero: null,
      nivel: 1,
      lendario: false,
      tipos: const [],
      superEfetivo: '',
      poucoEfetivo: '',
      imune: '',
      efetividadeTipo: '',
      forca: 0,
      habilidade: 0,
      resistencia: 0,
      armadura: 0,
      defesaEspecial: 0,
      poderDeFogo: 0,
      moves: const [],
      pontosMoveProgressao: 0,
      poderes: const [],
      poderesExtras: 0,
      pv: 0,
      pe: 0,
      localizacao: '',
    );

    final resultado = await Navigator.push<Criatura>(
      context,
      MaterialPageRoute(
        builder: (_) => CriaturaEditarScreen(
          criatura: nova,
          novo: true,
        ),
      ),
    );

    if (resultado != null && mounted) {
      _adicionarEncontroCriatura(resultado);
      setState(() {
        _criatura = resultado;
        _nivelCriatura = resultado.nivel.toString();
      });
    }
  }

  Future<void> _editarCriatura() async {
    final criaturaAtual = _criatura;
    if (criaturaAtual == null) return;

    final resultado = await Navigator.push<Criatura>(
      context,
      MaterialPageRoute(
        builder: (_) => CriaturaEditarScreen(
          criatura: criaturaAtual,
          salvarNoRepositorio: false,
        ),
      ),
    );

    if (resultado != null && mounted) {
      setState(() {
        final atualizada = resultado.comNivel(
          resultado.nivel,
          valoresPlanilhaFixos: resultado.valoresPlanilhaFixos,
        );
        _criatura = atualizada;
        _nivelCriatura = resultado.nivel.toString();
        List<Encontro> atualizarLista(List<Encontro> lista) => lista.map((e) {
              if (e.criatura.id != criaturaAtual.id) return e;
              return Encontro(
                criatura: atualizada,
                condicao: e.condicao,
                raro: e.raro,
                periodo: e.periodo,
                leguaMin: e.leguaMin,
                leguaMax: e.leguaMax,
                nivelFixo: e.nivelFixo,
                fichaFixada: e.fichaFixada,
              );
            }).toList();
        _encontrosCriaturas = Grupo(
          id: _encontrosCriaturas.id,
          nome: _encontrosCriaturas.nome,
          diurno: atualizarLista(_encontrosCriaturas.diurno),
          noturno: atualizarLista(_encontrosCriaturas.noturno),
          pesca: atualizarLista(_encontrosCriaturas.pesca),
          surfe: atualizarLista(_encontrosCriaturas.surfe),
        );
      });
    }
  }

  Future<void> _adicionarPersonagem(bool aliado) async {
    final personagens = await NPCsRepository().carregar();
    if (!mounted) return;
    if (personagens.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nenhum personagem cadastrado.')),
      );
      return;
    }
    final resultado = await showDialog<EncontroNPC>(
      context: context,
      builder: (_) => _NPCEventoDialog(
        npcs: personagens.where((p) => p.cadastroBaseId == null).toList(),
        tipo: aliado ? _nomeAliados : _nomeInimigos,
      ),
    );
    if (resultado == null || !mounted) return;
    setState(() {
      final ids = aliado ? _aliados : _inimigos;
      if (!ids.contains(resultado.npc.id)) ids.add(resultado.npc.id);
      _personagensDisponiveis = personagens;
      final atual = aliado ? _encontrosAliados : _encontrosInimigos;
      final grupo = GrupoNPC(
        diurno: [...atual.diurno, resultado],
        noturno: atual.noturno,
        pesca: atual.pesca,
        surfe: atual.surfe,
      );
      if (aliado) {
        _encontrosAliados = grupo;
      } else {
        _encontrosInimigos = grupo;
      }
    });
  }

  Future<void> _criarPersonagem(bool aliado) async {
    final novo = NPC(
      id: '',
      nome: '',
      tipo: aliado ? 'Aliado' : 'Inimigo',
      descricao: '',
    );

    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => NPCEditScreen(npc: novo, novo: true),
      ),
    );

    if (!mounted) return;

    final personagens = await NPCsRepository().carregar();
    if (!mounted) return;

    final bases = personagens
        .where((p) => p.cadastroBaseId == null && p.id.trim().isNotEmpty)
        .toList()
      ..sort((a, b) => a.nome.toLowerCase().compareTo(b.nome.toLowerCase()));

    final escolhidos = await showDialog<List<NPC>>(
      context: context,
      builder: (dialogContext) {
        final selecionados = <String>{};
        var filtro = '';
        return StatefulBuilder(
          builder: (context, atualizarDialogo) => AlertDialog(
            title: const Text('Selecionar Personagem criado'),
            content: SizedBox(
              width: double.maxFinite,
              height: 420,
              child: Column(
                children: [
                  TextField(
                    decoration: InputDecoration(
                      labelText: 'Buscar $_nomePersonagens',
                      prefixIcon: Icon(Icons.search),
                    ),
                    onChanged: (valor) =>
                        atualizarDialogo(() => filtro = valor),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: ListView(
                      children: bases
                          .where((p) => p.nome
                              .toLowerCase()
                              .contains(filtro.toLowerCase()))
                          .map((p) => CheckboxListTile(
                                value: selecionados.contains(p.id),
                                title: Text(p.nome),
                                onChanged: (marcado) => atualizarDialogo(() {
                                  if (marcado == true) {
                                    selecionados.add(p.id);
                                  } else {
                                    selecionados.remove(p.id);
                                  }
                                }),
                              ))
                          .toList(),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(
                  dialogContext,
                  bases.where((p) => selecionados.contains(p.id)).toList(),
                ),
                child: const Text('Adicionar selecionados'),
              ),
            ],
          ),
        );
      },
    );

    if (escolhidos == null || !mounted) return;
    setState(() {
      final destino = aliado ? _aliados : _inimigos;
      for (final personagem in escolhidos) {
        if (!destino.contains(personagem.id)) {
          destino.add(personagem.id);
        }
      }
      _personagensDisponiveis = bases;
    });
    _adicionarEncontrosNPC(escolhidos, aliado);
  }

  Future<void> _adicionarItem() async {
    final lista = await ItensRepository().carregar();
    if (!mounted) return;

    final escolhido = await showDialog<Item>(
      context: context,
      builder: (_) => _SelecionarItemEventoDialog(itens: lista),
    );

    if (escolhido == null || !mounted) return;

    final quantidade = await _solicitarQuantidade();
    if (quantidade == null || !mounted) return;

    setState(() {
      _itens.add(escolhido.copyWith(quantidade: quantidade));
    });
  }

  Future<int?> _solicitarQuantidade({int inicial = 1}) async {
    final controller = TextEditingController(text: inicial.toString());

    final resultado = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Quantidade do item'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Quantidade',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              final valor = int.tryParse(controller.text.trim());
              if (valor == null || valor < 1) return;
              Navigator.pop(dialogContext, valor);
            },
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );

    controller.dispose();
    return resultado;
  }

  Future<void> _criarItem() async {
    final criado = await Navigator.push<Item>(
      context,
      MaterialPageRoute(
        builder: (_) => ItemEditarScreen(
          item: const Item(
            nome: '',
            tipo: '',
            custoEmCreditos: 0,
            efeito: '',
          ),
          novo: true,
        ),
      ),
    );

    if (criado == null || !mounted) return;

    final quantidade = await _solicitarQuantidade();
    if (quantidade == null || !mounted) return;

    setState(() {
      _itens.add(criado.copyWith(quantidade: quantidade));
    });
  }

  List<Widget> _tilesPersonagens(List<String> ids, bool aliado) {
    return [
      if (ids.isNotEmpty)
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: ids.map((id) {
            final personagem =
                _personagensDisponiveis.where((p) => p.id == id).firstOrNull;
            final nome = personagem?.nome ?? id;
            return SizedBox(
              width: 104,
              height: 104,
              child: Card(
                child: InkWell(
                  onTap: () => setState(() {
                    (aliado ? _aliados : _inimigos).remove(id);
                    if (aliado) {
                      _encontrosAliados = GrupoNPC(
                        diurno: _encontrosAliados.diurno
                            .where((e) => e.npc.id != id)
                            .toList(),
                        noturno: _encontrosAliados.noturno
                            .where((e) => e.npc.id != id)
                            .toList(),
                        pesca: _encontrosAliados.pesca
                            .where((e) => e.npc.id != id)
                            .toList(),
                        surfe: _encontrosAliados.surfe
                            .where((e) => e.npc.id != id)
                            .toList(),
                      );
                    } else {
                      _encontrosInimigos = GrupoNPC(
                        diurno: _encontrosInimigos.diurno
                            .where((e) => e.npc.id != id)
                            .toList(),
                        noturno: _encontrosInimigos.noturno
                            .where((e) => e.npc.id != id)
                            .toList(),
                        pesca: _encontrosInimigos.pesca
                            .where((e) => e.npc.id != id)
                            .toList(),
                        surfe: _encontrosInimigos.surfe
                            .where((e) => e.npc.id != id)
                            .toList(),
                      );
                    }
                  }),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Center(
                      child: Text(
                        nome,
                        textAlign: TextAlign.center,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
    ];
  }

  void _salvar() {
    final antigo = widget.evento;

    Navigator.pop(
      context,
      Evento(
        id: antigo?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        nome: _nome.text.trim(),
        descricao: _descricao.text.trim(),
        cadastroBaseId: antigo?.cadastroBaseId,
        localizacao: antigo?.localizacao ?? '',
        localizacaoTipo: antigo?.localizacaoTipo ?? 'nenhuma',
        localizacaoId: antigo?.localizacaoId ?? '',
        legua: antigo?.legua,
        efeito: _efeitos.text.trim(),
        inicio: _inicio.text.trim(),
        duracao: _duracao.text.trim(),
        aliados: List<String>.from(_aliados),
        inimigos: List<String>.from(_inimigos),
        criatura: _criatura,
        nivelCriatura: _nivelCriatura,
        itens: List<Item>.from(_itens),
        nivelMinCriatura: int.tryParse(_nivelMin.text.trim()) ?? 0,
        nivelMaxCriatura: int.tryParse(_nivelMax.text.trim()) ?? 0,
        encontrosCriaturas: _encontrosCriaturas,
        encontrosAliados: _encontrosAliados,
        encontrosInimigos: _encontrosInimigos,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Evento')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _campo('Nome', _nome),
            _campo('Descrição', _descricao, linhas: 3),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _campo('Início', _inicio)),
                const SizedBox(width: 10),
                Expanded(child: _campo('Duração', _duracao)),
              ],
            ),
            _campo('Efeitos', _efeitos, linhas: 3),
            _buildSecaoCriaturas(),
            _buildSecaoNPC(true),
            _buildSecaoNPC(false),
            _listaEncontrosEditor(),
            _secao('Item', [
              if (_itens.isNotEmpty)
                ..._itens.asMap().entries.map(
                      (entrada) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          '${entrada.value.nome} x${entrada.value.quantidade}',
                        ),
                        trailing: Wrap(
                          spacing: 0,
                          children: [
                            IconButton(
                              tooltip: 'Alterar quantidade',
                              icon: const Icon(Icons.edit_outlined),
                              onPressed: () async {
                                final quantidade = await _solicitarQuantidade(
                                  inicial: entrada.value.quantidade,
                                );
                                if (quantidade == null || !mounted) return;
                                setState(() {
                                  _itens[entrada.key] = entrada.value.copyWith(
                                    quantidade: quantidade,
                                  );
                                });
                              },
                            ),
                            IconButton(
                              tooltip: 'Remover',
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => setState(
                                () => _itens.removeAt(entrada.key),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _adicionarItem,
                      child: const Text('Adicionar'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.tonal(
                      onPressed: _criarItem,
                      child: const Text('Criar'),
                    ),
                  ),
                ],
              ),
            ]),
            const SizedBox(height: 8),
            SizedBox(
              height: 52,
              child: FilledButton.icon(
                onPressed: _salvar,
                icon: const Icon(Icons.save),
                label: const Text('Salvar Evento'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EncontroEventoDialog extends StatefulWidget {
  final List<Criatura> criaturas;
  final String nomeCriatura;
  final Encontro? encontro;

  const _EncontroEventoDialog({
    required this.criaturas,
    required this.nomeCriatura,
    this.encontro,
  });

  @override
  State<_EncontroEventoDialog> createState() => _EncontroEventoDialogState();
}

class _EncontroEventoDialogState extends State<_EncontroEventoDialog> {
  Criatura? _criatura;
  PeriodoDia? _periodo;
  bool _raro = false;

  late final TextEditingController _busca;
  late final TextEditingController _nivel;
  late final TextEditingController _leguaMin;
  late final TextEditingController _leguaMax;
  late final TextEditingController _condicao;

  @override
  void initState() {
    super.initState();
    final encontro = widget.encontro;

    _criatura = encontro?.criatura;
    _periodo = encontro?.periodo;
    _raro = encontro?.raro ?? false;

    _busca = TextEditingController();
    _nivel = TextEditingController(
      text: encontro?.nivelFixo?.toString() ?? '',
    );
    _leguaMin = TextEditingController(
      text: encontro?.leguaMin?.toString() ?? '',
    );
    _leguaMax = TextEditingController(
      text: encontro?.leguaMax?.toString() ?? '',
    );
    _condicao = TextEditingController(
      text: encontro?.condicao ?? '',
    );
  }

  @override
  void dispose() {
    _busca.dispose();
    _nivel.dispose();
    _leguaMin.dispose();
    _leguaMax.dispose();
    _condicao.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final termo = _busca.text.trim().toLowerCase();
    final lista = termo.isEmpty
        ? <Criatura>[]
        : widget.criaturas
            .where((c) =>
                c.nome.toLowerCase().contains(termo) ||
                c.numero.toString().contains(termo))
            .take(20)
            .toList();

    return AlertDialog(
      title: Text(
        widget.encontro == null ? 'Adicionar encontro' : 'Editar encontro',
      ),
      content: SizedBox(
        width: 500,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _busca,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: 'Buscar ${widget.nomeCriatura}',
                  prefixIcon: const Icon(Icons.search),
                ),
              ),
              if (lista.isNotEmpty)
                Container(
                  constraints: const BoxConstraints(maxHeight: 180),
                  child: ListView(
                    shrinkWrap: true,
                    children: lista
                        .map((c) => ListTile(
                              dense: true,
                              title: Text(c.nome),
                              selected: _criatura?.id == c.id,
                              onTap: () => setState(() {
                                _criatura = c;
                                _busca.clear();
                              }),
                            ))
                        .toList(),
                  ),
                ),
              if (_criatura != null)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.pets),
                  title: Text(
                    _criatura!.nome,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              DropdownButtonFormField<PeriodoDia?>(
                initialValue: _periodo,
                decoration: const InputDecoration(labelText: 'Período'),
                items: [
                  const DropdownMenuItem<PeriodoDia?>(
                    value: null,
                    child: Text('Qualquer'),
                  ),
                  ...PeriodoDia.values
                      .where((p) => p != PeriodoDia.qualquer)
                      .map((p) => DropdownMenuItem<PeriodoDia?>(
                            value: p,
                            child: Text(p.texto),
                          )),
                ],
                onChanged: (v) => setState(() => _periodo = v),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _nivel,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Nível fixo',
                  hintText: 'Vazio = nível aleatório na faixa',
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _leguaMin,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Légua mínima',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _leguaMax,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Légua máxima',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _condicao,
                decoration: const InputDecoration(
                  labelText: 'Condição',
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Encontro raro'),
                value: _raro,
                onChanged: (v) => setState(() => _raro = v),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _criatura == null
              ? null
              : () => Navigator.pop(
                    context,
                    Encontro(
                      criatura: _criatura!,
                      condicao: _condicao.text.trim(),
                      raro: _raro,
                      periodo: _periodo,
                      nivelFixo: int.tryParse(_nivel.text.trim()),
                      leguaMin: int.tryParse(_leguaMin.text.trim()),
                      leguaMax: int.tryParse(_leguaMax.text.trim()),
                      fichaFixada: widget.encontro?.fichaFixada ?? false,
                    ),
                  ),
          child: const Text('Salvar'),
        ),
      ],
    );
  }
}

class _NPCEventoDialog extends StatefulWidget {
  final List<NPC> npcs;
  final String tipo;
  final EncontroNPC? encontro;

  const _NPCEventoDialog({
    required this.npcs,
    required this.tipo,
    this.encontro,
  });

  @override
  State<_NPCEventoDialog> createState() => _NPCEventoDialogState();
}

class _NPCEventoDialogState extends State<_NPCEventoDialog> {
  NPC? _npc;
  PeriodoDia? _periodo;
  bool _raro = false;

  late final TextEditingController _busca;
  late final TextEditingController _leguaMin;
  late final TextEditingController _leguaMax;

  @override
  void initState() {
    super.initState();
    _npc = widget.encontro?.npc;
    _periodo = widget.encontro?.periodo;
    _raro = widget.encontro?.raro ?? false;

    _busca = TextEditingController();
    _leguaMin = TextEditingController(
      text: widget.encontro?.leguaMin?.toString() ?? '',
    );
    _leguaMax = TextEditingController(
      text: widget.encontro?.leguaMax?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _busca.dispose();
    _leguaMin.dispose();
    _leguaMax.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final termo = _busca.text.trim().toLowerCase();
    final lista = widget.npcs
        .where((n) =>
            termo.isEmpty ||
            n.nome.toLowerCase().contains(termo) ||
            n.descricao.toLowerCase().contains(termo))
        .toList();

    return AlertDialog(
      title: Text(
        widget.encontro == null
            ? 'Adicionar ${widget.tipo}'
            : 'Editar ${widget.tipo}',
      ),
      content: SizedBox(
        width: 500,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _busca,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Buscar personagem',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                constraints: const BoxConstraints(maxHeight: 180),
                child: ListView(
                  shrinkWrap: true,
                  children: lista
                      .map((n) => ListTile(
                            dense: true,
                            title: Text(n.nome),
                            selected: _npc?.id == n.id,
                            onTap: () => setState(() => _npc = n),
                          ))
                      .toList(),
                ),
              ),
              if (_npc != null)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.person_outline),
                  title: Text(
                    _npc!.nome,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              DropdownButtonFormField<PeriodoDia?>(
                initialValue: _periodo,
                decoration: const InputDecoration(labelText: 'Período'),
                items: [
                  const DropdownMenuItem<PeriodoDia?>(
                    value: null,
                    child: Text('Qualquer'),
                  ),
                  ...PeriodoDia.values
                      .where((p) => p != PeriodoDia.qualquer)
                      .map((p) => DropdownMenuItem<PeriodoDia?>(
                            value: p,
                            child: Text(p.texto),
                          )),
                ],
                onChanged: (v) => setState(() => _periodo = v),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _leguaMin,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Légua mínima',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _leguaMax,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Légua máxima',
                      ),
                    ),
                  ),
                ],
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Encontro raro'),
                value: _raro,
                onChanged: (v) => setState(() => _raro = v),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _npc == null
              ? null
              : () => Navigator.pop(
                    context,
                    EncontroNPC(
                      npc: _npc!,
                      raro: _raro,
                      periodo: _periodo,
                      leguaMin: int.tryParse(_leguaMin.text.trim()),
                      leguaMax: int.tryParse(_leguaMax.text.trim()),
                    ),
                  ),
          child: const Text('Salvar'),
        ),
      ],
    );
  }
}

class _SelecionarItemEventoDialog extends StatefulWidget {
  final List<Item> itens;

  const _SelecionarItemEventoDialog({required this.itens});

  @override
  State<_SelecionarItemEventoDialog> createState() =>
      _SelecionarItemEventoDialogState();
}

class _SelecionarItemEventoDialogState
    extends State<_SelecionarItemEventoDialog> {
  static const String _todosTipos = '*';

  final TextEditingController _busca = TextEditingController();

  late final List<String> _tipos;
  String _tipoSelecionado = _todosTipos;

  @override
  void initState() {
    super.initState();
    _tipos = widget.itens.map((item) => item.tipo.trim()).toSet().toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  }

  @override
  void dispose() {
    _busca.dispose();
    super.dispose();
  }

  List<Item> get _itensFiltrados {
    final termo = _busca.text.trim().toLowerCase();
    final temFiltro = termo.isNotEmpty || _tipoSelecionado != _todosTipos;
    if (!temFiltro) return [];

    return widget.itens.where((item) {
      final correspondeNome =
          termo.isEmpty || item.nome.toLowerCase().contains(termo);
      final correspondeTipo = _tipoSelecionado == _todosTipos ||
          item.tipo.trim() == _tipoSelecionado;
      return correspondeNome && correspondeTipo;
    }).toList()
      ..sort((a, b) => a.nome.toLowerCase().compareTo(b.nome.toLowerCase()));
  }

  @override
  Widget build(BuildContext context) {
    final temFiltro =
        _busca.text.trim().isNotEmpty || _tipoSelecionado != _todosTipos;
    final resultados = _itensFiltrados;
    final quantidadeVisivel = resultados.length > 3 ? 3 : resultados.length;

    return AlertDialog(
      title: const Text('Selecionar item'),
      content: SizedBox(
        width: 520,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _busca,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Buscar por nome',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: _tipoSelecionado,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Tipo',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              items: [
                const DropdownMenuItem<String>(
                  value: _todosTipos,
                  child: Text('Todos'),
                ),
                ..._tipos.map(
                  (tipo) => DropdownMenuItem<String>(
                    value: tipo,
                    child: Text(tipo.isEmpty ? 'Sem tipo' : tipo),
                  ),
                ),
              ],
              onChanged: (valor) {
                if (valor == null) return;
                setState(() {
                  _tipoSelecionado = valor;
                });
              },
            ),
            if (temFiltro) ...[
              const SizedBox(height: 10),
              if (resultados.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text('Nenhum item encontrado.'),
                )
              else
                SizedBox(
                  height: quantidadeVisivel * 68.0,
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: resultados.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, indice) {
                      final item = resultados[indice];
                      return ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.inventory_2_outlined),
                        title: Text(
                          item.nome,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        subtitle: Text(
                          item.tipo.isEmpty ? item.descricao : item.tipo,
                        ),
                        onTap: () => Navigator.pop(context, item),
                      );
                    },
                  ),
                ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
      ],
    );
  }
}

class _SelecionarCriaturaEventoDialog extends StatefulWidget {
  final List<Criatura> criaturas;
  final String titulo;

  const _SelecionarCriaturaEventoDialog({
    required this.criaturas,
    required this.titulo,
  });

  @override
  State<_SelecionarCriaturaEventoDialog> createState() =>
      _SelecionarCriaturaEventoDialogState();
}

class _SelecionarCriaturaEventoDialogState
    extends State<_SelecionarCriaturaEventoDialog> {
  final TextEditingController _busca = TextEditingController();
  late List<Criatura> _filtrados;

  @override
  void initState() {
    super.initState();
    _filtrados = [];
  }

  @override
  void dispose() {
    _busca.dispose();
    super.dispose();
  }

  void _filtrar(String valor) {
    final termo = valor.trim().toLowerCase();
    setState(() {
      if (termo.isEmpty) {
        _filtrados = [];
      } else {
        _filtrados = widget.criaturas
            .where((c) => c.nome.toLowerCase().contains(termo))
            .toList()
          ..sort(
              (a, b) => a.nome.toLowerCase().compareTo(b.nome.toLowerCase()));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      insetPadding: const EdgeInsets.all(24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      title: Text(widget.titulo),
      content: SizedBox(
        width: 400,
        height: 136,
        child: Column(
          children: [
            TextField(
              controller: _busca,
              onChanged: _filtrar,
              decoration: const InputDecoration(
                labelText: 'Buscar criatura',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _filtrados.isEmpty
                  ? const Center(child: Text('Digite para buscar...'))
                  : ListView.separated(
                      itemCount: _filtrados.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final c = _filtrados[index];
                        return ListTile(
                          leading: const Icon(Icons.pets),
                          title: Text(c.nome.isEmpty ? 'Sem nome' : c.nome),
                          subtitle: Text(c.tipos.isNotEmpty
                              ? c.tipos.join(', ')
                              : 'Sem tipo'),
                          onTap: () => Navigator.pop(context, c),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
      ],
    );
  }
}
