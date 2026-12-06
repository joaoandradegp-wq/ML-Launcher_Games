<h1 align="center">🎮 ML Launcher</h1>

<p align="center">
  O ML Launcher é uma central de jogos clássicos para Windows, desenvolvida em Delphi. Reúne games de diferentes épocas em uma biblioteca visual, com capas, fundos temáticos, introduções sonoras e opções específicas para cada título.
  <br/>
  Além de organizar a coleção, permite instalar os jogos, escolher versões e idiomas quando disponíveis, carregar partidas salvas e iniciar cada game com a configuração adequada.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Status-Em%20desenvolvimento-orange">
  <img src="https://img.shields.io/badge/Plataforma-Windows-blue?logo=windows">
  <img src="https://img.shields.io/badge/Linguagem-Delphi-red">
  <img src="https://img.shields.io/badge/Interface-VCL-orange">
  <img src="https://img.shields.io/badge/Jogos-34-purple">
  <img src="https://img.shields.io/badge/Idioma-PT--BR-green">
</p>

---

## ✨ Funcionalidades

<table>
<tr>
<td width="50%" valign="top">

#### 🎮 BIBLIOTECA DE JOGOS
<ul>
<li>Biblioteca visual com games clássicos de diferentes gêneros</li>
<li>Pesquisa pelo nome para encontrar títulos rapidamente</li>
<li>Capas, ícones e fundos personalizados para os jogos</li>
<li>Alternância entre versões e títulos relacionados</li>
<li>Opções específicas, como idioma ou partida salva, quando disponíveis</li>
</ul><br>

</td>
<td width="50%" valign="top">

#### 📦 INSTALAÇÃO E ATUALIZAÇÃO
<ul>
<li>Instalação dos jogos diretamente pelo launcher</li>
<li>Download dos pacotes de instalação e extração automática</li>
<li>Indicador de progresso durante as etapas de instalação</li>
<li>Verificação da versão instalada para identificar atualizações</li>
<li>Uso de fontes alternativas quando o download principal falha</li>
<li>Organização e limpeza de arquivos temporários</li>
</ul><br>

</td>
</tr>
<tr>
<td width="50%" valign="top">

#### 🖼️ EXPERIÊNCIA VISUAL
<ul>
<li>Interface inspirada em bibliotecas modernas de games</li>
<li>Botão principal que indica se o jogo está pronto para jogar ou precisa ser instalado</li>
<li>Capas e fundos ajustados automaticamente à interface</li>
<li>Cartões para selecionar versões alternativas</li>
<li>Tela de abertura com indicador de carregamento</li>
<li>Áudios de apresentação personalizados por jogo</li>
</ul><br>

</td>
<td width="50%" valign="top">

#### 🚀 INICIALIZAÇÃO DOS JOGOS
<ul>
<li>Suporte a jogos de MS-DOS, aventuras gráficas e títulos Windows</li>
<li>Inicialização preparada para cada game, sem exigir ajustes manuais a cada partida</li>
<li>Configurações próprias para resolução, desempenho e áudio, conforme o jogo</li>
<li>Comandos automáticos de inicialização para facilitar a entrada no game</li>
<li>Carregamento de savegames em títulos compatíveis</li>
<li>Execução dos games sem bloquear a interface do launcher</li>
</ul><br>

</td>
</tr>
<tr>
<td width="50%" valign="top">

#### 📚 EXTRAS E CONTEÚDO
<ul>
<li>Menu de extras para jogos selecionados</li>
<li>Manuais e documentos em PDF</li>
<li>Cartões de referência com imagens interativas</li>
<li>Áreas clicáveis que abrem documentos relacionados</li>
<li>Efeitos sonoros associados aos cartões</li>
</ul><br>

</td>
<td width="50%" valign="top">

#### 🔐 ACESSO E ORGANIZAÇÃO
<ul>
<li>Área de acesso com validação de login</li>
<li>Registro do acesso para facilitar as próximas aberturas</li>
<li>Verificação dos jogos disponíveis para instalação</li>
<li>Possibilidade de manter a coleção em diretório externo ou compartilhado</li>
<li>Indicação do estado da conexão com o diretório de rede</li>
<li>Encerramento de alguns jogos por duplo pressionamento de ESC</li>
</ul><br>

</td>
</tr>
</table>

---

## 🎮 Jogos disponíveis

O catálogo atual reúne os seguintes jogos e experiências:

- **Alone in the Dark** — Alone in the Dark, Alone in the Dark 2, Jack in the Dark e Alone in the Dark 3
- **Atmosfear**
- **Blood** — One Unit: Whole Blood e Cryptic Passage
- **Creature Crunch**
- **The Dig**
- **Full Throttle**
- **Gabriel Knight: Sins of the Fathers**
- **Loom**
- **Sam & Max Hit the Road**
- **Day of the Tentacle** — inclui Maniac Mansion
- **Indiana Jones** — The Last Crusade e Fate of Atlantis
- **Monkey Island** — Monkey Island e Monkey Island 2
- **Timegate**
- **Hell Cab**
- **Twinsen**
- **Phantasmagoria**
- **Time Commando**
- **Sokoban**
- **Carmen Sandiego**
- **Elifoot 2**
- **Home Alone**
- **Necrodome**
- **Street Rod**
- **Prince of Persia**
- **Prince of Persia II**
- **Warcraft II**
- **Constructor**
- **Califórnia Games II**
- **Indianapolis 500**
- **Tunnels of Armageddon**
- **Lakers vs Celtics**
- **Peter Pan - A Story Painting Adventure**
- **Ace Ventura: The CD-ROM Game**
- **Arcade America**

