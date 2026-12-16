$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$nl = [Environment]::NewLine

# ============================================================
# 1) Local.fromMap — normalizar conexões
# ============================================================
$fLocal = ".\lib\models\local.dart"
Copy-Item $fLocal "$fLocal.bak_conex" -Force
$c = Get-Content $fLocal -Raw -Encoding UTF8

$antigoConex = @'
      conexoes: mapa['conexoes'] is List
          ? List<dynamic>.from(mapa['conexoes'] as List)
          : _listaStrings(mapa['conexoes']),
'@

$novoConex = @'
      conexoes: _conexoesFromList(mapa['conexoes']),
'@

if (-not $c.Contains($antigoConex)) {
    Write-Host "ERRO: trecho de conexoes em Local.fromMap nao encontrado." -ForegroundColor Red
    exit 1
}
$c = $c.Replace($antigoConex, $novoConex)

# Inserir o helper _conexoesFromList antes de _listaStrings
$marcadorLista = '  static List<String> _listaStrings('
$helper = @'
  static List<Map<String, dynamic>> _conexoesFromList(dynamic valor) {
    if (valor is! List) return [];

    final resultado = <Map<String, dynamic>>[];

    for (final item in valor) {
      if (item is Map) {
        final mapa = Map<String, dynamic>.from(item);
        final localId = mapa['localId']?.toString();
        final nome = mapa['nome']?.toString() ?? '';
        final direcao = mapa['direcao']?.toString() ?? '';
        final leguas = _int(mapa['leguas']);

        resultado.add({
          'direcao': direcao,
          'leguas': leguas,
          'localId': (localId == null || localId.isEmpty) ? null : localId,
          'nome': nome,
        });
      } else if (item != null) {
        final texto = item.toString().trim();
        if (texto.isEmpty || texto == '-') continue;
        resultado.add({
          'direcao': '',
          'leguas': 0,
          'localId': null,
          'nome': texto,
        });
      }
    }

    return resultado;
  }

'@

if (-not $c.Contains($marcadorLista)) {
    Write-Host "ERRO: marcador _listaStrings nao encontrado em Local." -ForegroundColor Red
    exit 1
}
$c = $c.Replace($marcadorLista, $helper + $marcadorLista)

[System.IO.File]::WriteAllText((Resolve-Path $fLocal), $c, (New-Object System.Text.UTF8Encoding($false)))
Write-Host "OK: Local.fromMap normaliza conexoes." -ForegroundColor Green

# ============================================================
# 2) local_edit_screen.dart — salvar 'nome' junto
# ============================================================
$fEdit = ".\lib\screens\mapa\local_edit_screen.dart"
Copy-Item $fEdit "$fEdit.bak_conex" -Force
$c = Get-Content $fEdit -Raw -Encoding UTF8

$antigoSalvar = @'
    mapa['conexoes'] = <dynamic>[
      ..._localAtual.conexoes.whereType<String>(),
      ..._conexoesEdicao.map(
        (conexao) => <String, dynamic>{
          'direcao': conexao.direcao,
          'leguas': int.tryParse(conexao.leguasController.text.trim()) ?? 0,
          'localId': conexao.localId,
        },
      ),
    ];
'@

$novoSalvar = @'
    final nomesPorId = <String, String>{
      for (final l in _locaisConexao) l.id: l.nome,
    };
    mapa['conexoes'] = <dynamic>[
      ..._localAtual.conexoes.whereType<String>(),
      ..._conexoesEdicao.map(
        (conexao) => <String, dynamic>{
          'direcao': conexao.direcao,
          'leguas': int.tryParse(conexao.leguasController.text.trim()) ?? 0,
          'localId': conexao.localId,
          'nome': conexao.localId == null
              ? ''
              : (nomesPorId[conexao.localId] ?? ''),
        },
      ),
    ];
'@

if (-not $c.Contains($antigoSalvar)) {
    Write-Host "ERRO: trecho de conexoes em _salvar nao encontrado." -ForegroundColor Red
    exit 1
}
$c = $c.Replace($antigoSalvar, $novoSalvar)
[System.IO.File]::WriteAllText((Resolve-Path $fEdit), $c, (New-Object System.Text.UTF8Encoding($false)))
Write-Host "OK: local_edit_screen salva nome da conexao." -ForegroundColor Green

