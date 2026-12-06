# Estrutura.ps1 - lista as pastas e arquivos do ML Launcher em "estrutura.txt".
# Coloque este arquivo (e o Estrutura.bat) na pasta do MLLauncher.exe e rode o Estrutura.bat.
# Para cada pasta mostra: quantidade de arquivos e tamanho total (incluindo subpastas).
# Pastas com muitos arquivos mostram só os primeiros (os ISO/CUE/BIN/CONF/EXE aparecem primeiro).

param(
    [string]$Raiz = $PSScriptRoot,
    [int]$MaxArquivos = 40      # máximo de arquivos listados por pasta
)

$Saida = Join-Path $Raiz 'estrutura.txt'
$extImportantes = @('.cue', '.iso', '.bin', '.img', '.mdf', '.mds', '.ccd', '.conf', '.ini', '.exe', '.bat', '.zip', '.rar', '.7z')

function Tamanho([long]$bytes) {
    if ($bytes -ge 1GB) { return ('{0:N2} GB' -f ($bytes / 1GB)) }
    if ($bytes -ge 1MB) { return ('{0:N1} MB' -f ($bytes / 1MB)) }
    if ($bytes -ge 1KB) { return ('{0:N0} KB' -f ($bytes / 1KB)) }
    return "$bytes B"
}

function Listar([string]$pasta, [int]$nivel, [string]$nomeExibido) {
    $ind = '    ' * $nivel
    $itens = @(Get-ChildItem -LiteralPath $pasta -Force -ErrorAction SilentlyContinue)
    $dirs = @($itens | Where-Object { $_.PSIsContainer } | Sort-Object Name)
    $arqs = @($itens | Where-Object { -not $_.PSIsContainer -and $_.Name -ne 'estrutura.txt' } | Sort-Object Name)

    $bytes = [long]0
    $qtd = 0

    # arquivos desta pasta (os primeiros; ISO/CUE/BIN/CONF/EXE têm prioridade)
    $arqLinhas = New-Object System.Collections.Generic.List[string]
    $mostrar = $arqs
    if ($arqs.Count -gt $MaxArquivos) {
        $imp = @($arqs | Where-Object { $extImportantes -contains $_.Extension.ToLower() })
        $resto = @($arqs | Where-Object { $extImportantes -notcontains $_.Extension.ToLower() })
        $mostrar = @($imp | Select-Object -First $MaxArquivos)
        $falta = $MaxArquivos - $mostrar.Count
        if ($falta -gt 0) { $mostrar = @($mostrar) + @($resto | Select-Object -First $falta) }
        $mostrar = @($mostrar | Sort-Object Name)
    }
    foreach ($a in $mostrar) {
        $arqLinhas.Add(('{0}    {1}  [{2}]' -f $ind, $a.Name, (Tamanho $a.Length)))
    }
    if ($arqs.Count -gt $mostrar.Count) {
        $arqLinhas.Add(('{0}    ... (+{1} arquivos)' -f $ind, ($arqs.Count - $mostrar.Count)))
    }
    foreach ($a in $arqs) { $bytes += [long]$a.Length; $qtd++ }

    # subpastas
    $corpo = New-Object System.Collections.Generic.List[string]
    foreach ($d in $dirs) {
        $r = Listar $d.FullName ($nivel + 1) $d.Name
        foreach ($l in $r.Linhas) { $corpo.Add($l) }
        $bytes += $r.Bytes
        $qtd += $r.Qtd
    }

    $linhas = New-Object System.Collections.Generic.List[string]
    $linhas.Add(('{0}[{1}\]  ({2} arquivos, {3})' -f $ind, $nomeExibido, $qtd, (Tamanho $bytes)))
    foreach ($l in $arqLinhas) { $linhas.Add($l) }
    foreach ($l in $corpo) { $linhas.Add($l) }

    return @{ Linhas = $linhas; Bytes = $bytes; Qtd = $qtd }
}

Write-Host "Lendo $Raiz ... (em pasta de rede com ISOs pode demorar um pouco)"
$r = Listar $Raiz 0 (Split-Path $Raiz -Leaf)

$cab = @(
    'Estrutura do ML Launcher',
    "Pasta: $Raiz",
    ('Gerado em: ' + (Get-Date -Format 'dd/MM/yyyy HH:mm')),
    ''
)
($cab + $r.Linhas) | Set-Content -LiteralPath $Saida -Encoding UTF8

Write-Host ''
Write-Host "Pronto! Arquivo gerado: $Saida"