---

## 🚀 Como utilizar

### 1. Preparar os arquivos

O ML Launcher utiliza uma estrutura de diretórios com os arquivos dos jogos e componentes necessários para executá-los. Os motores externos devem estar disponíveis na pasta `BIN`, de acordo com os títulos cadastrados.

Exemplos:
- `BIN\DOSBox.exe`
- `BIN\scummvm.exe`
- Imagens em `BIN\LOGO\`
- Áudios em `BIN\WAV\`

Os diretórios de cada jogo seguem a organização definida no catálogo.

### 2. Configurar o diretório da coleção

Por padrão, o launcher utiliza a pasta onde está o executável. Para indicar outro local, crie o arquivo `MLLauncher.ini` ao lado do executável:

```ini
[Geral]
PastaJogos=D:\Games\
```

O diretório informado deve existir. Se não estiver disponível, o launcher utiliza sua própria pasta como raiz.

### 3. Instalar e jogar

1. Abra `MLLauncher.exe`.
2. Faça o acesso solicitado, quando aplicável.
3. Encontre um game pela lista ou pelo campo de pesquisa.
4. Selecione o jogo e, quando houver, escolha uma versão, idioma ou savegame.
5. Caso o game ainda não esteja instalado ou precise de atualização, utilize o botão **INSTALAR**.
6. Quando estiver pronto, clique em **JOGAR**.

### 4. Utilizar os extras

Em games que oferecem conteúdo complementar, o menu de extras permite abrir manuais em PDF e consultar cartões de referência. Algumas imagens possuem áreas clicáveis que levam a documentos e reproduzem sons associados.

### 5. Encerrar um jogo

Alguns títulos permitem o encerramento pelo launcher ao pressionar `ESC` duas vezes rapidamente. Esse recurso depende do game e de sua configuração.

---

## 🧩 Compatibilidade de execução

O ML Launcher seleciona o mecanismo apropriado para cada título, por exemplo:

| Mecanismo | Utilização |
|---|---|
| DOSBox | Jogos clássicos de MS-DOS |
| ScummVM | Aventuras gráficas compatíveis |
| Execução Windows | Games que iniciam por executável próprio |
| PIXRUN | Inicialização de Creature Crunch |

Essa seleção fica configurada no catálogo, para que a experiência de iniciar cada jogo seja simples e consistente.

---

## 📁 Organização dos arquivos Delphi

| Arquivo | Responsabilidade |
|---|---|
| `Principal.pas` | Tela principal, biblioteca, pesquisa, seleção, instalação e inicialização dos games. |
| `Jogos.pas` | Estrutura de jogos, títulos, opções e conteúdo adicional. |
| `Catalogo.pas` | Cadastro dos jogos, suas versões e configurações específicas. |
| `Motores.pas` | Regras para iniciar os jogos com os mecanismos compatíveis. |
| `Funcoes.pas` | Recursos auxiliares usados pelo launcher. |
| `Imagens.pas` | Carregamento e organização de capas, imagens e ícones. |
| `Cartoes.pas` | Exibição dos cartões de referência e áreas clicáveis. |
| `Instalador.pas` | Download, instalação, atualização e acompanhamento de progresso dos pacotes. |
| `Acesso.pas` | Validação e manutenção das informações de acesso. |
| `Login.pas` | Interface de login. |
| `RegistroWin.pas` | Recursos relacionados ao registro no Windows. |
| `Splash.pas` | Tela de abertura e progresso de carregamento. |
| `Sobre.pas` | Tela de informações sobre o aplicativo. |

---

## 🛠️ Tecnologias

- Delphi / Object Pascal
- VCL (Visual Component Library)
- DOSBox
- ScummVM
- PIXRUN
- Windows API
- Componentes de interface e gerenciamento de imagens do Delphi

---

## 🎯 Objetivo

O ML Launcher foi criado para reunir jogos clássicos em uma experiência organizada e personalizada. A proposta é facilitar a instalação e a inicialização dos títulos, preservar materiais extras e oferecer uma biblioteca visual que valorize cada game.

---

## ⚠️ Observações

<ul>
<li>O launcher foi desenvolvido para Windows utilizando Delphi e VCL.</li>
<li>A execução depende dos arquivos dos jogos e dos mecanismos externos necessários.</li>
<li>Os diretórios dos games e os componentes devem respeitar a organização esperada pelo catálogo.</li>
<li>Os recursos de instalação, acesso e rede dependem da disponibilidade dos serviços e arquivos correspondentes.</li>
<li>Idioma, savegames, extras e encerramento por ESC variam conforme o jogo.</li>
</ul>

---

<p>
  <strong>ML Launcher</strong><br/>
  Classic games. One place. One launcher. 🎮
</p>
