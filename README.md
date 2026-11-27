 <h1 align="center">🎮 ML Launcher</h1>

<p align="center">
  O ML Launcher é uma central de jogos clássicos para Windows, desenvolvida em Delphi. Reúne diferentes gerações de games em uma única interface, com capas personalizadas, fundos temáticos, introduções sonoras e múltiplos motores de execução.
  <br/>
  Permite iniciar jogos através de DOSBox, ScummVM, executáveis Windows e PIXRUN, com configurações individuais para cada título.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Status-Em%20desenvolvimento-orange">
  <img src="https://img.shields.io/badge/Plataforma-Windows-blue?logo=windows">
  <img src="https://img.shields.io/badge/Linguagem-Delphi-red">
  <img src="https://img.shields.io/badge/Interface-VCL-orange">
  <img src="https://img.shields.io/badge/Jogos-24-purple">
  <img src="https://img.shields.io/badge/Idioma-PT--BR-green">
</p>

---

## ✨ Funcionalidades

<table>

<tr>
<td width="50%" valign="top">

#### 🎮 BIBLIOTECA DE JOGOS

<ul>
<li>Catálogo com 24 jogos cadastrados</li>
<li>Pesquisa instantânea pelo nome</li>
<li>Ícones e capas personalizados</li>
<li>Fundos individuais para cada jogo</li>
<li>Seleção entre diferentes títulos do mesmo jogo</li>
<li>Alternância de versões através de duplo clique</li>
</ul><br>

</td>
<td width="50%" valign="top">

#### 🚀 MOTORES DE EXECUÇÃO

<ul>
<li>DOSBox para jogos clássicos de MS-DOS</li>
<li>ScummVM para aventuras gráficas</li>
<li>Execução direta de arquivos EXE</li>
<li>Motor específico PIXRUN para Creature Crunch</li>
<li>Parâmetros individuais por título</li>
<li>Geração automática de configurações DOSBox</li>
</ul><br>

</td>
</tr>

<tr>
<td width="50%" valign="top">

#### 🖼️ INTERFACE VISUAL

<ul>
<li>Botão JOGAR personalizado, inspirado na Steam</li>
<li>Capas e fundos com redimensionamento automático</li>
<li>Cartões visuais para títulos alternativos</li>
<li>Suporte a imagens externas</li>
<li>Adaptação da interface a diferentes escalas de DPI</li>
<li>Splash screen com indicador de carregamento</li>
</ul><br>

</td>
<td width="50%" valign="top">

#### ⚙️ CONFIGURAÇÕES DOS JOGOS

<ul>
<li>Configurações individuais para cada título</li>
<li>Ajustes de resolução, CPU, memória e áudio no DOSBox</li>
<li>Seleção de idioma e imagens de CD</li>
<li>Carregamento dinâmico de savegames</li>
<li>Comandos automatizados após iniciar o jogo</li>
<li>Introduções sonoras personalizadas</li>
</ul><br>

</td>
</tr>

<tr>
<td width="50%" valign="top">

#### 📚 EXTRAS E REFERÊNCIAS

<ul>
<li>Menu de extras específico por jogo</li>
<li>Cartões de referência interativos</li>
<li>Áreas clicáveis (Hotspots) sobre imagens</li>
<li>Abertura de documentos PDF</li>
<li>Efeitos sonoros associados aos cartões</li>
<li>Redimensionamento automático das áreas interativas</li>
</ul><br>

</td>
<td width="50%" valign="top">

#### 🛠️ GERENCIAMENTO

<ul>
<li>Execução de jogos sem bloquear a interface</li>
<li>Reprodução de áudio em thread dedicada</li>
<li>Encerramento de processos com duplo ESC</li>
<li>Limpeza de arquivos temporários do DOSBox</li>
<li>Diretório externo para armazenamento dos jogos</li>
<li>Suporte a compartilhamento de rede</li>
</ul><br>

</td>
</tr>

</table>

---

## 🚀 Como utilizar

### 1. Preparar os arquivos

O ML Launcher utiliza uma estrutura de diretórios organizada, com os executáveis dos motores, imagens e arquivos dos jogos.

Os componentes externos devem estar disponíveis na pasta `BIN`, conforme os motores utilizados:

