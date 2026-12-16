$ErrorActionPreference="Stop"
[Console]::OutputEncoding=[System.Text.Encoding]::UTF8
$f = ".\lib\screens\administracao\administracao_screen.dart"
Copy-Item $f "$f.bak_nome_final" -Force
$c = Get-Content $f -Raw -Encoding UTF8

$antigo = @'
      if (nomeLocal.isEmpty) continue;

      // Procura o Local pelo nome na lista de locais carregados
      String? localIdFinal;
      for (final l in locais.values) {
        if (_normalizar(l.nome) == _normalizar(nomeLocal)) {
          localIdFinal = l.id;
          break;
        }
      }

      // Se não encontrou pelo nome, tenta pelo ID interno
      if (localIdFinal == null) {
        final idFallback = _idInterno('LOCAL', nomeLocal);
        if (locais.containsKey(idFallback)) {
          localIdFinal = idFallback;
        }
      }

      // Se ainda não encontrou, usa o próprio nome como ID (fallback final)
      if (localIdFinal == null) {
        localIdFinal = nomeLocal; // Usa o nome como ID
      }

      resultado.add(<String, dynamic>{
        'direcao': direcao,
        'leguas': leguas,
        'localId': localIdFinal,
      });
'@

$novo = @'
      if (nomeLocal.isEmpty) continue;

      // Procura o Local pelo nome na lista de locais carregados
      String? localIdFinal;
      for (final l in locais.values) {
        if (_normalizar(l.nome) == _normalizar(nomeLocal)) {
          localIdFinal = l.id;
          break;
        }
      }

      // Se não encontrou pelo nome, tenta pelo ID interno
      if (localIdFinal == null) {
        final idFallback = _idInterno('LOCAL', nomeLocal);
        if (locais.containsKey(idFallback)) {
          localIdFinal = idFallback;
        }
      }

      // Se ainda não encontrou, usa o próprio nome como ID (fallback final)
      if (localIdFinal == null) {
        localIdFinal = nomeLocal; // Usa o nome como ID
      }

      resultado.add(<String, dynamic>{
        'direcao': direcao,
        'leguas': leguas,
        'localId': localIdFinal,
        'nome': nomeLocal, // <--- SALVA O NOME PARA EXIBIR SE O ID FALHAR
      });
'@

if (-not $c.Contains($antigo)) {
    Write-Host "ERRO: Bloco de importacao nao encontrado." -ForegroundColor Red
    exit 1
}

$c = $c.Replace($antigo, $novo)
[System.IO.File]::WriteAllText((Resolve-Path $f), $c, (New-Object System.Text.UTF8Encoding($false)))
Write-Host "OK: Importacao agora salva o nome da conexao." -ForegroundColor Green
dart analyze .\lib\screens\administracao\administracao_screen.dart