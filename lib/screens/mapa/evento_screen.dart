import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/evento.dart';
import '../../models/criatura.dart';
import '../../models/periodo_dia.dart';
import '../../models/encontro.dart';
import '../../geradores/progressao.dart';
import '../../models/local.dart';
import '../../models/ponto_interesse.dart';
import '../../repositories/locais_repository.dart';
import '../../repositories/cadastros_repository.dart';
import 'local_screen.dart';
import 'ponto_interesse_screen.dart';
import '../itens/item_detalhe_screen.dart';
import '../../models/npc.dart';
import '../../repositories/npcs_repository.dart';
import '../npcs/npc_screen.dart';
import 'evento_edit_screen.dart';
import '../bestiario/criatura_detalhe_screen.dart';

class EventoExcluido {
  const EventoExcluido();
}

class _EventoRegistros extends StatefulWidget {
  final Evento evento;
  final List<NPC> aliados;
  final List<NPC> inimigos;
  final String nomeCriatura;
  final String nomeAliados;
  final String nomeInimigos;
  final VoidCallback aoAbrirCriatura;

  const _EventoRegistros({
    required this.evento,
    required this.aliados,
    required this.inimigos,
    required this.nomeCriatura,
    required this.nomeAliados,
    required this.nomeInimigos,
    required this.aoAbrirCriatura,
  });

  @override
  State<_EventoRegistros> createState() => _EventoRegistrosState();
}

class _EventoRegistrosState extends State<_EventoRegistros> {
  String? _selecionado;

  static const Color _card = Colors.white;
  static const Color _borda = Color(0xFFD8D3C7);
  static const Color _vermelho = Color(0xFFD64545);
  static const Color _texto = Color(0xFF252525);