# ============================================================
# 3) local_screen.dart — render com fallback
# ============================================================
$fScreen = ".\lib\screens\mapa\local_screen.dart"
Copy-Item $fScreen "$fScreen.bak_conex" -Force
$c = Get-Content $fScreen -Raw -Encoding UTF8

$antigoRender = @'
      final leguas = (conexao['leguas'] ?? 0).toString().padLeft(2, '0');
      final localId = conexao['localId'];
      debugPrint('[DEBUG CONEXAO] localId=$localId');

      Local? localDestino;
      var destino = 'Destino não encontrado';

      debugPrint(
          '[DEBUG CONEXAO] Procurando em ${_locaisConexaoCache.length} locais:');
      for (final l in _locaisConexaoCache) {
        debugPrint('[DEBUG CONEXAO]   local.id=${l.id} nome=${l.nome}');
      }
      for (final local in _locaisConexaoCache) {
        if (local.id.toString() == localId.toString()) {
          localDestino = local;
          destino = local.nome;
          break;
        }
      }
'@

$novoRender = @'
      final leguas = (conexao['leguas'] ?? 0).toString().padLeft(2, '0');
      final localId = conexao['localId']?.toString();
      final nomeSalvo = (conexao['nome'] ?? '').toString();

      Local? localDestino;
      if (localId != null && localId.isNotEmpty) {
        for (final local in _locaisConexaoCache) {
          if (local.id.toString() == localId) {
            localDestino = local;
            break;
          }
        }
      }

      final linkavel = localDestino != null;
      final destino = localDestino?.nome
          ?? (nomeSalvo.isNotEmpty ? nomeSalvo : 'Destino não encontrado');
'@

if (-not $c.Contains($antigoRender)) {
    Write-Host "ERRO: trecho de debug/render de conexao nao encontrado em local_screen." -ForegroundColor Red
    exit 1
}
$c = $c.Replace($antigoRender, $novoRender)

# Ajustar o estilo do Text para cinza quando nao linkavel
$antigoEstilo = @'
                    child: Text(
                      destino,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: _azul,
                        decoration: TextDecoration.underline,
                      ),
                    ),
'@

$novoEstilo = @'
                    child: Text(
                      destino,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: linkavel ? _azul : _texto,
                        decoration: linkavel
                            ? TextDecoration.underline
                            : TextDecoration.none,
                      ),
                    ),
'@

if (-not $c.Contains($antigoEstilo)) {
    Write-Host "ERRO: trecho de estilo do Text de conexao nao encontrado." -ForegroundColor Red
    exit 1
}
$c = $c.Replace($antigoEstilo, $novoEstilo)

# Ajustar onTap para usar 'linkavel'
$antigoOnTap = @'
                  child: InkWell(
                    onTap: localDestino == null
                        ? null
                        : () {
'@

$novoOnTap = @'
                  child: InkWell(
                    onTap: linkavel
                        ? () {
'@

if (-not $c.Contains($antigoOnTap)) {
    Write-Host "ERRO: trecho de onTap da conexao nao encontrado." -ForegroundColor Red
    exit 1
}
$c = $c.Replace($antigoOnTap, $novoOnTap)

# Fechar o colchete do onTap (o original tinha ':' antes do null; agora tem '?')
$antigoFechaTap = @'
                          },
                  ),
'@

# Não precisa mexer no fechamento, mas o ':' virou '?' e o corpo foi mantido.
# Verificar se ainda restou algum ': null,' no trecho
if ($c.Contains("onTap: localDestino == null")) {
    Write-Host "AVISO: ainda ha referencia a localDestino == null no onTap." -ForegroundColor Yellow
}

[System.IO.File]::WriteAllText((Resolve-Path $fScreen), $c, (New-Object System.Text.UTF8Encoding($false)))
Write-Host "OK: local_screen renderiza com fallback." -ForegroundColor Green

Write-Host ""
Write-Host "Rodando flutter analyze..." -ForegroundColor Cyan
flutter analyze