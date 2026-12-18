import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/npc.dart';
import '../../gerenciadores/batalhas.dart' show StatusBatalha;
import '../../gerenciadores/batalhas_personagens.dart';
import '../../models/criatura.dart';
import '../../models/reacao.dart';
import '../../models/item.dart';
import '../../repositories/npcs_repository.dart';
import '../../repositories/criaturas_repository.dart';
import '../../repositories/itens_repository.dart';
import '../bestiario/criatura_detalhe_screen.dart';
import '../itens/item_detalhe_screen.dart';
import 'npc_edit_screen.dart';
import 'npc_localizacao.dart';

class NPCScreen extends ConsumerStatefulWidget {
  final String npcId;
  final int? batalhaId;

  const NPCScreen({
    super.key,
    required this.npcId,
    this.batalhaId,
  });

  @override
  ConsumerState<NPCScreen> createState() => _NPCScreenState();
}

class _NPCScreenState extends ConsumerState<NPCScreen> {
  String _nomePersonagens = 'Personagens';
  String _nomeCriatura = 'Criatura';
  final NPCsRepository _npcsRepository = NPCsRepository();

  final CriaturasRepository _criaturasRepository = CriaturasRepository();

  final Random _random = Random();

  NPC? _npc;
  List<Criatura> _criaturas = [];
  Future<List<ReferenciaLocalizacaoNPC>>? _localizacoesFuture;
  bool _carregando = true;
  bool _salvandoItensBatalha = false;
  int? _batalhaId;

  static const Color _fundo = Color(0xFFF4F1E8);
  static const Color _branco = Colors.white;
  static const Color _texto = Color(0xFF252525);
  static const Color _textoSecundario = Color(0xFF66625B);

  static const Color _vermelho = Color(0xFFD64545);
  static const Color _azul = Color(0xFF3D73C9);
  static const Color _amarelo = Color(0xFFE3B341);
  static const Color _verde = Color(0xFF4D9A5F);
  static const Color _roxo = Color(0xFF7856A8);
  static const Color _ciano = Color(0xFF2796B8);
  static const Color _laranja = Color(0xFFE07A32);
  static const Color _borda = Color(0xFFD8D3C7);

  @override
  void initState() {
    super.initState();
    _batalhaId = widget.batalhaId;
    _carregar();
    _carregarNomesConfigurados();
  }

