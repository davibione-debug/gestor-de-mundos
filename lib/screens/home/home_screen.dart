import '../../geradores/progressao.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../theme/app_colors.dart';
import '../../widgets/context_selector.dart';
import '../administracao/administracao_screen.dart';
import '../itens/itens_screen.dart';
import '../mapa/mapa_screen.dart';
import '../bestiario/bestiario_screen.dart';
import '../treinadores/treinadores_screen.dart';
import '../registros/registros_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _menuBestiario = 'Bestiário';
  String _menuMapa = 'Mapa';
  String _menuItens = 'Itens';
  String _appTitulo = 'Painel do Mestre';
  String _appSubtitulo = 'Escolha uma ferramenta';
  String _menuPersonagens = 'Personagens';
  String _menuRegistros = 'Registros';

  @override
  void initState() {
    super.initState();
    _carregarConfiguracao();
  }

  Future<void> _carregarConfiguracao() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey('tipos_e_poderes')) {
      Progressao.configurarTiposEPoderes(
          prefs.getStringList('tipos_e_poderes') ?? []);
    }
    if (!mounted) return;

    setState(() {
      _menuBestiario =
          prefs.getString('menu_bestiario')?.trim().isNotEmpty == true
              ? prefs.getString('menu_bestiario')!.trim()
              : 'Bestiário';

      _appTitulo = prefs.getString('app_titulo')?.trim().isNotEmpty == true
          ? prefs.getString('app_titulo')!.trim()
          : 'Painel do Mestre';

      _appSubtitulo =
          prefs.getString('app_subtitulo')?.trim().isNotEmpty == true
              ? prefs.getString('app_subtitulo')!.trim()
              : 'Escolha uma ferramenta';

      _menuMapa = prefs.getString('menu_mapa')?.trim().isNotEmpty == true
          ? prefs.getString('menu_mapa')!.trim()
          : 'Mapa';

      _menuItens = prefs.getString('menu_itens')?.trim().isNotEmpty == true
          ? prefs.getString('menu_itens')!.trim()
          : 'Itens';

      _menuRegistros =
          prefs.getString('menu_registros')?.trim().isNotEmpty == true
              ? prefs.getString('menu_registros')!.trim()
              : 'Registros';

      _menuPersonagens =
          prefs.getString('menu_personagens')?.trim().isNotEmpty == true
              ? prefs.getString('menu_personagens')!.trim()
              : 'Personagens';
    });
  }

  Future<void> _abrirAdministracao() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => const AdministracaoScreen(),
      ),
    );

    await _carregarConfiguracao();
  }

  void _abrirTela(Widget tela) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => tela,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PTColors.background,
      appBar: AppBar(
        backgroundColor: const Color(0xFF172B3B),
        foregroundColor: PTColors.white,
        title: const Text(
          'Gestor de Mundo',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.3,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Administração',
            onPressed: _abrirAdministracao,
            icon: const Icon(Icons.settings),
          ),
          const Padding(
            padding: EdgeInsets.only(right: 10),
            child: ContextSelector(),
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
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final desktop = constraints.maxWidth >= 700;
          final horizontalPadding = desktop ? 36.0 : 20.0;

          return Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _GridPainter(),
                ),
              ),
              SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  horizontalPadding,
                  25,
                  horizontalPadding,
                  32,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 760,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildApresentacao(context),
                        const SizedBox(height: 30),
                        _buildMapaCard(),
                        const SizedBox(height: 24),
                        if (desktop)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _buildMenuCard(
                                  titulo: _menuBestiario,
                                  descricao: 'Criaturas, fichas e informações',
                                  icon: Icons.menu_book_rounded,
                                  cor: PTColors.grass,
                                  fundo: PTColors.grassLight,
                                  tela: const PokedexScreen(),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _buildMenuCard(
                                  titulo: _menuPersonagens,
                                  descricao: 'Personagens, aliados e inimigos',
                                  icon: Icons.people_alt_rounded,
                                  cor: PTColors.psychic,
                                  fundo: PTColors.psychicLight,
                                  tela: const TreinadoresScreen(),
                                ),
                              ),
                            ],
                          )
                        else
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _buildMenuCard(
                                  titulo: _menuBestiario,
                                  descricao: 'Criaturas, fichas e informações',
                                  icon: Icons.menu_book_rounded,
                                  cor: PTColors.grass,
                                  fundo: PTColors.grassLight,
                                  tela: const PokedexScreen(),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: _buildMenuCard(
                                  titulo: _menuPersonagens,
                                  descricao: 'Personagens, aliados e inimigos',
                                  icon: Icons.people_alt_rounded,
                                  cor: PTColors.psychic,
                                  fundo: PTColors.psychicLight,
                                  tela: const TreinadoresScreen(),
                                ),
                              ),
                            ],
                          ),
                        const SizedBox(height: 16),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _buildMenuCard(
                                titulo: _menuItens,
                                descricao: 'Equipamentos e objetos',
                                icon: Icons.backpack_rounded,
                                cor: PTColors.fighting,
                                fundo: PTColors.fightingLight,
                                tela: const ItensScreen(),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: _buildMenuCard(
                                titulo: _menuRegistros,
                                descricao: 'Diário e notas da campanha',
                                icon: Icons.mic_rounded,
                                cor: PTColors.grass,
                                fundo: PTColors.grassLight,
                                tela: const RegistrosScreen(),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        _buildAdministracaoCard(),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildApresentacao(BuildContext context) {
    return Column(
      children: [
        Text(
          _appTitulo,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: const Color(0xFF203747),
                fontSize: 29,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.5,
              ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 9,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFF263F50),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: const Color(0xFF70AFC0),
              width: 2,
            ),
            boxShadow: const [
              BoxShadow(
                color: PTColors.shadow,
                offset: Offset(0, 3),
                blurRadius: 0,
              ),
            ],
          ),
          child: Text(
            _appSubtitulo,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: PTColors.white,
              fontSize: 13,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.3,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMapaCard() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _abrirTela(const MapaScreen()),
        child: Container(
          constraints: const BoxConstraints(
            minHeight: 142,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFFDCEEF0),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: const Color(0xFF263F50),
              width: 2.5,
            ),
            boxShadow: const [
              BoxShadow(
                color: PTColors.shadow,
                offset: Offset(0, 5),
                blurRadius: 0,
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                right: 12,
                top: 8,
                bottom: 8,
                child: Icon(
                  Icons.explore_outlined,
                  size: 112,
                  color: PTColors.primary.withValues(alpha: 0.07),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(17),
                child: Row(
                  children: [
                    _buildIconBadge(
                      Icons.map_rounded,
                      PTColors.primary,
                      const Color(0xFFD8F0F0),
                      size: 76,
                      iconColor: const Color(0xFF172F3D),
                    ),
                    const SizedBox(width: 17),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _menuMapa,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF172F3D),
                              fontSize: 21,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Regiões, locais, eventos e pontos de interesse',
                            style: TextStyle(
                              color: Color(0xFF344C58),
                              fontSize: 14,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: Color(0xFF263F50),
                      size: 23,
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 0,
                left: 90,
                right: 90,
                child: Container(
                  height: 5,
                  decoration: const BoxDecoration(
                    color: Color(0xFFB43B50),
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(5),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuCard({
    required String titulo,
    required String descricao,
    required IconData icon,
    required Color cor,
    required Color fundo,
    required Widget tela,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(17),
        onTap: () => _abrirTela(tela),
        child: Container(
          height: 183,
          decoration: BoxDecoration(
            color: fundo,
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
                height: 49,
                decoration: const BoxDecoration(
                  color: Color(0xFF263F50),
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(14),
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      top: 0,
                      left: 28,
                      right: 28,
                      child: Container(
                        height: 4,
                        decoration: const BoxDecoration(
                          color: Color(0xFFB43B50),
                          borderRadius: BorderRadius.vertical(
                            bottom: Radius.circular(4),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 10,
                      top: 9,
                      child: Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: cor,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: PTColors.white,
                            width: 1,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 10,
                      top: 9,
                      child: Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: cor,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: PTColors.white,
                            width: 1,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Transform.translate(
                offset: const Offset(0, -25),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: _buildIconBadge(
                      icon,
                      cor,
                      fundo,
                      size: 62,
                      iconColor: const Color(0xFF172F3D),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(15, 0, 15, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF203747),
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 1.5),
                    Text(
                      descricao,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF34434A),
                        fontSize: 13,
                        height: 1.3,
                      ),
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

  Widget _buildIconBadge(
    IconData icon,
    Color cor,
    Color fundo, {
    double size = 62,
    Color iconColor = const Color(0xFFFFFFFF),
  }) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: cor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFF172F3D),
          width: 2,
        ),
        boxShadow: const [
          BoxShadow(
            color: PTColors.shadow,
            offset: Offset(0, 3),
            blurRadius: 0,
          ),
        ],
      ),
      child: Container(
        margin: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: fundo,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: PTColors.white.withValues(alpha: 0.65),
            width: 1.5,
          ),
        ),
        child: Icon(
          icon,
          color: iconColor,
          size: size * 0.48,
        ),
      ),
    );
  }

  Widget _buildAdministracaoCard() {
    return OutlinedButton.icon(
      onPressed: _abrirAdministracao,
      icon: const Icon(Icons.settings_rounded),
      label: const Text('Administração'),
      style: OutlinedButton.styleFrom(
        foregroundColor: PTColors.primary,
        backgroundColor: PTColors.surface,
        minimumSize: const Size.fromHeight(54),
        side: const BorderSide(
          color: PTColors.primary,
          width: 1.5,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(13),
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
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        paint,
      );
    }

    for (double y = 0; y <= size.height; y += spacing) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        paint,
      );
    }

    final markerPaint = Paint()
      ..color = PTColors.border.withValues(alpha: 0.5)
      ..strokeWidth = 1.2;

    for (double x = spacing * 2; x < size.width; x += spacing * 5) {
      for (double y = spacing * 2; y < size.height; y += spacing * 5) {
        canvas.drawCircle(
          Offset(x, y),
          1.5,
          markerPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _GridPainter oldDelegate) => false;
}
