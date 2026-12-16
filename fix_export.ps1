$ErrorActionPreference="Stop"
[Console]::OutputEncoding=[System.Text.Encoding]::UTF8
$f = ".\lib\screens\administracao\administracao_screen.dart"
Copy-Item $f "$f.bak_export_nome" -Force
$c = Get-Content $f -Raw -Encoding UTF8

$antigoExport = @'
          TextCellValue(l.conexoes
              .map((c) {
                if (c is! Map) return '';
                // O ID é o nome. Se a conexão tem nome, usa. Senão, tenta o ID (que pode ser o nome).
                final nomeDestino = c['nome']?.toString() ?? c['localId']?.toString() ?? '';
                return '$nomeDestino (${c['direcao']}, Légua ${c['leguas']})';
              })
              .join(', '))
'@

$novoExport = @'
          TextCellValue(l.conexoes
              .map((c) {
                if (c is! Map) return '';
                final idDestino = c['localId']?.toString() ?? '';
                String nomeDestino = c['nome']?.toString() ?? '';
                
                // Se o nome estiver vazio ou for igual ao ID (formato antigo), busca o nome real na lista de locais
                if (nomeDestino.isEmpty || nomeDestino.startsWith('LOCAL_')) {
                  for (final l2 in locais) {
                    if (l2.id == idDestino) {
                      nomeDestino = l2.nome;
                      break;
                    }
                  }
                }
                
                // Se ainda estiver vazio, usa o próprio ID como fallback
                if (nomeDestino.isEmpty) nomeDestino = idDestino;

                return '$nomeDestino (${c['direcao']}, Légua ${c['leguas']})';
              })
              .join(', '))
'@

if (-not $c.Contains($antigoExport)) {
    Write-Host "ERRO: Bloco de exportacao nao encontrado." -ForegroundColor Red
    exit 1
}

$c = $c.Replace($antigoExport, $novoExport)
[System.IO.File]::WriteAllText((Resolve-Path $f), $c, (New-Object System.Text.UTF8Encoding($false)))
Write-Host "OK: Exportacao de conexoes corrigida para buscar o nome real." -ForegroundColor Green
dart analyze .\lib\screens\administracao\administracao_screen.dart