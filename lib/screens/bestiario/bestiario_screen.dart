import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/criatura.dart';
import '../../repositories/criaturas_repository.dart';
import '../../theme/app_colors.dart';
import 'criatura_detalhe_screen.dart';
import 'criatura_editar_screen.dart';

class PokedexScreen extends StatefulWidget {
  const PokedexScreen({super.key});

  @override
  State<PokedexScreen> createState() => _PokedexScreenState();
}

class _PokedexScreenState extends State<PokedexScreen> {
  final CriaturasRepository _repository = CriaturasRepository();

  final TextEditingController _pesquisaController = TextEditingController();

  List<Criatura> _criaturas = [];

  bool _carregando = true;
  String _nomeMenu = 'Bestiário';
  String _nomeCriatura = 'Criatura';
  String _pesquisa = '';

  @override
  void initState() {
    super.initState();
    _carregar();
    _carregarNomeMenu();
    _pesquisaController.addListener(_atualizarPesquisa);
  }

  @override
  void dispose() {
    _pesquisaController.removeListener(_atualizarPesquisa);
    _pesquisaController.dispose();
    super.dispose();
  }

  Future<void> _carregarNomeMenu() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      final nome = prefs.getString('menu_bestiario')?.trim() ?? '';
      final nomeCriatura = prefs.getString('nome_criatura')?.trim() ?? '';
      _nomeMenu = nome.isEmpty ? 'Bestiário' : nome;
      _nomeCriatura = nomeCriatura.isEmpty ? 'Criatura' : nomeCriatura;
    });
  }

  Future<void> _carregar() async {
    try {
      final criaturas = await _repository.carregar();
      _ordenarCriaturas(criaturas);
      if (!mounted) return;
      setState(() {
        _criaturas = criaturas;
        _carregando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _carregando = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao carregar Criatura: $e'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  void _ordenarCriaturas(List<Criatura> criaturas) {
    criaturas.sort((a, b) {
      final numeroA = a.numero;
      final numeroB = b.numero;
      if (numeroA != null && numeroB != null) {
        return numeroA.compareTo(numeroB);
      }
      if (numeroA != null) return -1;
      if (numeroB != null) return 1;
      return a.nome.toLowerCase().compareTo(b.nome.toLowerCase());
    });
  }

  Future<void> _adicionarCriatura() async {
    final novoCriatura = Criatura(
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
          criatura: novoCriatura,
          novo: true,
        ),
      ),
    );
    if (resultado != null && mounted) {
      await _carregar();
    }
  }

  Future<Criatura?> _editarCriatura(Criatura criatura) async {
    final resultado = await Navigator.push<Criatura>(
      context,
      MaterialPageRoute(
        builder: (_) => CriaturaEditarScreen(criatura: criatura),
      ),
    );
    if (resultado != null && mounted) {
      await _carregar();
    }
    return resultado;
  }

  Future<bool> _confirmarExclusao(Criatura criatura) async {
    final resultado = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Excluir Criatura?'),
          content: Text(
            'O Criatura "${criatura.nome}" será removido apenas do armazenamento local do aplicativo.\n\nA planilha não será alterada.',
          ),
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
        );
      },
    );
    return resultado == true;
  }

  Future<void> _excluirCriatura(Criatura criatura) async {
    final confirmar = await _confirmarExclusao(criatura);
    if (!confirmar || !mounted) return;
    await _repository.remover(criatura.id);
    if (!mounted) return;
    setState(() {
      _criaturas.removeWhere((item) => item.id == criatura.id);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Criatura ${criatura.nome} excluído.')),
    );
  }

  void _atualizarPesquisa() {
    setState(() {
      _pesquisa = _pesquisaController.text.trim().toLowerCase();
    });
  }

  List<Criatura> get _criaturasFiltrados {
    final filtrados = _pesquisa.isEmpty
        ? List<Criatura>.from(_criaturas)
        : _criaturas.where((criatura) {
            return criatura.nome.toLowerCase().contains(_pesquisa);
          }).toList();
    _ordenarCriaturas(filtrados);
    return filtrados;
  }

  Future<void> _abrirCriatura(Criatura criatura) async {
    final resultado = await Navigator.push<dynamic>(
      context,
      MaterialPageRoute(
        builder: (_) => CriaturaDetalheScreen(
          criatura: criatura,
          nivelAlteravel: true,
          onEdit: _editarCriatura,
          onDelete: () => _excluirCriatura(criatura),
        ),
      ),
    );
    if ((resultado == true || resultado is Criatura) && mounted) {
      await _carregar();
    }
  }

  @override
  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;

    if (_carregando) {
      return Scaffold(
        backgroundColor: PTColors.background,
        appBar: _buildAppBar(),
        body: Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: _GridPainter())),
            const Center(child: CircularProgressIndicator()),
          ],
        ),
      );
    }

    if (_criaturas.isEmpty) {
      return Scaffold(
        backgroundColor: PTColors.background,
        appBar: _buildAppBar(),
        body: Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: _GridPainter())),
            const Center(child: Text('Nenhum cadastro.')),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _adicionarCriatura,
          icon: const Icon(Icons.add),
          label: const Text('Adicionar Cadastro'),
        ),
      );
    }

    final criaturasFiltrados = _criaturasFiltrados;

    return Scaffold(
      backgroundColor: PTColors.background,
      appBar: _buildAppBar(),
      body: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _GridPainter())),
          RefreshIndicator(
            onRefresh: _carregar,
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              itemCount: criaturasFiltrados.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return _buildPesquisa(tema, cores, criaturasFiltrados.length);
                }
                final criatura = criaturasFiltrados[index - 1];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _buildCriaturaResumo(criatura, tema, cores),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _adicionarCriatura,
        icon: const Icon(Icons.add),
        label: const Text('Adicionar Cadastro'),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: const Color(0xFF172B3B),
      foregroundColor: PTColors.white,
      title: Text(
        _nomeMenu,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.3,
        ),
      ),
      leading: IconButton(
        tooltip: 'Voltar',
        icon: const Icon(Icons.arrow_back),
        onPressed: () => Navigator.of(context).maybePop(),
      ),
      actions: [
        IconButton(
          tooltip: 'Atualizar',
          onPressed: _carregar,
          icon: const Icon(Icons.refresh),
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(5),
        child: Container(
          height: 5,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF397B9B),
                Color(0xFFB43B50),
                Color(0xFF397B9B),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPesquisa(ThemeData tema, ColorScheme cores, int quantidade) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.search, size: 20, color: cores.primary),
              const SizedBox(width: 8),
              Text(
                'Pesquisar',
                style: tema.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text(
                '$quantidade Cadastros',
                style: tema.textTheme.bodySmall?.copyWith(
                  color: cores.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _pesquisaController,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Digite o nome do ${_nomeCriatura.toLowerCase()}...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _pesquisaController.text.isNotEmpty
                  ? IconButton(
                      tooltip: 'Limpar pesquisa',
                      onPressed: () {
                        _pesquisaController.clear();
                      },
                      icon: const Icon(Icons.clear),
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 14,
              ),
            ),
          ),
          if (_pesquisa.isNotEmpty && _criaturasFiltrados.isEmpty) ...[
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cores.surfaceContainerHighest.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.search_off,
                    size: 40,
                    color: cores.onSurfaceVariant,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Nenhuma Criatura encontrada',
                    style: tema.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Não há Criatura com o nome "$_pesquisa".',
                    textAlign: TextAlign.center,
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: cores.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCriaturaResumo(
    Criatura criatura,
    ThemeData tema,
    ColorScheme cores,
  ) {
    final numeroTexto = criatura.numero == null
        ? null
        : '#${criatura.numero!.toString().padLeft(3, '0')}';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(17),
        onTap: () => _abrirCriatura(criatura),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFFE8F3E8),
            borderRadius: BorderRadius.circular(17),
            border: Border.all(
              color: const Color(0xFF263F50),
              width: 2,
            ),
            boxShadow: const [
              BoxShadow(
                color: PTColors.shadow,
                offset: Offset(0, 4),
                blurRadius: 0,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: 6,
                decoration: const BoxDecoration(
                  color: Color(0xFF263F50),
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(15),
                  ),
                ),
                child: Center(
                  child: Container(
                    width: 48,
                    height: 4,
                    decoration: const BoxDecoration(
                      color: Color(0xFFB43B50),
                      borderRadius: BorderRadius.vertical(
                        bottom: Radius.circular(4),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: PTColors.grass,
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(
                          color: const Color(0xFF172F3D),
                          width: 2,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: PTColors.shadow,
                            offset: Offset(0, 2),
                            blurRadius: 0,
                          ),
                        ],
                      ),
                      child: Container(
                        margin: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFDFAF4),
                          borderRadius: BorderRadius.circular(7),
                          border: Border.all(
                            color: PTColors.white.withValues(alpha: 0.65),
                            width: 1.2,
                          ),
                        ),
                        child: const Icon(
                          Icons.pets,
                          color: Color(0xFF172F3D),
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              if (numeroTexto != null) ...[
                                Text(
                                  numeroTexto,
                                  style: tema.textTheme.titleSmall?.copyWith(
                                    color: const Color(0xFF66625B),
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(width: 8),
                              ],
                              Flexible(
                                fit: FlexFit.loose,
                                child: Text(
                                  criatura.nome,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: tema.textTheme.titleMedium?.copyWith(
                                    color: const Color(0xFF172F3D),
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (criatura.tipos.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 4,
                              runSpacing: 4,
                              children: [
                                for (final tipo in criatura.tipos)
                                  _buildTipoChip(tipo, cores),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: Color(0xFF263F50),
                      size: 18,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTipoChip(String tipo, ColorScheme cores) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: cores.secondaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        tipo,
        style: TextStyle(
          color: cores.onSecondaryContainer,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = PTColors.border.withValues(alpha: 0.22)
      ..strokeWidth = 0.7;

    const spacing = 25.0;

    for (double x = 0; x <= size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    for (double y = 0; y <= size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    final markerPaint = Paint()
      ..color = PTColors.border.withValues(alpha: 0.5)
      ..strokeWidth = 1.2;

    for (double x = spacing * 2; x < size.width; x += spacing * 5) {
      for (double y = spacing * 2; y < size.height; y += spacing * 5) {
        canvas.drawCircle(Offset(x, y), 1.5, markerPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _GridPainter oldDelegate) => false;
}