  Future<void> _carregarNomesConfigurados() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _nomePersonagens = prefs.getString('menu_personagens') ?? 'Personagens';
      _nomeCriatura = prefs.getString('nome_criatura') ?? 'Criatura';
    });
  }

  Future<void> _carregar() async {
    setState(() {
      _carregando = true;
    });

    try {
      final npcs = await _npcsRepository.carregar();

      final criaturas = await _criaturasRepository.carregar();

      NPC? npc;

      for (final item in npcs) {
        if (item.id == widget.npcId) {
          npc = item;
          break;
        }
      }

      if (!mounted) {
        return;
      }

      if (npc == null) {
        setState(() {
          _npc = null;
          _criaturas = [];
          _localizacoesFuture = null;
          _carregando = false;
        });
        return;
      }

      final porNome = <String, Criatura>{};

      for (final criatura in criaturas) {
        porNome[_chaveNome(criatura.nome)] = criatura;
      }

      final encontrados = <Criatura>[];

      for (final nome in npc.criaturas) {
        final criatura = porNome[_chaveNome(nome)];

        if (criatura != null) {
          encontrados.add(criatura);
        }
      }

      setState(() {
        _npc = npc;
        _criaturas = encontrados;
        _localizacoesFuture = buscarLocalizacoesDoNPC(npc!);
        _carregando = false;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        _carregando = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'NÃƒÆ’Ã‚Â£o foi possÃƒÆ’Ã‚Â­vel carregar o $_nomePersonagens: $e',
          ),
        ),
      );
    }
  }

  void _abrirBatalha() {
    if (_batalhaId != null || _npc == null) return;

    final id = ref.read(batalhasPersonagensProvider.notifier).abrir(_npc!);
    setState(() => _batalhaId = id);
  }

  void _minimizarBatalha() {
    final id = _batalhaId;
    if (id == null) return;

    ref.read(batalhasPersonagensProvider.notifier).minimizar(id);
    setState(() => _batalhaId = null);
  }

  void _fecharBatalha() {
    final id = _batalhaId;
    if (id == null) return;

    ref.read(batalhasPersonagensProvider.notifier).fechar(id);
    if (widget.batalhaId != null) {
      Navigator.of(context).pop();
      return;
    }
    setState(() => _batalhaId = null);
  }

  Future<void> _adicionarStatusBatalha() async {
    final id = _batalhaId;
    if (id == null) return;

    final nomeController = TextEditingController();
    final duracaoController = TextEditingController(text: '1');
    final resultado = await showDialog<StatusBatalha>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Adicionar Status'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nomeController,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Status',
                hintText: 'Ex.: Envenenado',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: duracaoController,
              keyboardType: TextInputType.number,
              decoration:
                  const InputDecoration(labelText: 'DuraÃƒÆ’Ã‚Â§ÃƒÆ’Ã‚Â£o'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              final nome = nomeController.text.trim();
              final duracao = int.tryParse(duracaoController.text.trim()) ?? 0;
              if (nome.isEmpty || duracao <= 0) return;
              Navigator.pop(
                context,
                StatusBatalha(nome: nome, duracao: duracao),
              );
            },
            child: const Text('Adicionar'),
          ),
        ],
      ),
    );
    nomeController.dispose();
    duracaoController.dispose();

    if (resultado != null && mounted) {
      ref
          .read(batalhasPersonagensProvider.notifier)
          .adicionarStatus(id, resultado);
    }
  }

  Widget _botaoMedidor({
    required IconData icone,
    required Color cor,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: cor,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 38,
            height: 38,
            child: Icon(icone, color: Colors.white, size: 22),
          ),
        ),
      ),
    );
  }

  Widget _linhaMedidorPersonagem(
    BatalhaPersonagem batalha,
    String nome,
    int atual,
    int maximo,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '$nome: $atual/$maximo',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
          _botaoMedidor(
            icone: Icons.add,
            tooltip: 'Recuperar 1 $nome',
            cor: Colors.blue,
            onPressed: () => ref
                .read(batalhasPersonagensProvider.notifier)
                .alterarConhecimento(batalha.id, nome, 1),
          ),
          const SizedBox(width: 8),
          _botaoMedidor(
            icone: Icons.remove,
            tooltip: 'Gastar 1 $nome',
            cor: Colors.red,
            onPressed: () => ref
                .read(batalhasPersonagensProvider.notifier)
                .alterarConhecimento(batalha.id, nome, -1),
          ),
        ],
      ),
    );
  }

  Widget _linhaStatusPersonagem(BatalhaPersonagem batalha, int indice) {
    final status = batalha.status[indice];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(status.nome, style: const TextStyle(fontSize: 16)),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Turnos',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
              Text('${status.duracao}',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(width: 8),
          _botaoMedidor(
            icone: Icons.add,
            tooltip: 'Aumentar duraÃƒÆ’Ã‚Â§ÃƒÆ’Ã‚Â£o',
            cor: Colors.blue,
            onPressed: () => ref
                .read(batalhasPersonagensProvider.notifier)
                .alterarStatusDuracao(batalha.id, indice, 1),
          ),
          const SizedBox(width: 8),
          _botaoMedidor(
            icone: Icons.remove,
            tooltip: 'Reduzir duraÃƒÆ’Ã‚Â§ÃƒÆ’Ã‚Â£o',
            cor: Colors.red,
            onPressed: () => ref
                .read(batalhasPersonagensProvider.notifier)
                .alterarStatusDuracao(batalha.id, indice, -1),
          ),
        ],
      ),
    );
  }

  int _valorOriginalConhecimento(NPC personagem, String nome) {
    switch (nome) {
      case 'Captura':
        return personagem.captura;
      case 'Controle':
        return personagem.controle;
      case 'CompreensÃƒÆ’Ã‚Â£o':
        return personagem.compreensao;
      case 'Tratamento':
        return personagem.tratamento;
      case 'Ecologia':
        return personagem.ecologia;
      default:
        return 0;
    }
  }

  Widget _painelBatalhaPersonagem(BatalhaPersonagem batalha) {
    final conhecimentos = batalha.conhecimentos;
    final maximos = batalha.conhecimentosMaximos;

    return Card(
      margin: const EdgeInsets.only(top: 14),
      color: const Color(0xFFFFF0F0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: _vermelho, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'PV: ${batalha.pv}/${batalha.personagem.pv}',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                _botaoMedidor(
                  icone: Icons.add,
                  tooltip: 'Ganhar 1 PV',
                  cor: Colors.blue,
                  onPressed: () => ref
                      .read(batalhasPersonagensProvider.notifier)
                      .alterarPv(batalha.id, 1),
                ),
                const SizedBox(width: 8),
                _botaoMedidor(
                  icone: Icons.remove,
                  tooltip: 'Perder 1 PV',
                  cor: Colors.red,
                  onPressed: () => ref
                      .read(batalhasPersonagensProvider.notifier)
                      .alterarPv(batalha.id, -1),
                ),
              ],
            ),
            const Divider(height: 28),
            for (final nome in conhecimentos.keys)
              if (_valorOriginalConhecimento(batalha.personagem, nome) > 0)
                _linhaMedidorPersonagem(
                  batalha,
                  nome,
                  conhecimentos[nome] ?? 0,
                  maximos[nome] ?? 0,
                ),
            const Divider(height: 28),
            Row(
              children: [
                const Expanded(
                  child: Text('Status',
                      style:
                          TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                ),
                TextButton.icon(
                  onPressed: _adicionarStatusBatalha,
                  icon: const Icon(Icons.add),
                  label: const Text('Adicionar'),
                ),
              ],
            ),
            if (batalha.status.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text('Nenhum status.',
                    style: TextStyle(color: Colors.grey.shade700)),
              )
            else
              for (var i = 0; i < batalha.status.length; i++)
                _linhaStatusPersonagem(batalha, i),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => ref
                        .read(batalhasPersonagensProvider.notifier)
                        .fimTurno(batalha.id),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 52),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                    ),
                    child: const Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Fim de\nTurno',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: 14, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: OutlinedButton(
                    onPressed: _minimizarBatalha,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.blue,
                      side: BorderSide(color: Colors.blue, width: 1.5),
                      minimumSize: const Size(0, 52),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                    ),
                    child: const Text('Minimizar\nbatalha',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: FilledButton(
                    onPressed: _fecharBatalha,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(0, 52),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                    ),
                    child: const Text('Encerrar\nBatalha',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editarNPC(
    NPC npc,
  ) async {
    final resultado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => NPCEditScreen(
          npc: npc,
        ),
      ),
    );

    if (resultado == true && mounted) {
      await _carregar();
    }
  }

  Future<bool> _confirmarExclusao(
    NPC npc,
  ) async {
    final resultado = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            'Excluir $_nomePersonagens?',
          ),
          content: Text(
            'O $_nomePersonagens "${npc.nome}" serÃ¡ removido apenas do armazenamento local do aplicativo.\n\nA planilha nÃ£o serÃ¡ alterada.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(
                context,
                false,
              ),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(
                context,
                true,
              ),
              child: const Text('Excluir'),
            ),
          ],
        );
      },
    );

    return resultado == true;
  }

  Future<void> _excluirNPC(
    NPC npc,
  ) async {
    final confirmar = await _confirmarExclusao(npc);

    if (!confirmar || !mounted) {
      return;
    }

    await _npcsRepository.remover(
      npc.id,
    );

    if (!mounted) {
      return;
    }

    Navigator.pop(context, true);
  }

  String _chaveNome(String nome) {
    return nome
        .trim()
        .toLowerCase()
        .replaceAll('ÃƒÆ’Ã‚Â¡', 'a')
        .replaceAll('ÃƒÆ’Ã‚Â ', 'a')
        .replaceAll('ÃƒÆ’Ã‚Â£', 'a')
        .replaceAll('ÃƒÆ’Ã‚Â¢', 'a')
        .replaceAll('ÃƒÆ’Ã‚Â¤', 'a')
        .replaceAll('ÃƒÆ’Ã‚Â©', 'e')
        .replaceAll('ÃƒÆ’Ã‚Â¨', 'e')
        .replaceAll('ÃƒÆ’Ã‚Âª', 'e')
        .replaceAll('ÃƒÆ’Ã‚Â«', 'e')
        .replaceAll('ÃƒÆ’Ã‚Â­', 'i')
        .replaceAll('ÃƒÆ’Ã‚Â¬', 'i')
        .replaceAll('ÃƒÆ’Ã‚Â®', 'i')
        .replaceAll('ÃƒÆ’Ã‚Â¯', 'i')
        .replaceAll('ÃƒÆ’Ã‚Â³', 'o')
        .replaceAll('ÃƒÆ’Ã‚Â²', 'o')
        .replaceAll('ÃƒÆ’Ã‚Âµ', 'o')
        .replaceAll('ÃƒÆ’Ã‚Â´', 'o')
        .replaceAll('ÃƒÆ’Ã‚Â¶', 'o')
        .replaceAll('ÃƒÆ’Ã‚Âº', 'u')
        .replaceAll('ÃƒÆ’Ã‚Â¹', 'u')
        .replaceAll('ÃƒÆ’Ã‚Â»', 'u')
        .replaceAll('ÃƒÆ’Ã‚Â¼', 'u')
        .replaceAll('ÃƒÆ’Ã‚Â§', 'c')
        .replaceAll(RegExp(r'[^a-z0-9]'), '');
  }

  CriaturaTreinador? _fichaCriatura(
    String nome,
  ) {
    final npc = _npc;

    if (npc == null) {
      return null;
    }

    final chave = _chaveNome(nome);

    for (final ficha in npc.fichasCriatura) {
      if (_chaveNome(ficha.nome) == chave) {
        return ficha;
      }
    }

    return null;
  }

  Criatura _criaturaComFicha(
    Criatura criatura,
    CriaturaTreinador ficha,
    Item? itemEquipado,
  ) {
    return Criatura(
      id: criatura.id,
      numero: criatura.numero,
      nome: criatura.nome,
      nivel: ficha.nivel,
      reacao: ficha.reacao,
      reacaoTipica1: criatura.reacaoTipica1,
      reacaoTipica2: criatura.reacaoTipica2,
      lendario: criatura.lendario,
      tipos: criatura.tipos,
      superEfetivo: criatura.superEfetivo,
      poucoEfetivo: criatura.poucoEfetivo,
      imune: criatura.imune,
      efetividadeTipo: criatura.efetividadeTipo,
      forca: criatura.forca,
      habilidade: criatura.habilidade,
      resistencia: criatura.resistencia,
      armadura: criatura.armadura,
      defesaEspecial: criatura.defesaEspecial,
      poderDeFogo: criatura.poderDeFogo,
      bonusForca: ficha.bonusForca,
      bonusHabilidade: ficha.bonusHabilidade,
      bonusResistencia: ficha.bonusResistencia,
      bonusArmadura: ficha.bonusArmadura,
      bonusDefesaEspecial: ficha.bonusDefesaEspecial,
      bonusPoderDeFogo: ficha.bonusPoderDeFogo,
      forcaPlanilha: criatura.forcaPlanilha,
      habilidadePlanilha: criatura.habilidadePlanilha,
      resistenciaPlanilha: criatura.resistenciaPlanilha,
      armaduraPlanilha: criatura.armaduraPlanilha,
      defesaEspecialPlanilha: criatura.defesaEspecialPlanilha,
      poderDeFogoPlanilha: criatura.poderDeFogoPlanilha,
      valoresPlanilhaFixos: false,
      moves: List<String>.from(
        ficha.moves,
      ),
      pontosMoveProgressao: criatura.pontosMoveProgressao,
      poderes: List.from(
          ficha.poderes.isNotEmpty ? ficha.poderes : criatura.poderes),
      poderesExtras: ficha.poderesExtras,
      pv: ficha.pv,
      pe: ficha.pe,
      localizacao: criatura.localizacao,
      itemEquipado: itemEquipado,
    );
  }

  (int, int) _faixaNivel() {
    final texto = _npc?.nivelCriatura ?? '';

    final partes = RegExp(r'\d+')
        .allMatches(texto)
        .map(
          (match) => int.parse(
            match.group(0)!,
          ),
        )
        .toList();

    if (partes.isEmpty) {
      return (1, 1);
    }

    if (partes.length == 1) {
      return (
        partes.first,
        partes.first,
      );
    }

    final minimo = partes.first;
    final maximo = partes[1];

    if (minimo <= maximo) {
      return (
        minimo,
        maximo,
      );
    }

    return (
      maximo,
      minimo,
    );
  }

  int _sortearNivelCriatura() {
    final faixa = _faixaNivel();

    final minimo = faixa.$1;
    final maximo = faixa.$2;

    if (minimo <= 0 || maximo <= 0) {
      return 1;
    }

    return minimo +
        _random.nextInt(
          maximo - minimo + 1,
        );
  }

  Widget _tituloSecao(String titulo) {
    return Text(
      titulo,
      style: const TextStyle(
        color: _texto,
        fontSize: 19,
        fontWeight: FontWeight.w900,
      ),
    );
  }

  Widget _cabecalhoSecao(
    String titulo,
    Color cor,
    Widget conteudo,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _branco,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _borda),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (titulo.trim().isNotEmpty) ...[
            _tituloSecao(titulo),
            const SizedBox(height: 12),
          ],
          conteudo,
        ],
      ),
    );
  }

  Widget _linhaAtributo(
    String titulo,
    int valor,
    Color cor,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 11,
      ),
      decoration: BoxDecoration(
        color: _fundo,
        borderRadius: BorderRadius.circular(
          9,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 27,
            decoration: BoxDecoration(
              color: cor,
              borderRadius: BorderRadius.circular(
                3,
              ),
            ),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              titulo,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: _texto,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 4),
          Text(
            valor.toString(),
            style: const TextStyle(
              color: _texto,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _gradeAtributos(
    List<Widget> itens,
  ) {
    final linhas = <Widget>[];

    final quantidadeColunaEsquerda = (itens.length + 1) ~/ 2;

    for (int i = 0; i < quantidadeColunaEsquerda; i++) {
      final primeiro = itens[i];

      final indiceDireita = i + quantidadeColunaEsquerda;

      final segundo = indiceDireita < itens.length
          ? itens[indiceDireita]
          : const SizedBox.shrink();

      linhas.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: primeiro,
            ),
            const SizedBox(
              width: 8,
            ),
            Expanded(
              child: segundo,
            ),
          ],
        ),
      );

      if (i + 1 < quantidadeColunaEsquerda) {
        linhas.add(
          const SizedBox(
            height: 8,
          ),
        );
      }
    }

    return Column(
      children: linhas,
    );
  }

  Widget _textoSecao(
    String titulo,
    String texto,
    Color cor,
  ) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: _branco,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _borda),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: TextStyle(
              color: cor,
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 9),
          Text(
            texto,
            style: const TextStyle(
              color: _texto,
              fontSize: 14,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _linhaSecoesTexto(
    Widget esquerda,
    Widget direita,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: esquerda,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: direita,
        ),
      ],
    );
  }

  Widget _cabecalhoNPC(
    NPC npc,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: _vermelho,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  npc.nome,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 2),
                Text.rich(
                  TextSpan(
                    children: [
                      if (npc.tipo.trim().isNotEmpty)
                        TextSpan(
                          text: npc.tipo,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      if (npc.tipo.trim().isNotEmpty) const TextSpan(text: ' '),
                      TextSpan(
                        text: Reacao.porNome(npc.reacao).distribuicao,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                  style: const TextStyle(color: Colors.white),
                ),
                if (npc.descricao.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    npc.descricao,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.92),
                      fontSize: 14,
                      height: 1.35,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: 'Abrir ficha de batalha',
            onPressed: _abrirBatalha,
            style: IconButton.styleFrom(
              backgroundColor: Colors.white.withValues(alpha: 0.18),
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.sports_martial_arts, size: 25),
          ),
        ],
      ),
    );
  }

  Future<void> _abrirCriatura(
    Criatura criatura,
  ) async {
    final ficha = _fichaCriatura(criatura.nome);

    late final Criatura criaturaExibido;

    if (ficha != null) {
      Item? itemEquipado;
      final nomeItem = ficha.itemEquipado?.trim();

      if (nomeItem != null && nomeItem.isNotEmpty) {
        final itens = await ItensRepository().carregar();
        final chaveItem = _chaveNome(nomeItem);

        for (final item in itens) {
          if (_chaveNome(item.nome) == chaveItem) {
            itemEquipado = item;
            break;
          }
        }
      }

      criaturaExibido = _criaturaComFicha(
        criatura,
        ficha,
        itemEquipado,
      );
    } else {
      final nivel = _sortearNivelCriatura();

      criaturaExibido = criatura.comNivel(nivel);
    }

    if (!mounted) {
      return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CriaturaDetalheScreen(
          criatura: criaturaExibido,
          nivelAlteravel: true,
          origem: OrigemCriatura.treinador,
        ),
      ),
    );
  }

  Widget _buildCriaturaResumo(
    Criatura criatura,
  ) {
    final ficha = _fichaCriatura(criatura.nome);

    return Card(
      margin: const EdgeInsets.only(
        bottom: 8,
      ),
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _abrirCriatura(criatura),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 11,
          ),
          child: Row(
            children: [
              if (criatura.numero != null)
                SizedBox(
                  width: 48,
                  child: Text(
                    '#${criatura.numero.toString().padLeft(3, '0')}',
                    style: const TextStyle(
                      color: _textoSecundario,
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            criatura.nome,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: _texto,
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        if (ficha != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: _verde.withValues(
                                alpha: 0.12,
                              ),
                              borderRadius: BorderRadius.circular(
                                12,
                              ),
                            ),
                            child: Text(
                              'Nv. ${ficha.nivel}',
                              style: const TextStyle(
                                color: _verde,
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    if (criatura.tipos.isNotEmpty)
                      Wrap(
                        spacing: 5,
                        runSpacing: 4,
                        children: criatura.tipos
                            .map(
                              (tipo) => _buildTipoChip(
                                tipo,
                              ),
                            )
                            .toList(),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right,
                color: _textoSecundario,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTipoChip(
    String tipo,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: _fundo,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        tipo,
        style: const TextStyle(
          color: _texto,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Future<void> _alterarQuantidadeItem(
    String nomeItem,
    int variacao,
  ) async {
    if (_salvandoItensBatalha) return;

    _salvandoItensBatalha = true;

    try {
      final npcs = await _npcsRepository.carregar();

      final indiceNPC = npcs.indexWhere(
        (personagem) => personagem.id == widget.npcId,
      );

      if (indiceNPC == -1) {
        throw StateError('Personagem nÃ£o encontrado no cadastro.');
      }

      final cadastro = npcs[indiceNPC];
      final itens = List<Item>.from(cadastro.itens);

      final indiceItem = itens.indexWhere(
        (item) => item.nome == nomeItem,
      );

      if (indiceItem == -1) return;

      final item = itens[indiceItem];
      final novaQuantidade = item.quantidade + variacao;

      if (novaQuantidade <= 0) {
        itens.removeAt(indiceItem);
      } else {
        itens[indiceItem] = item.copyWith(
          quantidade: novaQuantidade,
        );
      }

      final atualizado = NPC.fromMap({
        ...cadastro.toMap(),
        'itens': itens.map((item) => item.toMap()).toList(),
      });

      npcs[indiceNPC] = atualizado;

      await _npcsRepository.salvarTodos(npcs);

      if (!mounted) return;

      setState(() {
        _npc = atualizado;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'NÃƒÆ’Ã‚Â£o foi possÃƒÆ’Ã‚Â­vel atualizar o inventÃƒÆ’Ã‚Â¡rio: $e'),
          ),
        );
      }
    } finally {
      _salvandoItensBatalha = false;
    }
  }

  Widget _secaoItensNPC(
    NPC npc, {
    required bool emBatalha,
  }) {
    if (npc.itens.isEmpty) {
      return const SizedBox.shrink();
    }

    return _cabecalhoSecao(
      'InventÃ¡rio',
      _amarelo,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: npc.itens
            .map(
              (item) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                elevation: 0,
                child: ListTile(
                  title: Text(
                    '${item.nome} \u00d7 ${item.quantidade}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      color: _texto,
                    ),
                  ),
                  subtitle: Text(
                    item.tipo.isEmpty ? item.descricao : item.tipo,
                  ),
                  trailing: emBatalha
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _botaoMedidor(
                              icone: Icons.remove,
                              tooltip: 'Usar 1 ${item.nome}',
                              cor: Colors.red,
                              onPressed: () => _alterarQuantidadeItem(
                                item.nome,
                                -1,
                              ),
                            ),
                            const SizedBox(width: 8),
                            _botaoMedidor(
                              icone: Icons.add,
                              tooltip: 'Adicionar 1 ${item.nome}',
                              cor: Colors.blue,
                              onPressed: () => _alterarQuantidadeItem(
                                item.nome,
                                1,
                              ),
                            ),
                          ],
                        )
                      : const Icon(
                          Icons.chevron_right,
                          color: _textoSecundario,
                        ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ItemDetalheScreen(item: item),
                      ),
                    );
                  },
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _secaoLocalizacaoNPC() {
    final future = _localizacoesFuture;
    if (future == null) return const SizedBox.shrink();

    return FutureBuilder<List<ReferenciaLocalizacaoNPC>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }
        final referencias = snapshot.data ?? const [];
        if (referencias.isEmpty) return const SizedBox.shrink();

        const ordemTipos = ['Local', 'Evento', 'Ponto de Interesse'];
        return _cabecalhoSecao(
          'LocalizaÃ§Ã£o',
          _azul,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final tipo in ordemTipos)
                if (referencias.any((r) => r.tipo == tipo))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          '$tipo: ',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        for (var i = 0, indice = 0; i < referencias.length; i++)
                          if (referencias[i].tipo == tipo) ...[
                            if (indice++ > 0) const Text(', '),
                            InkWell(
                              onTap: () {
                                final tela = widgetReferenciaNPC(
                                    context, referencias[i]);
                                if (tela != null) {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => tela),
                                  );
                                }
                              },
                              child: Text(
                                referencias[i].localNome != null
                                    ? '${referencias[i].nome} (${referencias[i].localNome})'
                                    : referencias[i].nome,
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.primary,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ],
                      ],
                    ),
                  ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    if (_carregando) {
      return Scaffold(
        appBar: AppBar(
          title: Text(_nomePersonagens),
        ),
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    final npc = _npc;

    if (npc == null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(_nomePersonagens),
        ),
        body: Center(
          child: Text(
            '$_nomePersonagens nÃ£o encontrado.',
            style: TextStyle(
              fontSize: 16,
            ),
          ),
        ),
      );
    }

    final batalhas = ref.watch(batalhasPersonagensProvider);
    BatalhaPersonagem? batalha;
    if (_batalhaId != null) {
      for (final item in batalhas) {
        if (item.id == _batalhaId) {
          batalha = item;
          break;
        }
      }
    }
    final batalhaAberta = batalha != null;

    return Scaffold(
      backgroundColor: _fundo,
      appBar: AppBar(
        title: Text(npc.nome),
        actions: [
          IconButton(
            tooltip: 'Editar $_nomePersonagens',
            icon: const Icon(
              Icons.edit_outlined,
            ),
            onPressed: () => _editarNPC(npc),
          ),
          IconButton(
            tooltip: 'Excluir $_nomePersonagens',
            icon: const Icon(
              Icons.delete_outline,
            ),
            onPressed: () => _excluirNPC(npc),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          14,
          14,
          14,
          24,
        ),
        children: [
          _cabecalhoNPC(npc),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _branco,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _borda),
            ),
            child: _gradeAtributos(
              [
                _linhaAtributo(
                  'ForÃ§a',
                  npc.forca,
                  _vermelho,
                ),
                _linhaAtributo(
                  'Habilidade',
                  npc.habilidade,
                  _azul,
                ),
                _linhaAtributo(
                  'InteligÃªncia',
                  npc.inteligencia,
                  _roxo,
                ),
                _linhaAtributo(
                  'ResistÃªncia',
                  npc.resistencia,
                  _verde,
                ),
                _linhaAtributo(
                  'Armadura',
                  npc.armadura,
                  _laranja,
                ),
                _linhaAtributo(
                  'Poder de Fogo',
                  npc.poderDeFogo,
                  _amarelo,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (batalha != null) ...[
            _painelBatalhaPersonagem(batalha),
            const SizedBox(height: 12),
            if (npc.itens.isNotEmpty) ...[
              _secaoItensNPC(npc, emBatalha: true),
              const SizedBox(height: 12),
            ],
          ],
          if (!batalhaAberta) ...[
            _cabecalhoSecao(
              '',
              _roxo,
              _gradeAtributos(
                [
                  _linhaAtributo(
                    'Captura',
                    npc.captura,
                    _vermelho,
                  ),
                  _linhaAtributo(
                    'Controle',
                    npc.controle,
                    _azul,
                  ),
                  _linhaAtributo(
                    'CompreensÃ£o',
                    npc.compreensao,
                    _roxo,
                  ),
                  _linhaAtributo(
                    'Tratamento',
                    npc.tratamento,
                    _verde,
                  ),
                  _linhaAtributo(
                    'Ecologia',
                    npc.ecologia,
                    _ciano,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          if (!batalhaAberta) ...[
            _cabecalhoSecao(
              '',
              _azul,
              Row(
                children: [
                  Expanded(
                    child: _linhaAtributo(
                      'PV',
                      npc.pv,
                      _vermelho,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _linhaAtributo(
                      'CrÃ©ditos',
                      npc.creditos,
                      _amarelo,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          if (npc.kit.isNotEmpty && npc.vantagens.isNotEmpty)
            _linhaSecoesTexto(
              _textoSecao(
                'Kit',
                npc.kit,
                _laranja,
              ),
              _textoSecao(
                'Vantagens',
                npc.vantagens,
                _verde,
              ),
            )
          else if (npc.kit.isNotEmpty)
            _textoSecao(
              'Kit',
              npc.kit,
              _laranja,
            )
          else if (npc.vantagens.isNotEmpty)
            _textoSecao(
              'Vantagens',
              npc.vantagens,
              _verde,
            ),
          if (npc.desvantagens.isNotEmpty)
            _textoSecao(
              'Desvantagens',
              npc.desvantagens,
              _vermelho,
            ),
          if (npc.manobras.isNotEmpty)
            _textoSecao(
              'Manobras',
              npc.manobras,
              _azul,
            ),
          if (npc.criaturas.isNotEmpty) ...[
            const SizedBox(height: 4),
            _cabecalhoSecao(
              _nomeCriatura,
              _vermelho,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_criaturas.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(
                        12,
                      ),
                      decoration: BoxDecoration(
                        color: _fundo,
                        borderRadius: BorderRadius.circular(
                          9,
                        ),
                      ),
                      child: Text(
                        'O $_nomePersonagens "${npc.nome}" serÃ¡ removido apenas do armazenamento local do aplicativo.\n\nA planilha nÃ£o serÃ¡ alterada.',
                        style: TextStyle(
                          color: _textoSecundario,
                          fontSize: 14,
                          height: 1.35,
                        ),
                      ),
                    )
                  else
                    ..._criaturas.map(
                      (criatura) => _buildCriaturaResumo(
                        criatura,
                      ),
                    ),
                ],
              ),
            ),
          ],
          if (npc.criaturas.isNotEmpty &&
              npc.itens.isNotEmpty &&
              !batalhaAberta)
            const SizedBox(height: 12),
          if (!batalhaAberta) _secaoItensNPC(npc, emBatalha: false),
          if (npc.itens.isNotEmpty && !batalhaAberta)
            const SizedBox(height: 12),
          if (!batalhaAberta) _secaoLocalizacaoNPC(),
        ],
      ),
    );
  }
}
