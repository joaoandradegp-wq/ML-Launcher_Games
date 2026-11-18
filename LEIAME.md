# ML Launcher — todos os launchers em um projeto só (Delphi 13)

Substitui os 17 launchers separados (AITD, ATMOS, BLOOD, CRUNCH, DIG, DOTT, FULL, GATE, HELL,
INDIANA, KNIGHT, LOOM, MONKEY, ODY, SAMNMAX, SIERRA, TIME) por **um programa**: lista de jogos à
esquerda, "palco" com capa/fundo à direita e o botão JOGAR.

## Como abrir
1. Delphi 13 → *Arquivo > Abrir Projeto* → `MLLauncher.dpr` (o IDE cria o .dproj sozinho).
2. F9. Sem componentes de terceiros (nada de RxLib / abf / GIFCtrl).
3. Para jogar de verdade, o .exe precisa estar na pasta dos jogos (onde ficam `BIN`, `LUCAS`, `ISO`,
   `WIN`...). Durante o desenvolvimento, copie `MLLauncher.ini.exemplo` para `Win32\Debug\MLLauncher.ini`
   e aponte `PastaJogos=` para a pasta dos jogos.

## Estrutura
| Unit | Papel |
|---|---|
| `Catalogo.pas` | **O arquivo que você edita para adicionar jogo.** Um bloco por jogo. |
| `Motores.pas` | Como iniciar: `TMotorScummVM`, `TMotorDosBox`, `TMotorExe`, `TMotorPixRun`. |
| `Jogos.pas` | Modelo (jogo, título, opções). Sem tela. |
| `Imagens.pas/.dfm` | `TImageCollection` + `TVirtualImageList`. Imagens sempre **por nome**. |
| `Principal.pas/.dfm` | Tela única. |
| `Sobre.pas/.dfm` | Janela Registro (lê `Registro.txt`). |
| `Funcoes.pas` | Pastas, desenho, wav, ShellExecute. |

## Adicionar um jogo
ScummVM:
```pascal
J := Cat.Novo('meujogo', 'Nome na lista', 'ico_meujogo');
FundoLucas(J);  J.Voz := 'BIN\meujogo_voice.wav';
T := J.NovoTitulo('meujogo', 'INICIAR');
T.Capa := 'meujogo_logo';
T.Motor := TMotorScummVM.Create('LUCAS\MEUJOGO', 'idscummvm');
```
DOSBox: `TMotorDosBox.Create(modelo, conf).Ajuste('chave','valor')...Linhas([...autoexec...])`
(`{APP}` = pasta dos jogos, `{ESCOLHA}` = opção do combo). Veja Atmosfear/Hell Cab como exemplo.
Tipo novo de jogo: crie uma classe derivada de `TMotor` em `Motores.pas`.

Imagens: coloque `ico_meujogo.png`, `meujogo_logo.png` em `Imagens\` — o nome do arquivo (sem
extensão) é o nome da imagem. Sem recompilar nem mexer no DFM.

## Imagens no ImageCollection (modus operandi do DOS Game Launcher)
O `Imagens.dfm` sai com o `ImageCollection` **vazio** e a unit carrega a pasta `Imagens\` na
inicialização. Para embutir no DFM: clique direito em `Colecao` → editor → *Adicionar pasta* →
`Imagens\` (nome = nome do arquivo). Itens já embutidos não são duplicados.
Convenção: `ico_<jogo>` (ícone da lista), `<jogo>_logo`/`_1`/`_2` (capas), `<jogo>_bg` (fundo).

## O que mudou em relação aos originais
* Voz toca em thread separada: a tela não congela. O botão volta após `EsperaDepois`.
* Selecionar jogo/título é livre; o 1º título já vem selecionado.
* Duplo clique: AITD 2 ⇄ Jack in the Dark (na capa) e Blood ⇄ Cryptic Passage (na imagem).
* AITD 3: a janela de bandeiras virou combo "Idioma do áudio".
* Crunch: o combo "Carregar:" lista os .gam de `Class6\Crunch`.
* Atmosfear: voz sorteada `AT_*.wav`; menu Extras abre manual e pasta de cartões.
* DOSBox: o .conf é gerado a cada execução e apagado ao fechar (como antes).

## Não portado (decisão consciente)
* Atmosfear: GIF animado (usei o 1º frame), botão VOZ secreto (10 cliques) e janela de cartões.
* "Fechar o launcher quando o jogo termina" (Timer dos DOSBox): numa plataforma única você
  provavelmente quer continuar nela.
* **"Registro do Comprador"**: os dados pessoais dos compradores (nome, CPF, telefone) que estavam
  nos Unit2/Unit3 NÃO foram copiados. Agora a janela lê `Registro.txt` (veja `Registro.txt.exemplo`).

## Aviso
Escrito sem acesso ao Delphi para compilar. Se aparecer erro de compilação, me mande a mensagem
com a linha.
