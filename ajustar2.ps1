$ErrorActionPreference = "Stop"
$f = "lib\screens\mapa\ponto_interesse_edit_screen.dart"
$c = Get-Content $f -Raw

function Abortar($msg) {
    Write-Host "ABORTADO: $msg" -ForegroundColor Red
    Write-Host "Nada foi gravado." -ForegroundColor Yellow
    exit 1
}

if ($c.Contains("Future<void> _editarEncontro")) { Abortar "metodo _editarEncontro ja existe" }
if (-not $c.Contains("onTap: () {},"))            { Abortar "nao achei 'onTap: () {},'" }

$antigoTap = "onTap: () {},`r`nonDelete: () => _excluirEncontro(e),"
$novoTap   = "onTap: () => _editarEncontro(encontro: e),`r`nonDelete: () => _excluirEncontro(e),"
if (-not $c.Contains($antigoTap)) {
    $antigoTap = "onTap: () {},`nonDelete: () => _excluirEncontro(e),"
    $novoTap   = "onTap: () => _editarEncontro(encontro: e),`nonDelete: () => _excluirEncontro(e),"
    if (-not $c.Contains($antigoTap)) { Abortar "nao achei o onTap do card no formato esperado" }
}
$c = $c.Replace($antigoTap, $novoTap)

$antigoCtor = @"
  final List<Criatura> criaturas;
  final Encontro? encontro;
  final String nomeCriatura;

  const _EncontroDialog({
    required this.criaturas,
    this.encontro,
    required this.nomeCriatura,
  });
"@
$novoCtor = @"
  final List<Criatura> criaturas;
  final Encontro? encontro;
  final String nomeCriatura;
  final bool mostrarLeguas;

  const _EncontroDialog({
    required this.criaturas,
    this.encontro,
    required this.nomeCriatura,
    this.mostrarLeguas = false,
  });
"@
if (-not $c.Contains($antigoCtor)) { Abortar "nao achei o construtor do _EncontroDialog no PI" }
$c = $c.Replace($antigoCtor, $novoCtor)

$antigoRet = @"
              Encontro(
                criatura: _criatura,
                condicao: _condicao.text.trim(),
                raro: _raro,
                periodo: _periodo,
                leguaMin: int.tryParse(_leguaMin.text.trim()),
                leguaMax: int.tryParse(_leguaMax.text.trim()),
                nivelFixo: int.tryParse(_nivelFixo.text.trim()),
              ),
"@
$novoRet = @"
              Encontro(
                criatura: _criatura,
                condicao: _condicao.text.trim(),
                raro: _raro,
                periodo: _periodo,
                leguaMin: widget.mostrarLeguas
                    ? int.tryParse(_leguaMin.text.trim())
                    : null,
                leguaMax: widget.mostrarLeguas
                    ? int.tryParse(_leguaMax.text.trim())
                    : null,
                nivelFixo: int.tryParse(_nivelFixo.text.trim()),
              ),
"@
if (-not $c.Contains($antigoRet)) { Abortar "nao achei o retorno do Encontro no PI" }
$c = $c.Replace($antigoRet, $novoRet)

$ancora = "  Future<void> _excluirEncontro(Encontro encontro) async {"
$metodo = @"
  Future<void> _editarEncontro({
    Encontro? encontro,
    int modalidade = 0,
  }) async {
    final repo = CriaturasRepository();
    final criaturas = await repo.carregar();
    if (!mounted) return;

    if (criaturas.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nenhuma criatura cadastrada.')),
      );
      return;
    }

    final resultado = await showDialog<Encontro>(
      context: context,
      builder: (_) => _EncontroDialog(
        criaturas: criaturas,
        encontro: encontro,
        nomeCriatura: _nomeCriatura,
      ),
    );

    if (resultado == null || !mounted) return;

    List<Encontro> porModalidade(Grupo g, int m) {
      switch (m) {
        case 0:
          return g.diurno;
        case 1:
          return g.noturno;
        case 2:
          return g.pesca;
        default:
          return g.surfe;
      }
    }

    final listaAtual = porModalidade(_encontrosCriaturas, modalidade);

    final novaLista = encontro == null
        ? [...listaAtual, resultado]
        : listaAtual
            .map((e) => identical(e, encontro) ? resultado : e)
            .toList();

    setState(() {
      _encontrosCriaturas = Grupo(
        id: _encontrosCriaturas.id,
        nome: _encontrosCriaturas.nome,
        diurno: modalidade == 0 ? novaLista : _encontrosCriaturas.diurno,
        noturno: modalidade == 1 ? novaLista : _encontrosCriaturas.noturno,
        pesca: modalidade == 2 ? novaLista : _encontrosCriaturas.pesca,
        surfe: modalidade == 3 ? novaLista : _encontrosCriaturas.surfe,
      );
    });
  }

  Future<void> _excluirEncontro(Encontro encontro) async {
"@
if (-not $c.Contains($ancora)) { Abortar "nao achei a ancora _excluirEncontro" }
$c = $c.Replace($ancora, $metodo)

$ocorrEditar = ([regex]::Matches($c, "Future<void> _editarEncontro")).Count
$ocorrOnTap  = ([regex]::Matches($c, "onTap: \(\) => _editarEncontro")).Count
$ocorrClasse = ([regex]::Matches($c, "class PontoInteresseEditScreen")).Count

if ($ocorrEditar -ne 1) { Abortar "esperava 1 _editarEncontro, achei $ocorrEditar" }
if ($ocorrOnTap  -ne 1) { Abortar "esperava 1 onTap=>_editarEncontro, achei $ocorrOnTap" }
if ($ocorrClasse -ne 1) { Abortar "esperava 1 class PontoInteresseEditScreen, achei $ocorrClasse" }

Set-Content -Path $f -Value $c -Encoding UTF8
Write-Host "OK: ajuste aplicado. _editarEncontro=1, onTap=1, classe=1." -ForegroundColor Green
Write-Host "Agora rode: flutter analyze" -ForegroundColor Yellow
