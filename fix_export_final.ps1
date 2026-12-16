$ErrorActionPreference="Stop"
[Console]::OutputEncoding=[System.Text.Encoding]::UTF8
$f = ".\lib\screens\administracao\administracao_screen.dart"
Copy-Item $f "$f.bak_export_final" -Force
$c = Get-Content $f -Raw -Encoding UTF8

# 1. Corrigir o mojibake 'LÃ©gua'
$c = $c.Replace('LÃ©gua', 'Légua')

# 2. O texto EXATO que está no seu arquivo hoje (linha 1468)
$antigo = @'
          TextCellValue(l.conexoes
              .map((c) => c is Map
                  ? '${c['localId']} (${c['direcao']}, Légua ${c['leguas']})'
                  : '')
              .join(', '))
'@

$novo = @'
          TextCellValue(l.conexoes
              .map((c) {
                if (c is! Map) return '';
                final idDestino = c['localId']?.toString() ?? '';
                String nomeDestino = c['nome']?.toString() ?? '';
                
                // Busca o nome real do Local na lista
                if (nomeDestino.isEmpty || nomeDestino.startsWith('LOCAL_')) {
                  for (final l2 in locais) {
                    if (l2.id == idDestino) {
                      nomeDestino = l2.nome;
                      break;
                    }
                  }
                }
                
                if (nomeDestino.isEmpty) nomeDestino = idDestino;

                return '$nomeDestino (${c['direcao']}, Légua ${c['leguas']})';
              })
              .join(', '))
'@

if (-not $c.Contains($antigo)) {
    Write-Host "ERRO: Bloco de exportacao nao encontrado." -ForegroundColor Red
    exit 1
}

$c = $c.Replace($antigo, $novo)
[System.IO.File]::WriteAllText((Resolve-Path $f), $c, (New-Object System.Text.UTF8Encoding($false)))
Write-Host "OK: Exportacao de conexoes corrigida." -ForegroundColor Green
dart analyze .\lib\screens\administracao\administracao_screen.dart