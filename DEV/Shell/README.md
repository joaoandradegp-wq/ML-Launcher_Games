# Estrutura.bat / Estrutura.ps1 - mapa das pastas do ML Launcher

Gera um arquivo `estrutura.txt` com a árvore de pastas e arquivos do ML Launcher: quantidade de arquivos e tamanho de cada pasta. Serve para conferir como os jogos estão organizados (por exemplo, para montar os ZIPs de instalação ou mandar a estrutura para análise).

Roda no **Windows** (usa o PowerShell que já vem no sistema; não precisa instalar nada). No Linux, o equivalente rápido é `tree` ou `find`, mas o `criar_zips.py` já cuida de montar os ZIPs por lá.

## Como usar

1. Copie `Estrutura.bat` e `Estrutura.ps1` para a **pasta raiz dos jogos**, a mesma do `MLLauncher.exe` (a que tem `BIN`, `DOS`, `INSTALL`, `ISO` e `POINT`). Os dois arquivos precisam ficar juntos.
2. Dê dois cliques em `Estrutura.bat`.
3. Espere a mensagem *"Pronto! Arquivo gerado"*. Em pasta de rede com ISOs pode demorar um pouco.
4. Abra o `estrutura.txt`, que fica na mesma pasta.

O `.bat` só chama o `.ps1` (com `-ExecutionPolicy Bypass`, para o Windows não bloquear o script).

## O que aparece no `estrutura.txt`

```
Estrutura do ML Launcher
Pasta: \\Server\Deimos\DOS
Gerado em: 05/12/2026 10:37

[DOS\]  (10741 arquivos, 12,97 GB)
    [BIN\]  (127 arquivos, 91,7 MB)
        scumm.ini  [134 B]
        ...
    [DOS\]  (331 arquivos, 20,0 MB)
```

- `[Pasta\]  (N arquivos, tamanho)`: total da pasta **incluindo as subpastas**.
- Abaixo de cada pasta, os arquivos dela com o tamanho entre colchetes, indentados.
- Pastas com mais de 40 arquivos mostram só 40, e a linha `... (+N arquivos)` conta o resto. Os tipos mais úteis aparecem primeiro: `.cue`, `.iso`, `.bin`, `.img`, `.mdf`, `.mds`, `.ccd`, `.conf`, `.ini`, `.exe`, `.bat`, `.zip`, `.rar`, `.7z`.
- O próprio `estrutura.txt` não entra na contagem.

## Ajustes

Edite o `Estrutura.ps1` (bloco `param` no início):

| Ajuste | Como |
|---|---|
| Listar mais (ou menos) arquivos por pasta | Mude `[int]$MaxArquivos = 40` |
| Mapear outra pasta | Rode no PowerShell: `.\Estrutura.ps1 -Raiz "D:\Outra\Pasta"` |
| Mudar os tipos que aparecem primeiro | Edite a lista `$extImportantes` |

O `estrutura.txt` é regravado a cada execução. Para guardar uma versão, renomeie ou copie antes de rodar de novo.

## Observações

- O arquivo é salvo em UTF-8 (com acentos). Se abrir no Bloco de Notas antigo e os acentos saírem estranhos, abra com um editor que leia UTF-8.
- É só leitura: o script não altera nem apaga nada.
- Se o Windows avisar que o script veio da internet ou bloquear, clique com o botão direito em `Estrutura.ps1` > Propriedades > marque *Desbloquear*.

## Arquivos relacionados

`criar_zips.py` e `README_criar_zips.md` (montagem dos ZIPs no Linux), `Guia_ZIPs.md` (conteúdo de cada ZIP) e `zips_relatorio.txt` (relatório da última geração).