  Widget _botao(String chave, String titulo) {
    final ativo = _selecionado == chave;

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: OutlinedButton(
          onPressed: () {
            setState(() {
              _selecionado = ativo ? null : chave;
            });
          },
          style: OutlinedButton.styleFrom(
            backgroundColor: ativo ? _vermelho : _card,
            foregroundColor: ativo ? Colors.white : _texto,
            side: BorderSide(color: ativo ? _vermelho : _borda),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: Text(
            titulo,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  Widget _cartaoPersonagens(List<NPC> personagens) {
    if (personagens.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(12),
        child: Text('Nenhum registro deste tipo no evento.'),
      );
    }

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: personagens.map((personagem) {
        return SizedBox(
          width: 104,
          height: 104,
          child: Card(
            color: _card,
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => NPCScreen(npcId: personagem.id),
                  ),
                );
              },
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(
                    personagem.nome,
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: _texto,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _conteudoSelecionado() {
    switch (_selecionado) {
      case 'criatura':
        final encontros = [
          ...widget.evento.encontrosCriaturas.diurno,
          ...widget.evento.encontrosCriaturas.noturno,
          ...widget.evento.encontrosCriaturas.pesca,
          ...widget.evento.encontrosCriaturas.surfe,
        ];
        final criatura =
            encontros.firstOrNull?.criatura ?? widget.evento.criatura;
        if (criatura == null) {
          return const Text('Nenhuma criatura neste evento.');
        }

        return Align(
          alignment: Alignment.centerLeft,
          child: SizedBox(
            width: 104,
            height: 104,
            child: Card(
              color: _card,
              margin: EdgeInsets.zero,
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: widget.aoAbrirCriatura,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text(
                      criatura.nome,
                      textAlign: TextAlign.center,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _texto,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      case 'aliado':
        return _cartaoPersonagens(widget.aliados);
      case 'inimigo':
        return _cartaoPersonagens(widget.inimigos);
      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    final temCriatura = widget.evento.criatura != null ||
        widget.evento.encontrosCriaturas.diurno.isNotEmpty ||
        widget.evento.encontrosCriaturas.noturno.isNotEmpty ||
        widget.evento.encontrosCriaturas.pesca.isNotEmpty ||
        widget.evento.encontrosCriaturas.surfe.isNotEmpty;
    final temAliados = widget.aliados.isNotEmpty;
    final temInimigos = widget.inimigos.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            if (temCriatura) _botao('criatura', widget.nomeCriatura),
            if (temAliados) _botao('aliado', widget.nomeAliados),
            if (temInimigos) _botao('inimigo', widget.nomeInimigos),
          ],
        ),
        if (_selecionado != null) ...[
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _borda),
            ),
            child: _conteudoSelecionado(),
          ),
        ],
        const SizedBox(height: 10),
      ],
    );
  }
}

class EventoScreen extends ConsumerStatefulWidget {
  final Evento evento;

  const EventoScreen({
    super.key,
    required this.evento,
  });

  @override
  ConsumerState<EventoScreen> createState() => _EventoScreenState();
}

class _EventoScreenState extends ConsumerState<EventoScreen> {
  late Evento _eventoAtual;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _eventoAtual = widget.evento;
  }

  static const Color _fundo = Color(0xFFF4F1E8);
  static const Color _card = Colors.white;
  static const Color _borda = Color(0xFFD8D3C7);

  static const Color _vermelho = Color(0xFFD64545);
  static const Color _azul = Color(0xFF3D73C9);
  static const Color _amarelo = Color(0xFFE3B341);
  static const Color _verde = Color(0xFF4D9A5F);
  static const Color _laranja = Color(0xFFE07A32);

  static const Color _texto = Color(0xFF252525);
  static const Color _textoSecundario = Color(0xFF66625B);

  PeriodoDia _periodoDoTexto(String texto) {
    for (final periodo in PeriodoDia.values) {
      if (periodo.texto == texto) return periodo;
    }
    return PeriodoDia.qualquer;
  }

  bool _disponivelNoPeriodo(PeriodoDia? periodo, PeriodoDia atual) {
    return periodo == null ||
        periodo == PeriodoDia.qualquer ||
        atual == PeriodoDia.qualquer ||
        periodo == atual;
  }

  Future<void> _excluirEvento() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Excluir evento'),
        content: Text(
          'Deseja realmente excluir "${_eventoAtual.nome}"? '
          'Essa ação não poderá ser desfeita.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmar != true || !mounted) return;

    await CadastrosRepository().removerEvento(_eventoAtual.id);

    if (!mounted) return;

    Navigator.pop(context, const EventoExcluido());
  }

  Future<void> _abrirGerador({
    required String nomeCriatura,
    required String nomeAliados,
    required String nomeInimigos,
  }) async {
    String periodo = 'Qualquer';
    String tipo = 'Criatura';
    final resultado = await showDialog<Map<String, String>>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, atualizar) => AlertDialog(
          title: const Text('Gerar encontro'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            DropdownButtonFormField<String>(
              value: periodo,
              decoration: const InputDecoration(labelText: 'Período'),
              items: PeriodoDia.values
                  .map((p) =>
                      DropdownMenuItem(value: p.texto, child: Text(p.texto)))
                  .toList(),
              onChanged: (v) {
                if (v != null) atualizar(() => periodo = v);
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: tipo,
              decoration: const InputDecoration(labelText: 'Encontro'),
              items: [
                DropdownMenuItem(value: 'Criatura', child: Text(nomeCriatura)),
                DropdownMenuItem(value: 'Aliado', child: Text(nomeAliados)),
                DropdownMenuItem(value: 'Inimigo', child: Text(nomeInimigos)),
              ],
              onChanged: (v) {
                if (v != null) atualizar(() => tipo = v);
              },
            ),
          ]),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancelar')),
            FilledButton(
                onPressed: () => Navigator.pop(
                    dialogContext, {'periodo': periodo, 'tipo': tipo}),
                child: const Text('Gerar')),
          ],
        ),
      ),
    );
    if (resultado == null || !mounted) return;
    _gerarEncontro(resultado['periodo']!, resultado['tipo']!,
        nomeCriatura: nomeCriatura,
        nomeAliados: nomeAliados,
        nomeInimigos: nomeInimigos);
  }

  void _gerarEncontro(
    String periodoTexto,
    String tipo, {
    required String nomeCriatura,
    required String nomeAliados,
    required String nomeInimigos,
  }) {
    final periodo = _periodoDoTexto(periodoTexto);
    if (tipo == 'Criatura') {
      final todosEncontros = [
        ..._eventoAtual.encontrosCriaturas.diurno,
        ..._eventoAtual.encontrosCriaturas.noturno,
        ..._eventoAtual.encontrosCriaturas.pesca,
        ..._eventoAtual.encontrosCriaturas.surfe,
      ];
      final encontros = todosEncontros
          .where((e) => _disponivelNoPeriodo(e.periodo, periodo))
          .toList();
      if ((todosEncontros.isNotEmpty && encontros.isEmpty) ||
          (todosEncontros.isEmpty && _eventoAtual.criatura == null)) {
        _aviso('Nenhuma criatura disponível para este período.');
        return;
      }
      Encontro? escolhido;
      if (encontros.isNotEmpty) {
        final raros = encontros.where((e) => e.raro).toList();
        final comuns = encontros.where((e) => !e.raro).toList();
        final dado = _random.nextInt(6) + 1;
        if (dado == 6 && raros.isNotEmpty) {
          escolhido = raros[_random.nextInt(raros.length)];
        } else if (comuns.isNotEmpty) {
          escolhido = comuns[_random.nextInt(comuns.length)];
        } else {
          escolhido = raros[_random.nextInt(raros.length)];
        }
      }
      final base = escolhido?.criatura ?? _eventoAtual.criatura!;
      final min = _eventoAtual.nivelMinCriatura;
      final max = _eventoAtual.nivelMaxCriatura;
      final nivelLegado = todosEncontros.isEmpty
          ? int.tryParse(_eventoAtual.nivelCriatura.trim())
          : null;
      if (escolhido?.nivelFixo == null &&
          nivelLegado == null &&
          (min <= 0 || max < min)) {
        _aviso('Configure os níveis mínimo e máximo deste evento.');
        return;
      }
      final nivel = escolhido?.nivelFixo ??
          nivelLegado ??
          (min + _random.nextInt(max - min + 1));
      final criatura = Progressao.aplicarProgressaoNivel(base.comNivel(nivel))
          .comReacaoSorteada(random: _random);
      _mostrarCriatura(criatura, nomeCriatura);
      return;
    }

    final aliados = tipo == 'Aliado';
    final grupo = aliados
        ? _eventoAtual.encontrosAliados
        : _eventoAtual.encontrosInimigos;
    final todosEncontrosNPC = [
      ...grupo.diurno,
      ...grupo.noturno,
      ...grupo.pesca,
      ...grupo.surfe,
    ];
    final encontros = todosEncontrosNPC
        .where((e) => _disponivelNoPeriodo(e.periodo, periodo))
        .toList();
    if (encontros.isNotEmpty) {
      final escolhido = encontros[_random.nextInt(encontros.length)];
      Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => NPCScreen(npcId: escolhido.npc.id)));
      return;
    }
    if (todosEncontrosNPC.isNotEmpty) {
      _aviso(
          'Nenhum ${aliados ? nomeAliados : nomeInimigos} disponível para este período.');
      return;
    }
    final ids = aliados ? _eventoAtual.aliados : _eventoAtual.inimigos;
    final disponiveis =
        _personagensCarregados.where((p) => ids.contains(p.id)).toList();
    if (disponiveis.isEmpty) {
      _aviso(
          'Nenhum ${aliados ? nomeAliados : nomeInimigos} disponível para este período.');
      return;
    }
    final npc = disponiveis[_random.nextInt(disponiveis.length)];
    Navigator.push(
        context, MaterialPageRoute(builder: (_) => NPCScreen(npcId: npc.id)));
  }

  List<NPC> _personagensCarregados = const [];

  void _mostrarCriatura(Criatura criatura, String nomeCriatura) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        content: SizedBox(
            width: 300,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text('Uma ${nomeCriatura.toLowerCase()} selvagem aparece!',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 19, fontWeight: FontWeight.w800)),
              const SizedBox(height: 18),
              Text(criatura.nome,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 27,
                      color: Color(0xFF3D73C9),
                      fontWeight: FontWeight.w900)),
              const SizedBox(height: 5),
              Text('Nível ${criatura.nivel}',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 22),
              SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => CriaturaDetalheScreen(
                                    criatura: criatura,
                                    nivelAlteravel: false,
                                    origem: OrigemCriatura.selvagem,
                                    iniciarBatalha: false,
                                  )));
                    },
                    icon: const Icon(Icons.pets),
                    label: const Text('Gerar ficha'),
                  )),
            ])),
      ),
    );
  }

  void _aviso(String mensagem) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(mensagem)));
  }

  Widget _campo({
    required IconData icone,
    required String titulo,
    required String valor,
    required Color cor,
  }) {
    if (valor.trim().isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFDFAF4),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: const Color(0xFF263F50),
          width: 2,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A000000),
            offset: Offset(0, 3),
            blurRadius: 0,
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: cor.withAlpha(25),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icone,
              color: cor,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (titulo.isNotEmpty) ...[
                  Text(
                    titulo,
                    style: const TextStyle(
                      fontSize: 11,
                      color: _textoSecundario,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.4,
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
                Text(
                  valor,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.35,
                    color: _texto,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _secaoTitulo(
    String titulo,
    IconData icone,
  ) {
    return Padding(
      padding: const EdgeInsets.only(
        top: 20,
        bottom: 10,
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: _vermelho.withAlpha(22),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(
              icone,
              size: 19,
              color: _vermelho,
            ),
          ),
          const SizedBox(width: 9),
          Text(
            titulo,
            style: const TextStyle(
              fontSize: 19,
              color: _texto,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Container(
              height: 2,
              color: _amarelo.withAlpha(100),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _localizacoesDoEvento(
    List<dynamic> locais,
    BuildContext context,
  ) {
    final locaisEncontrados = <Widget>[];
    final pontosEncontrados = <Widget>[];
    final idsLocais = <String>{};
    final idsPontos = <String>{};

    bool corresponde(dynamic valor) {
      if (valor is! Map) return false;
      final id = valor['id']?.toString();
      final baseId = valor['cadastroBaseId']?.toString();

      return id == _eventoAtual.id ||
          (_eventoAtual.cadastroBaseId != null &&
              (id == _eventoAtual.cadastroBaseId ||
                  baseId == _eventoAtual.cadastroBaseId)) ||
          (_eventoAtual.cadastroBaseId == null && baseId == _eventoAtual.id);
    }

    Widget link(String texto, VoidCallback aoClicar) {
      return InkWell(
        onTap: aoClicar,
        child: Text(
          texto,
          style: const TextStyle(
            color: Colors.blue,
            decoration: TextDecoration.underline,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    for (final item in locais) {
      if (item is! Local) continue;

      final mapa = item.toMap();
      final eventos = mapa['eventos'];

      if (eventos is List && eventos.any(corresponde)) {
        if (idsLocais.add(item.id)) {
          locaisEncontrados.add(
            link(
              item.nome,
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => LocalScreen(local: item),
                  ),
                );
              },
            ),
          );
        }
      }

      final pontos = mapa['pontosInteresse'];
      if (pontos is! List) continue;

      for (final pontoMapa in pontos) {
        if (pontoMapa is! Map) continue;

        final eventosPonto = pontoMapa['eventos'];
        if (eventosPonto is! List || !eventosPonto.any(corresponde)) {
          continue;
        }

        final idPonto = pontoMapa['id']?.toString();
        PontoInteresse? pontoEncontrado;

        for (final ponto in item.pontosInteresse) {
          if (ponto.id == idPonto) {
            pontoEncontrado = ponto;
            break;
          }
        }

        if (pontoEncontrado == null || !idsPontos.add(pontoEncontrado.id)) {
          continue;
        }

        pontosEncontrados.add(
          link(
            pontoEncontrado.nome,
            () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => PontoInteresseScreen(
                    localId: item.id,
                    local: item,
                    ponto: pontoEncontrado!,
                  ),
                ),
              );
            },
          ),
        );
      }
    }

    final resultado = <Widget>[];

    if (locaisEncontrados.isNotEmpty) {
      resultado.add(
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Text('Local: '),
            for (int i = 0; i < locaisEncontrados.length; i++) ...[
              if (i > 0) const Text(', '),
              locaisEncontrados[i],
            ],
          ],
        ),
      );
    }

    if (pontosEncontrados.isNotEmpty) {
      resultado.add(
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Text('Ponto de Interesse: '),
            for (int i = 0; i < pontosEncontrados.length; i++) ...[
              if (i > 0) const Text(', '),
              pontosEncontrados[i],
            ],
          ],
        ),
      );
    }

    return resultado;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Object>>(
      future: Future.wait<Object>([
        NPCsRepository().carregar(),
        SharedPreferences.getInstance(),
        LocaisRepository().carregar(),
      ]),
      builder: (context, snapshot) {
        final dados = snapshot.data;
        final personagens =
            dados == null ? const <NPC>[] : dados[0] as List<NPC>;
        _personagensCarregados = personagens;
        final prefs = dados == null ? null : dados[1] as SharedPreferences;
        final localizacoes = dados == null
            ? const <Widget>[]
            : _localizacoesDoEvento(
                dados[2] as List<dynamic>,
                context,
              );

        final configuradoAliados = prefs?.getString('menu_aliados')?.trim();
        final configuradoInimigos = prefs?.getString('menu_inimigos')?.trim();
        final configuradoCriatura = prefs?.getString('nome_criatura')?.trim();

        final nomeAliados = configuradoAliados?.isNotEmpty == true
            ? configuradoAliados!
            : 'Aliados';
        final nomeInimigos = configuradoInimigos?.isNotEmpty == true
            ? configuradoInimigos!
            : 'Inimigos';
        final nomeCriatura = configuradoCriatura?.isNotEmpty == true
            ? configuradoCriatura!
            : 'Criatura';

        final aliadosGrupo = [
          ..._eventoAtual.encontrosAliados.diurno,
          ..._eventoAtual.encontrosAliados.noturno,
          ..._eventoAtual.encontrosAliados.pesca,
          ..._eventoAtual.encontrosAliados.surfe,
        ].map((e) => e.npc).toList();
        final inimigosGrupo = [
          ..._eventoAtual.encontrosInimigos.diurno,
          ..._eventoAtual.encontrosInimigos.noturno,
          ..._eventoAtual.encontrosInimigos.pesca,
          ..._eventoAtual.encontrosInimigos.surfe,
        ].map((e) => e.npc).toList();
        final aliadosPorId = <String, NPC>{
          for (final npc in aliadosGrupo) npc.id: npc,
        };
        for (final npc
            in personagens.where((p) => _eventoAtual.aliados.contains(p.id))) {
          aliadosPorId.putIfAbsent(npc.id, () => npc);
        }
        final aliadosVisiveis = aliadosPorId.values.toList();

        final inimigosPorId = <String, NPC>{
          for (final npc in inimigosGrupo) npc.id: npc,
        };
        for (final npc
            in personagens.where((p) => _eventoAtual.inimigos.contains(p.id))) {
          inimigosPorId.putIfAbsent(npc.id, () => npc);
        }
        final inimigosVisiveis = inimigosPorId.values.toList();
        final temCriaturasGrupo = [
          ..._eventoAtual.encontrosCriaturas.diurno,
          ..._eventoAtual.encontrosCriaturas.noturno,
          ..._eventoAtual.encontrosCriaturas.pesca,
          ..._eventoAtual.encontrosCriaturas.surfe,
        ].isNotEmpty;
        final temRegistros = aliadosVisiveis.isNotEmpty ||
            inimigosVisiveis.isNotEmpty ||
            _eventoAtual.criatura != null ||
            temCriaturasGrupo;

        return Theme(
          data: Theme.of(context).copyWith(
            scaffoldBackgroundColor: _fundo,
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: _vermelho,
                  secondary: _amarelo,
                  surface: _card,
                ),
            appBarTheme: const AppBarTheme(
              backgroundColor: _vermelho,
              foregroundColor: Colors.white,
              elevation: 2,
            ),
          ),
          child: Scaffold(
            appBar: AppBar(
              title: Text(
                _eventoAtual.nome,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              actions: [
                IconButton(
                  tooltip: 'Editar evento',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () async {
                    final alterado = await Navigator.push<Evento>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EventoEditScreen(evento: _eventoAtual),
                      ),
                    );
                    if (!mounted || alterado == null) return;

                    // Salva o evento alterado no repositório de cadastros
                    await CadastrosRepository().salvarEvento(alterado);

                    if (!mounted) return;
                    setState(() {
                      _eventoAtual = alterado;
                    });
                  },
                ),
                IconButton(
                  tooltip: 'Excluir evento',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: _excluirEvento,
                ),
              ],
            ),
            body: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCEEF0), // Fundo pastel
                    borderRadius: BorderRadius.circular(17),
                    border: Border.all(
                      color: const Color(0xFF263F50),
                      width: 2,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x33000000),
                        offset: Offset(0, 4),
                        blurRadius: 0,
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 54,
                            height: 54,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFD600), // Amarelo
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(
                                color: const Color(0xFFB88600),
                                width: 2,
                              ),
                            ),
                            child: const Icon(
                              Icons.warning_amber_rounded,
                              color: Colors.white,
                              size: 29,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              _eventoAtual.nome,
                              style: const TextStyle(
                                fontSize: 27,
                                color: Color(0xFF172F3D),
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (_eventoAtual.descricao.isNotEmpty) ...[
                        const SizedBox(height: 18),
                        Container(
                          padding: const EdgeInsets.only(left: 13),
                          decoration: const BoxDecoration(
                            border: Border(
                              left: BorderSide(color: _amarelo, width: 4),
                            ),
                          ),
                          child: Text(
                            _eventoAtual.descricao,
                            style: const TextStyle(
                              fontSize: 15,
                              height: 1.45,
                              color: _texto,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _campo(
                        icone: Icons.schedule,
                        titulo: 'INÍCIO',
                        valor: _eventoAtual.inicio,
                        cor: _azul,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _campo(
                        icone: Icons.timelapse,
                        titulo: 'DURAÇÃO',
                        valor: _eventoAtual.duracao,
                        cor: _verde,
                      ),
                    ),
                  ],
                ),
                if (_eventoAtual.efeito.isNotEmpty) ...[
                  _secaoTitulo('Efeito', Icons.auto_awesome),
                  _campo(
                    icone: Icons.auto_awesome,
                    titulo: '',
                    valor: _eventoAtual.efeito,
                    cor: _amarelo,
                  ),
                ],
                if (_eventoAtual.nivelMinCriatura > 0 ||
                    _eventoAtual.nivelMaxCriatura > 0)
                  _campo(
                      icone: Icons.pets,
                      titulo: 'FAIXA DE NÍVEIS',
                      valor:
                          '${_eventoAtual.nivelMinCriatura} – ${_eventoAtual.nivelMaxCriatura}',
                      cor: _azul),
                if (temRegistros) ...[
                  _secaoTitulo('Encontros', Icons.groups_outlined),
                  _EventoRegistros(
                    evento: _eventoAtual,
                    aliados: aliadosVisiveis,
                    inimigos: inimigosVisiveis,
                    nomeCriatura: nomeCriatura,
                    nomeAliados: nomeAliados,
                    nomeInimigos: nomeInimigos,
                    aoAbrirCriatura: () {
                      final lista = [
                        ..._eventoAtual.encontrosCriaturas.diurno,
                        ..._eventoAtual.encontrosCriaturas.noturno,
                        ..._eventoAtual.encontrosCriaturas.pesca,
                        ..._eventoAtual.encontrosCriaturas.surfe,
                      ];
                      final criatura =
                          lista.firstOrNull?.criatura ?? _eventoAtual.criatura;
                      if (criatura == null) return;

                      Navigator.push<void>(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => CriaturaDetalheScreen(
                            criatura: criatura,
                            nivelAlteravel: true,
                            origem: OrigemCriatura.selvagem,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => _abrirGerador(
                        nomeCriatura: nomeCriatura,
                        nomeAliados: nomeAliados,
                        nomeInimigos: nomeInimigos,
                      ),
                      icon: const Icon(Icons.casino),
                      label: const Text('Gerar encontro'),
                      style: FilledButton.styleFrom(
                        backgroundColor: _vermelho,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
                if (_eventoAtual.itens.isNotEmpty) ...[
                  _secaoTitulo('Itens', Icons.inventory_2_outlined),
                  ..._eventoAtual.itens.map(
                    (item) => Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFDFAF4),
                        border: Border.all(
                          color: const Color(0xFF263F50),
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                InkWell(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute<void>(
                                        builder: (_) =>
                                            ItemDetalheScreen(item: item),
                                      ),
                                    );
                                  },
                                  child: Text(
                                    item.nome,
                                    style: const TextStyle(
                                      color: Colors.blue,
                                      decoration: TextDecoration.underline,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                                if (item.descricao.trim().isNotEmpty) ...[
                                  const SizedBox(height: 5),
                                  Text(item.descricao),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF3F0E8),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'x${item.quantidade}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                if (localizacoes.isNotEmpty) ...[
                  _secaoTitulo('Localização', Icons.place_outlined),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFDFAF4),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color: const Color(0xFF263F50),
                        width: 2,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x1A000000),
                          offset: Offset(0, 3),
                          blurRadius: 0,
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (int i = 0; i < localizacoes.length; i++) ...[
                          if (i > 0) const SizedBox(height: 8),
                          localizacoes[i],
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
