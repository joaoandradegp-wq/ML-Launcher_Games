# criar_zips.py - ZIPs de instalação do ML Launcher

Monta um ZIP por pacote do `instalar.json`, no layout que o instalador do ML Launcher (`Instalador.pas`) espera, deixando os saves de fora.

Usa só o Python 3 que já vem no Linux Mint. Não precisa instalar nada.

## Como rodar

Abra o terminal na **pasta raiz dos jogos** (a que tem `BIN`, `DOS`, `INSTALL`, `ISO` e `POINT`):

```bash
cd /home/phobos/Deimos/DOS/
python3 /caminho/do/criar_zips.py
```

Os ZIPs vão para `/home/phobos/Server/Phobos/Setup/ML Launcher/` (um `<id>.zip` por pacote) e o script grava lá também o `zips_relatorio.txt`.

| Opção | O que faz |
|---|---|
| `--simular` | Só mostra o que faria, sem gravar nada. Rode antes de criar. |
| `--so aitd3,pan` | Cria só esses pacotes. |
| `--listar` | Lista os pacotes e as pastas de cada um. |
| `--raiz /pasta` | Usa outra pasta raiz (padrão: a pasta atual). |
| `--saida /pasta` | Grava os ZIPs em outra pasta. |

Se um ZIP for interrompido, o script não deixa um arquivo pela metade (grava num `.tmp` e só renomeia no final). Para refazer só o que falta, use `--so`.

## O que o script faz

- Monta cada pacote conforme a lista `PACOTES`, no início do `criar_zips.py`.
- Ignora saves: o conteúdo de pastas `SAVE*` e `SAVEGAME` (as pastas entram vazias) e arquivos `.SAV`.
- Ignora lixo de sistema (`Thumbs.db`, `desktop.ini`, `.DS_Store`, `.directory`).
- Guarda sem comprimir o que já é comprimido (`.rbt`, `.vmd`, `.avi`, `.mp3`...). ISO e BIN são comprimidos.
- Avisa se um ZIP passar de 2 GiB e se alguma pasta de origem não existir.

## Como o ZIP é montado (regras do instalador)

A lista `PACOTES` tem a forma `'id': [(pasta de origem, destino dentro do ZIP), ...]`, com a origem a partir da pasta raiz. O instalador decide onde cada item do ZIP vai pelo **nome final** das pastas do jogo (as dos `mount`/`imgmount` do `Catalogo.pas`):

- Destino `''`: o conteúdo da pasta vai **solto** na raiz do ZIP. Só vale para jogos com **uma** pasta principal; o que não casar com nenhuma pasta vai para ela.
- Destino `'NOME'`: o conteúdo vai para uma pasta `NOME` na raiz do ZIP, e o instalador a leva para a pasta do jogo que termina em `NOME`.
- Jogo com várias pastas principais (vários títulos): cada uma vai para uma pasta com o nome final.
- Nomes finais iguais (ex.: `INDARK3` em `INFOGRAM` e `I-MOTION`): inclua a pasta-pai (`'INFOGRAM/INDARK3'` e `'I-MOTION/INDARK3'`). Sem isso o instalador para com erro de ambiguidade.
- Se a pasta principal tiver uma pasta interna com o **mesmo nome do jogo** (ex.: `FEAR\FEAR`, `HELLCAB\HELLCAB`), ponha os arquivos em `WIN/<nome>` (ex.: `('INSTALL/WIN/FEAR', 'WIN/FEAR')`). Se ficar solta na raiz, o instalador acha que é a própria pasta do jogo e perde um nível. **O script não detecta esse caso**: confira à mão.
- Pasta de ISO: o ZIP traz a pasta com o nome final (`ALONE1`, `TIMEGATE`...). Se o nome for igual ao da pasta principal, a pasta de mesmo nome na raiz do ZIP vale para a de ISO.
- O instalador cria as pastas que não existirem.

**Se mudar uma regra no `Instalador.pas`, reveja os pacotes aqui.**

## Acrescentar um jogo novo

1. Veja no `Catalogo.pas` as pastas do jogo: `mount c "{APP}..."` (principal) e `imgmount d ...` (ISO). Em jogos ScummVM/EXE, é a pasta passada ao criar o motor.
2. Acrescente uma linha em `PACOTES`, por exemplo:

   ```python
   'meujogo': [('DOS/MEUJOGO', '')],
   ```

   Com ISO: `'meujogo': [('INSTALL/MEUJOGO', ''), ('ISO/MEUJOGO', 'MEUJOGO')],`
3. Rode `python3 criar_zips.py --simular --so meujogo` e depois sem `--simular`.
4. Cadastre o jogo no `instalar.json` (abaixo).

## Subir os ZIPs e preencher o `instalar.json`

1. Crie um release no GitHub (por exemplo com a tag `jogos`) e anexe os ZIPs.
   Link de cada um: `https://github.com/joaoandradegp-wq/ML-Launcher_Logins/releases/download/jogos/<id>.zip`
2. No `instalar.json`, por jogo: `id` (igual ao do pacote), `versao`, `url` (link oficial) e `backup` (link reserva, pode ficar vazio).
3. Para **atualizar** um jogo: refaça o ZIP, suba de novo e aumente a `versao` no JSON (de `1.0` para `1.1`). O botão do jogo vira ATUALIZAR, que apaga as pastas antigas do jogo e instala de novo.

O `id` do JSON é o do pacote: o id do jogo, ou o `Pacote` do título quando o título tiver (hoje só o Alone in the Dark: `aitd1`, `aitd2`, `aitd3`).

## Avisos importantes

- **Phantasmagoria (`sierra`)** passa de 2 GiB (limite de um arquivo em release do GitHub). Hospede esse ZIP em outro lugar; o `url` aceita qualquer link direto.
- **`TSAV`** (Lakers vs Celtics) pode ser save e hoje é incluído. Se for, troque `ARQUIVOS_SAVE` por `re.compile(r'(\.sav$|^tsav$)', re.IGNORECASE)` e refaça só o `bball`.
- **Constructor:** a pasta principal dele é `INSTALL` inteira. Por segurança o ATUALIZAR nunca apaga `INSTALL`, então nesse jogo a atualização só sobrescreve os arquivos.
- **Pastas protegidas no ATUALIZAR:** o instalador não apaga pastas de primeiro nível (`INSTALL`, `ISO`, `DOS`...) nem pastas usadas por outro pacote.
- **Saves:** o ATUALIZAR apaga as pastas do jogo por inteiro, inclusive saves que estejam dentro delas. A tela pede confirmação antes.
- **Fora dos ZIPs:** `BIN` (confs do DOSBox, `LOGO`, `WAV`) não faz parte de nenhum pacote; precisa ir junto com o programa.
- Quem tiver o link de um release público consegue baixar o ZIP mesmo sem login no programa.

## Arquivos relacionados

`Instalador.pas`, `Principal.pas`, `Jogos.pas`, `Catalogo.pas` (programa), `instalar.json` (no GitHub), `Guia_ZIPs.md` (conteúdo de cada ZIP), `zips_relatorio.txt` (relatório da última geração).
