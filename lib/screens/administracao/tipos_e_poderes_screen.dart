import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../geradores/progressao.dart';
import '../../theme/app_colors.dart';
import '../../theme/pt_fichario.dart';

class TiposEPoderesScreen extends StatefulWidget {
  const TiposEPoderesScreen({super.key});

  @override
  State<TiposEPoderesScreen> createState() => _TiposEPoderesScreenState();
}

class _TiposEPoderesScreenState extends State<TiposEPoderesScreen> {
  List<String> _nomes = [];
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final prefs = await SharedPreferences.getInstance();
    final nomes =
        prefs.getStringList('tipos_e_poderes') ?? Progressao.tiposEPoderes;

    if (!mounted) return;

    setState(() {
      _nomes = List.of(nomes);
      _carregando = false;
    });
  }

  Future<void> _salvar(List<String> nomes) async {
    final prefs = await SharedPreferences.getInstance();
    final ok = await prefs.setStringList('tipos_e_poderes', nomes);

    if (!mounted) return;

    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível salvar.')),
      );
      return;
    }

    Progressao.configurarTiposEPoderes(nomes);
    setState(() => _nomes = List.of(nomes));
  }

  Future<void> _editar([int? indice]) async {
    final controller = TextEditingController(
      text: indice == null ? '' : _nomes[indice],
    );
    String? erro;

    final nome = await showDialog<String>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, atualizar) => AlertDialog(
          title: Text(indice == null ? 'Adicionar tipo ou poder' : 'Renomear'),
          content: TextField(
            controller: controller,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: 'Nome',
              hintText: 'Digite o nome',
              errorText: erro,
              prefixIcon: const Icon(Icons.label_outline),
            ),
            onSubmitted: (_) {
              final valor = controller.text.trim();
              if (_nomeValido(valor, indice)) {
                Navigator.pop(context, valor);
              } else {
                atualizar(
                  () => erro = 'Digite um nome válido e não repetido.',
                );
              }
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            FilledButton.icon(
              onPressed: () {
                final valor = controller.text.trim();

                if (!_nomeValido(valor, indice)) {
                  atualizar(
                    () => erro = 'Digite um nome válido e não repetido.',
                  );
                  return;
                }

                Navigator.pop(context, valor);
              },
              icon: const Icon(Icons.check),
              label: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );

    controller.dispose();

    if (nome == null) return;

    final nomes = List<String>.of(_nomes);

    if (indice == null) {
      nomes.add(nome);
    } else {
      nomes[indice] = nome;
    }

    await _salvar(nomes);
  }

  bool _nomeValido(String valor, int? indice) {
    return valor.isNotEmpty &&
        !_nomes.asMap().entries.any(
              (entrada) =>
                  entrada.key != indice &&
                  entrada.value.toLowerCase() == valor.toLowerCase(),
            );
  }

  Future<void> _excluir(int indice) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir nome?'),
        content: Text(
          'Remover “${_nomes[indice]}” da lista global? '
          'As criaturas já cadastradas não serão alteradas.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.pop(context, true),
            icon: const Icon(Icons.delete_outline),
            label: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    final nomes = List<String>.of(_nomes)..removeAt(indice);
    await _salvar(nomes);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PTColors.background,
      appBar: AppBar(
        backgroundColor: PTColors.primary,
        foregroundColor: PTColors.white,
        centerTitle: true,
        title: const Text(
          'Tipos e Poderes',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.3,
          ),
        ),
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _carregando ? null : () => _editar(),
        icon: const Icon(Icons.add),
        label: const Text('Adicionar'),
      ),
      body: PtGridBackground(
        child: _carregando
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(18, 20, 18, 100),
                children: [
                  PtFicharioCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: PTColors.lightBlue,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: PTColors.border,
                                  width: 1.5,
                                ),
                              ),
                              child: const Icon(
                                Icons.category_outlined,
                                color: PTColors.primary,
                                size: 25,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'CATÁLOGO GLOBAL',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: PTColors.subtitle,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: 1.1,
                                        ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    'Tipos e Poderes',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(
                                          color: PTColors.text,
                                          fontWeight: FontWeight.w900,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: PTColors.softSurface,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: PTColors.border),
                              ),
                              child: Text(
                                '${_nomes.length}',
                                style: const TextStyle(
                                  color: PTColors.text,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Divider(height: 1),
                        const SizedBox(height: 13),
                        Text(
                          'Gerencie a lista única utilizada no cadastro e nas '
                          'fichas das criaturas. Toque em um nome para '
                          'renomeá-lo ou use o ícone de exclusão para removê-lo.',
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: PTColors.text,
                                    height: 1.4,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      const Icon(
                        Icons.format_list_bulleted_rounded,
                        color: PTColors.primary,
                        size: 21,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'NOMES CADASTRADOS',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: PTColors.primary,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.8,
                            ),
                      ),
                      const Spacer(),
                      Text(
                        '${_nomes.length} ${_nomes.length == 1 ? 'item' : 'itens'}',
                        style:
                            Theme.of(context).textTheme.labelMedium?.copyWith(
                                  color: PTColors.subtitle,
                                  fontWeight: FontWeight.w700,
                                ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (_nomes.isEmpty)
                    PtFicharioCard(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 22),
                        child: Column(
                          children: [
                            Icon(
                              Icons.inbox_outlined,
                              size: 38,
                              color: PTColors.subtitle,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Nenhum tipo ou poder cadastrado.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Use “Adicionar” para criar o primeiro nome.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ...List.generate(_nomes.length, (i) {
                      final nome = _nomes[i];

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: PtFicharioCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          onTap: () => _editar(i),
                          child: Row(
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: PTColors.softSurface,
                                  borderRadius: BorderRadius.circular(9),
                                  border: Border.all(color: PTColors.border),
                                ),
                                child: Text(
                                  '${i + 1}',
                                  style: const TextStyle(
                                    color: PTColors.text,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  nome,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        color: PTColors.text,
                                        fontWeight: FontWeight.w800,
                                      ),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Renomear',
                                onPressed: () => _editar(i),
                                icon: const Icon(Icons.edit_outlined),
                              ),
                              IconButton(
                                tooltip: 'Excluir',
                                onPressed: () => _excluir(i),
                                color: PTColors.danger,
                                icon: const Icon(Icons.delete_outline),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                ],
              ),
      ),
    );
  }
}
