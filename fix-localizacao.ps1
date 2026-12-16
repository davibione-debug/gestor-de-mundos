$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$arquivo = ".\lib\screens\mapa\ponto_interesse_screen.dart"
Copy-Item $arquivo "$arquivo.bak2" -Force

$conteudo = Get-Content $arquivo -Raw -Encoding UTF8

$conteudo = $conteudo.Replace(
    '  List<String> _nomesLocais = [];',
    '  List<Local> _locaisDoPonto = [];'
)

$antigoCarregar = @'
  Future<void> _carregarNomesLocais() async {
    final locais = await _repository.carregar();
    final nomes = <String>[];

    for (final local in locais) {
      final mapa = local.toMap();
      final pontos = mapa['pontosInteresse'];

      if (pontos is! List) continue;

      final encontrado = pontos.any((ponto) {
        if (ponto is! Map) return false;
        return ponto['id']?.toString() == _pontoAtual.id;
      });

      if (encontrado && !nomes.contains(local.nome)) {
        nomes.add(local.nome);
      }
    }

    if (!mounted) return;

    setState(() {
      _nomesLocais = nomes;
    });
  }
'@

$novoCarregar = @'
  Future<void> _carregarNomesLocais() async {
    final locais = await _repository.carregar();
    final encontrados = <Local>[];
    final idAlvo = _pontoAtual.id.toString();

    for (final local in locais) {
      final achouNoModel =
          local.pontosInteresse.any((p) => p.id.toString() == idAlvo);

      bool achouNoMap = false;
      if (!achouNoModel) {
        final mapa = local.toMap();
        final pontos = mapa['pontosInteresse'] ?? mapa['pontos_interesse'];
        if (pontos is List) {
          achouNoMap = pontos.any((p) {
            if (p is! Map) return false;
            return p['id']?.toString() == idAlvo ||
                p['cadastroBaseId']?.toString() == idAlvo;
          });
        }
      }

      if ((achouNoModel || achouNoMap) &&
          !encontrados.any((l) => l.id == local.id)) {
        encontrados.add(local);
      }
    }

    if (!mounted) return;
    setState(() => _locaisDoPonto = encontrados);
  }
'@

if (-not $conteudo.Contains($antigoCarregar)) {
    Write-Host "ERRO: bloco _carregarNomesLocais nao encontrado." -ForegroundColor Red
    exit 1
}
$conteudo = $conteudo.Replace($antigoCarregar, $novoCarregar)

$antigoBuild = @'
  Widget _buildLocalizacao() {
    if (_nomesLocais.isEmpty) {
      return const SizedBox.shrink();
    }

    return _secao(
      'LOCALIZAÇÃO',
      Icons.location_on_outlined,
      _azul,
      [
        _linhaInformacao(
          'Local',
          _nomesLocais.join(', '),
          Icons.place_outlined,
        ),
      ],
    );
  }
'@

$novoBuild = @'
  Widget _buildLocalizacao() {
    if (_locaisDoPonto.isEmpty) return const SizedBox.shrink();

    return _secao(
      'LOCALIZAÇÃO',
      Icons.place_outlined,
      _vermelho,
      [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Text('Local: '),
            for (int i = 0; i < _locaisDoPonto.length; i++) ...[
              if (i > 0) const Text(', '),
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => LocalScreen(local: _locaisDoPonto[i]),
                    ),
                  );
                },
                child: Text(
                  _locaisDoPonto[i].nome,
                  style: const TextStyle(
                    color: Colors.blue,
                    decoration: TextDecoration.underline,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
'@

if (-not $conteudo.Contains($antigoBuild)) {
    Write-Host "ERRO: bloco _buildLocalizacao nao encontrado." -ForegroundColor Red
    exit 1
}
$conteudo = $conteudo.Replace($antigoBuild, $novoBuild)

if (-not $conteudo.Contains("import 'local_screen.dart';")) {
    $conteudo = $conteudo.Replace(
        "import 'ponto_interesse_edit_screen.dart';",
        "import 'ponto_interesse_edit_screen.dart';`r`nimport 'local_screen.dart';"
    )
}

$conteudo = $conteudo.Replace('_nomesLocais.isNotEmpty', '_locaisDoPonto.isNotEmpty')

$utf8SemBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText((Resolve-Path $arquivo), $conteudo, $utf8SemBom)

Write-Host "OK: correcao aplicada." -ForegroundColor Green
Write-Host "Backup: $arquivo.bak2" -ForegroundColor Yellow