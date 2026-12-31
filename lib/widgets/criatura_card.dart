import 'package:flutter/material.dart';

import '../models/criatura.dart';
import '../models/item.dart';
import '../geradores/bonus_itens.dart';
import '../models/reacao.dart';
import '../theme/app_colors.dart';

class CriaturaCard extends StatelessWidget {
  final Criatura criatura;
  final Item? itemEquipado;
  final VoidCallback? onDelete;
  final bool nivelAlteravel;
  final ValueChanged<int>? onNivelChanged;
  final bool batalhaAberta;
  final VoidCallback? onBatalha;
  final bool batalhaNoFinal;
  final Widget? conteudoAdicional;

  const CriaturaCard({
    super.key,
    required this.criatura,
    this.itemEquipado,
    this.onDelete,
    this.nivelAlteravel = false,
    this.onNivelChanged,
    this.batalhaAberta = false,
    this.onBatalha,
    this.batalhaNoFinal = false,
    this.conteudoAdicional,
  });

  Widget _tituloSecao(String titulo, Color cor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5,
            height: 19,
            decoration: BoxDecoration(
              color: cor,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            titulo,
            style: const TextStyle(
              color: PTColors.text,
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _efetividade(String titulo, String valor, Color cor) {
    if (valor.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$titulo: ',
            style: TextStyle(
              color: cor,
              fontSize: 14,
              fontWeight: FontWeight.w900,
            ),
          ),
          Expanded(
            child: Text(
              valor,
              style: const TextStyle(
                color: PTColors.text,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _atributo(String titulo, String valor, Color cor) {
    final bonusItem = BonusItens.bonusCaracteristica(itemEquipado, titulo);

    final valores = <String, List<int>>{
      'Força': [criatura.forca, criatura.bonusForca],
      'Habilidade': [criatura.habilidade, criatura.bonusHabilidade],
      'Resistência': [criatura.resistencia, criatura.bonusResistencia],
      'Armadura': [criatura.armadura, criatura.bonusArmadura],
      'Defesa Especial': [
        criatura.defesaEspecial,
        criatura.bonusDefesaEspecial,
      ],
      'Poder de Fogo': [
        criatura.poderDeFogo,
        criatura.bonusPoderDeFogo,
      ],
    };

    final dados = valores[titulo];
    final bonusTotal = (dados?[1] ?? 0) + bonusItem;
    final textoBonus = bonusTotal >= 0 ? '+$bonusTotal' : '$bonusTotal';

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
        decoration: BoxDecoration(
          color: PTColors.softSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: PTColors.border.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 4,
              height: 23,
              decoration: BoxDecoration(
                color: cor,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                titulo,
                maxLines: 2,
                overflow: TextOverflow.clip,
                style: const TextStyle(
                  color: PTColors.text,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: bonusItem != 0 && dados != null
                        ? '${dados[0]}'
                        : valor.isEmpty
                            ? '—'
                            : valor,
                    style: const TextStyle(
                      color: PTColors.text,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  if (bonusItem != 0 && dados != null)
                    TextSpan(
                      text: ' ($textoBonus)',
                      style: const TextStyle(
                        color: Colors.blue,
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                ],
              ),
              textAlign: TextAlign.right,
            ),
          ],
        ),
      ),
    );
  }

  Widget _recurso(
    String titulo,
    String valor,
    Color cor,
    IconData icone,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 7,
        ),
        decoration: BoxDecoration(
          color: cor.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: cor.withValues(alpha: 0.25),
          ),
        ),
        child: Row(
          children: [
            Icon(
              icone,
              color: cor,
              size: 19,
            ),
            const SizedBox(width: 7),
            Text(
              titulo,
              style: TextStyle(
                color: cor,
                fontSize: 12,
                fontWeight: FontWeight.w900,
              ),
            ),
            const Spacer(),
            Text(
              valor,
              style: const TextStyle(
                color: PTColors.text,
                fontSize: 17,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _nivel() {
    final nivelFormatado = criatura.nivel.toString().padLeft(2, '0');

    if (!nivelAlteravel || onNivelChanged == null) {
      return Text(
        'Nível $nivelFormatado',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w900,
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(7),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: criatura.nivel,
          isDense: true,
          icon: const Icon(
            Icons.arrow_drop_down,
            color: PTColors.fire,
          ),
          style: const TextStyle(
            color: PTColors.text,
            fontSize: 14,
            fontWeight: FontWeight.w900,
          ),
          items: List.generate(
            100,
            (index) {
              final nivel = index + 1;

              return DropdownMenuItem<int>(
                value: nivel,
                child: Text(
                  'Nível ${nivel.toString().padLeft(2, '0')}',
                  style: const TextStyle(
                    color: PTColors.text,
                  ),
                ),
              );
            },
          ),
          onChanged: (nivel) {
            if (nivel != null) {
              onNivelChanged!(nivel);
            }
          },
        ),
      ),
    );
  }

  Widget _poderesLinha() {
    final partes = <InlineSpan>[];

    if (criatura.poderes.isEmpty) {
      partes.add(
        const TextSpan(
          text: '—',
          style: TextStyle(
            color: PTColors.subtitle,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    } else {
      for (var i = 0; i < criatura.poderes.length; i++) {
        final poder = criatura.poderes[i];
        final bonusItem = BonusItens.bonusPoder(
          itemEquipado,
          poder.tipo,
        );
        final bonusTotal = poder.bonus + bonusItem;
        final textoBonus = bonusTotal >= 0 ? '+$bonusTotal' : '$bonusTotal';

        final valorTexto = bonusItem != 0
            ? '${poder.valorBase}'
            : poder.original
                ? '${poder.valorBase}'
                : '${poder.valorTotal}';

        if (i > 0) {
          partes.add(
            const TextSpan(
              text: ', ',
              style: TextStyle(
                color: PTColors.text,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
          );
        }

        partes.add(TextSpan(
          text: poder.tipo,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w900,
          ),
        ));
        partes.add(TextSpan(
          text: ' $valorTexto',
          style: const TextStyle(
            color: PTColors.text,
            fontSize: 16,
            fontWeight: FontWeight.w900,
          ),
        ));

        if (bonusItem != 0) {
          partes.add(
            TextSpan(
              text: ' ($textoBonus)',
              style: const TextStyle(
                color: Colors.blue,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
          );
        } else if (poder.original && poder.bonus > 0) {
          partes.add(
            TextSpan(
              text: ' (+${poder.bonus})',
              style: const TextStyle(
                color: PTColors.text,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
          );
        }
      }
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 6,
        runSpacing: 4,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 5,
                height: 19,
                decoration: BoxDecoration(
                  color: PTColors.electric,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Poderes:',
                style: TextStyle(
                  color: PTColors.text,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          Text.rich(TextSpan(children: partes)),
        ],
      ),
    );
  }

  Widget _moveItem(String move) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(
              Icons.flash_on,
              color: PTColors.electric,
              size: 17,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              move,
              style: const TextStyle(
                color: PTColors.text,
                fontSize: 15,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _movesLinha() {
    final moves = criatura.moves
        .map((move) => move.trim())
        .where((move) => move.isNotEmpty)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _tituloSecao(
          'Pontos para Vantagens: ${criatura.pontosMoveIniciais}',
          PTColors.electric,
        ),
        const SizedBox(height: 5),
        if (moves.isEmpty)
          const Text(
            '—',
            style: TextStyle(
              color: PTColors.subtitle,
              fontSize: 14,
            ),
          )
        else
          ...moves.map(_moveItem),
        if (criatura.pontosMoveProgressao > 0) ...[
          const SizedBox(height: 2),
          Row(
            children: [
              const Icon(
                Icons.add_circle_outline,
                color: PTColors.electric,
                size: 18,
              ),
              const SizedBox(width: 6),
              Text(
                '+${criatura.pontosMoveProgressao} por Progressão',
                style: const TextStyle(
                  color: PTColors.electric,
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bonusResistenciaItem =
        BonusItens.bonusCaracteristica(itemEquipado, 'Resistência');

    final pvCalculado = (criatura.resistencia +
            criatura.bonusResistencia +
            bonusResistenciaItem) *
        5;

    final peCalculado = criatura.poderes.fold(0, (soma, p) {
      final ehTipoUnico = criatura.tipos.length == 1;
      final mesmoTipo = ehTipoUnico &&
          criatura.tipos.first.trim().toLowerCase() ==
              p.tipo.trim().toLowerCase();

      final bonusItem = BonusItens.bonusPoder(itemEquipado, p.tipo);
      final valorPoder = p.valorBase + p.bonus + bonusItem;

      return soma + (mesmoTipo ? valorPoder * 2 : valorPoder);
    });
    final tipos = criatura.tipos
        .where(
          (tipo) => tipo.trim().isNotEmpty,
        )
        .toList();
    final reacaoTipica1 = Reacao.porNome(
      criatura.reacaoTipica1,
      padrao: 'Bravo',
    );
    final reacaoTipica2 = Reacao.porNome(
      criatura.reacaoTipica2,
      padrao: 'Atrevido',
    );
    final reacaoAtual = Reacao.porNome(criatura.reacao);

    final reacoesTexto = criatura.nivel == 1
        ? [
            '${reacaoTipica1.nome} ${reacaoTipica1.distribuicao}',
            '${reacaoTipica2.nome} ${reacaoTipica2.distribuicao}',
          ]
        : ['${reacaoAtual.nome} ${reacaoAtual.distribuicao}'];

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFDFAF4), // Fundo bege claro
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: const Color(0xFF263F50), // Borda escura
          width: 2,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000), // Sombra sólida
            offset: Offset(0, 4),
            blurRadius: 0,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                13,
                11,
                13,
                13,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF263F50), // Azul escuro do menu
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(
                        color: const Color(0xFF172F3D),
                        width: 2,
                      ),
                    ),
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
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            _nivel(),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            Expanded(
                              child: Text.rich(
                                TextSpan(children: [
                                  if (tipos.isEmpty) const TextSpan(text: '—'),
                                  for (var i = 0; i < tipos.length; i++) ...[
                                    if (i > 0) const TextSpan(text: ' / '),
                                    TextSpan(text: tipos[i]),
                                  ],
                                  if (criatura.lendario)
                                    const TextSpan(text: ' Lendário'),
                                ]),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                for (final reacao in reacoesTexto)
                                  Text(
                                    reacao,
                                    textAlign: TextAlign.right,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (criatura.nivel == 1 && criatura.descricao.isNotEmpty) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: PTColors.surface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: PTColors.border),
                      ),
                      child: Text(
                        criatura.descricao,
                        style: const TextStyle(
                          color: PTColors.text,
                          fontSize: 14,
                          height: 1.4,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  Row(
                    children: [
                      _atributo(
                        'Força',
                        criatura.forcaTexto,
                        PTColors.fire,
                      ),
                      const SizedBox(width: 6),
                      _atributo(
                        'Armadura',
                        criatura.armaduraTexto,
                        PTColors.fighting,
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      _atributo(
                        'Habilidade',
                        criatura.habilidadeTexto,
                        PTColors.water,
                      ),
                      const SizedBox(width: 6),
                      _atributo(
                        'Defesa Especial',
                        criatura.defesaEspecialTexto,
                        PTColors.psychic,
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      _atributo(
                        'Resistência',
                        criatura.resistenciaTexto,
                        PTColors.grass,
                      ),
                      const SizedBox(width: 6),
                      _atributo(
                        'Poder de Fogo',
                        criatura.poderDeFogoTexto,
                        PTColors.electric,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _efetividade(
                        'Super Efetivo',
                        criatura.superEfetivo,
                        PTColors.grass,
                      ),
                      _efetividade(
                        'Pouco Efetivo',
                        criatura.poucoEfetivo,
                        PTColors.fighting,
                      ),
                      _efetividade(
                        'Imune',
                        criatura.imune,
                        PTColors.subtitle,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (!batalhaAberta) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _recurso(
                          'PV',
                          pvCalculado.toString(),
                          PTColors.fire,
                          Icons.favorite,
                        ),
                        const SizedBox(width: 6),
                        _recurso(
                          'PE',
                          peCalculado.toString(),
                          PTColors.water,
                          Icons.bolt,
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 9),
                  _poderesLinha(),
                  if (!batalhaAberta) ...[
                    const SizedBox(height: 5),
                    _movesLinha(),
                  ],
                  if (!batalhaAberta && onBatalha != null) ...[
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 52,
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: onBatalha,
                        icon: const Icon(Icons.sports_mma),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.blue.shade700,
                          foregroundColor: Colors.white,
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        label: const Text(
                          'Batalha!',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (conteudoAdicional != null) ...[
              conteudoAdicional!,
            ],
          ],
        ),
      ),
    );
  }
}