<ul>
<li><b>DOSBox:</b> `BIN\DOSBox.exe`</li>
<li><b>ScummVM:</b> `BIN\scummvm.exe`</li>
<li><b>Imagens:</b> `BIN\LOGO\`</li>
<li><b>Áudios:</b> `BIN\WAV\`</li>
</ul>

Os diretórios dos jogos devem seguir os caminhos definidos no catálogo em `Catalogo.pas`.

### 2. Configurar o diretório dos jogos

Por padrão, o launcher utiliza a pasta onde seu executável está localizado.

Para utilizar outro diretório, crie um arquivo `MLLauncher.ini` ao lado do executável:

```ini
[Geral]
PastaJogos=D:\Games\
```

O diretório informado precisa existir. Caso contrário, o launcher continuará utilizando sua própria pasta como raiz.

### 3. Adicionar as imagens

As imagens podem ser incorporadas ao `ImageCollection` do projeto Delphi ou disponibilizadas externamente.

Para utilizar arquivos externos, coloque-os em:

```text
BIN\LOGO\
```

São aceitos os formatos:

<ul>
<li>PNG</li>
<li>JPG</li>
<li>JPEG</li>
<li>BMP</li>
</ul>

O nome do arquivo, sem extensão, deve corresponder ao identificador utilizado no catálogo.

Exemplo:

```text
BIN\LOGO\
├── ico_prince.png
├── prince_bg.jpg
├── ico_blood.png
├── blood_bg.jpg
├── ico_monkey.png
└── monkey_bg.jpg
```

As imagens incorporadas ao `ImageCollection` têm prioridade. Arquivos externos com nomes já cadastrados não são duplicados.

### 4. Executar o launcher

Com os arquivos preparados, execute:

```text
MLLauncher.exe
```

A tela principal apresentará o catálogo de jogos disponíveis.

<ul>
<li><b>Pesquisar:</b> digite o nome do jogo no campo de busca.</li>
<li><b>Selecionar:</b> clique no jogo desejado na lista lateral.</li>
<li><b>Escolher título:</b> quando houver versões alternativas, selecione o cartão correspondente.</li>
<li><b>Configurar:</b> selecione as opções disponíveis, como idioma ou savegame.</li>
<li><b>Jogar:</b> clique no botão JOGAR para iniciar.</li>
</ul>

### 5. Utilizar os recursos adicionais

Alguns jogos possuem opções complementares no menu de extras.

Dependendo do cadastro, é possível:

<ul>
<li>Abrir manuais e documentos PDF.</li>
<li>Consultar cartões de referência.</li>
<li>Interagir com áreas específicas de uma imagem.</li>
<li>Reproduzir efeitos sonoros associados aos cartões.</li>
</ul>

### 6. Encerrar os jogos

Alguns títulos possuem suporte ao encerramento através de dois pressionamentos rápidos da tecla `ESC`.

O intervalo máximo entre os dois pressionamentos é de 500 ms.

Esse comportamento depende da configuração `FecharComEsc` no título correspondente.

---

## 🎮 Motores de execução

O ML Launcher utiliza uma arquitetura extensível baseada na classe abstrata `TMotor`.

Cada motor implementa sua própria lógica de inicialização, permitindo adicionar novos mecanismos sem modificar a estrutura principal do catálogo.

| Motor | Descrição |
|---|---|
| `TMotorDosBox` | Gera configurações personalizadas e executa jogos através do DOSBox. |
| `TMotorScummVM` | Inicializa aventuras gráficas utilizando o ScummVM. |
| `TMotorExe` | Executa diretamente programas Windows com parâmetros personalizados. |
| `TMotorPixRun` | Inicializa Creature Crunch através do PIXRUN. |

### DOSBox

O motor DOSBox permite modificar parâmetros do arquivo de configuração base e acrescentar comandos ao bloco `[autoexec]`.

Também oferece substituição dinâmica de variáveis:

| Variável | Descrição |
|---|---|
| `{APP}` | Diretório raiz dos jogos. |
| `{ESCOLHA}` | Valor completo da opção selecionada. |
| `{ESCOLHA1}` | Primeiro valor da opção, antes do separador `\|`. |
| `{ESCOLHA2}` | Segundo valor da opção, depois do separador `\|`. |

É possível automatizar sequências de teclas após a inicialização, incluindo comandos como `{ENTER}`, `{ESC}`, `{SPACE}`, `{TAB}` e `{F1}` até `{F12}`, além de intervalos de espera.

---

## 📁 Arquivos

| Arquivo | Descrição |
|---|---|
| `Principal.pas` | Formulário principal, interface, pesquisa, seleção e inicialização dos jogos. |
| `Jogos.pas` | Modelo de dados, catálogo, títulos, opções, extras e Hotspots. |
| `Catalogo.pas` | Cadastro dos jogos e configurações individuais. |
| `Motores.pas` | Implementação dos motores DOSBox, ScummVM, EXE e PIXRUN. |
| `Funcoes.pas` | Funções utilitárias, processos, áudio, imagens e manipulação de teclas. |
| `Imagens.pas` | Carregamento e gerenciamento das imagens e ícones. |
| `Cartoes.pas` | Interface dos cartões de referência e áreas interativas. |
| `Splash.pas` | Tela de abertura e indicador de progresso. |
| `Sobre.pas` | Informações de registro e apresentação da aplicação. |

---

## 🛠️ Tecnologias

<ul>
<li>Delphi / Object Pascal</li>
<li>VCL (Visual Component Library)</li>
<li>DOSBox</li>
<li>ScummVM</li>
<li>Windows API</li>
<li>ShellExecute</li>
<li>TThread (execução assíncrona)</li>
<li>TImageCollection e TVirtualImageList</li>
<li>TIniFile</li>
<li>WinSock / Windows Networking API</li>
</ul>

---

## 🎯 Casos de uso

<ul>
<li>Centralizar uma coleção de jogos clássicos em um único launcher.</li>
<li>Organizar diferentes versões e títulos de uma mesma franquia.</li>
<li>Executar jogos de MS-DOS sem precisar configurar manualmente cada inicialização.</li>
<li>Reunir aventuras gráficas compatíveis com ScummVM.</li>
<li>Preservar manuais, cartões e materiais complementares dos jogos.</li>
<li>Personalizar a experiência visual de uma biblioteca de jogos retrô.</li>
</ul>

---

## ⚠️ Observações

<ul>
<li>O launcher foi desenvolvido para Windows utilizando Delphi e VCL.</li>
<li>Os motores externos precisam estar disponíveis nos caminhos esperados pelo catálogo.</li>
<li>Os arquivos de configuração e os diretórios dos jogos devem respeitar os caminhos definidos em `Catalogo.pas`.</li>
<li>As imagens externas devem ser disponibilizadas em `BIN\LOGO`.</li>
<li>As opções de idioma e savegame dependem da implementação de cada jogo.</li>
<li>O encerramento por duplo ESC só funciona nos títulos que possuem um processo configurado em `FecharComEsc`.</li>
<li>O suporte a compartilhamento de rede depende da disponibilidade do servidor e das credenciais configuradas no ambiente.</li>
</ul>

---

<p>
  <strong>ML Launcher</strong><br/>
  Classic games. One place. One launcher. 🎮
</p>
