unit Catalogo;

{ ============================================================================
  CATÁLOGO DE JOGOS  -  ESTE É O ARQUIVO QUE VOCÊ EDITA PARA ADICIONAR UM JOGO.

  Receita rápida (jogo ScummVM, o caso mais comum):

    J := Cat.Novo('meujogo', 'Nome na lista', 'ico_meujogo');
    J.Fundo := 'bg_lucas';  J.ModoFundo := miCentralizar;
    J.Voz := 'BIN\WAV\meujogo_voice.wav';
    T := J.NovoTitulo('meujogo', 'JOGAR');
    T.Capa := 'meujogo_logo';
    T.Motor := TMotorScummVM.Create('LUCAS\MEUJOGO', 'idscummvm');

  As imagens (ico_meujogo, meujogo_logo...) são os NOMES de itens do ImageCollection.
  Basta colocar meujogo_logo.png na pasta BIN\LOGO\ (ou adicionar no ImageCollection do
  Imagens.dfm) que ela é encontrada pelo nome do arquivo, sem extensão.
  ============================================================================ }

interface

uses
Jogos;

procedure RegistrarJogos(Cat: TCatalogo);

implementation

uses
  System.SysUtils, System.Types, System.UITypes, System.Generics.Collections,
  Winapi.Windows, Vcl.Graphics, Funcoes, Motores, ShellAPI;

const
  {ATMOSFEAR e HELLCAB}
  LINHAS_WIN95: array[0..9] of string = (
    'c:\windows\smartdrv.exe',
    'cls',
    'SET PATH=%PATH%;C:\WINDOWS;',
    'SET TEMP=C:\WINDOWS\TEMP',
    'lh devlod C:\SB16\DRV\CSP.SYS /UNIT=0 /BLASTER=A:220',
    'lh devlod C:\SB16\DRV\CTMMSYS.SYS',
    'SET SOUND=C:\SB16',
    'SET BLASTER=A220 I7 D1 H5 P330 T6',
    'SET MIDI=SYNTH:1 MAP:E',
    'C:\SB16\MIXERSET /P /Q');

const
CONF_PADRAO = 'BIN\dosbox-0.74.conf';

procedure FundoLucas(J: TJogo);
begin
J.Fundo := 'bg_lucas';
J.ModoFundo := miLadrilhar;
J.CorFundo := clBtnFace;
end;

{ Título ScummVM com um logo único (DIG, Full Throttle, Loom...). }
procedure JogoScummVMSimples(Cat: TCatalogo; const Id, Nome, Logo, Voz, Pasta,
  IdScummVM: string; EsperaAntes: Integer);
var
J:TJogo;
T:TTitulo;
begin
J := Cat.Novo(Id, Nome, 'ico_' + Id);

   if id = 'ft' then
   begin
   J.Fundo := 'ft_bg';
   J.ModoFundo := miLadrilhar;
   end
   else
   FundoLucas(J);

J.Voz := Voz;

T := J.NovoTitulo(Id, 'JOGAR');  {BOTÃO JOGAR - 01/16}
T.Capa := Logo;
T.EsperaAntes := EsperaAntes;
T.Motor := TMotorScummVM.Create(Pasta, IdScummVM);

   if (Id = 'ft') then
   T.CapaEscala := 1.2;

   if (Id = 'dig')  then
   T.CapaEscala := 0.3;

   if (Id = 'loom')  then
   T.CapaEscala := 0.8;

end;

{ Ajustes de áudio/CPU usados por Twinsen e Time Commando. }
function DosBoxAudio22k(Motor: TMotorDosBox): TMotorDosBox;
begin
  Result := Motor
    .Ajuste('fullscreen'    ,'true' )
    .Ajuste('memsize'       ,'30'   )
    .Ajuste('core'          ,'auto' )
    .Ajuste('cycleup'       ,'5000' )
    .Ajuste('cycledown'     ,'5000' )
    .Ajuste('rate'          ,'22050')
    .Ajuste('blocksize'     ,'2048' )
    .Ajuste('prebuffer'     ,'10'   )
    .Ajuste('oplrate'       ,'22050')
    .Ajuste('pcrate'        ,'22050')
    .Ajuste('tandyrate'     ,'22050')
    .Ajuste('buttonwrap'    ,'true' )
    .Ajuste('keyboardlayout','none' );
end;

function ListarSavegamesCrunch(Pasta: string): TArray<TEscolha>;
var
Arqs: TStringDynArray;
i: Integer;
begin
Arqs := ListarArquivos(Pasta + 'INSTALL\CLASS6\Crunch', '*.gam');
TArray.Sort<string>(Arqs);
SetLength(Result, Length(Arqs) + 1);
Result[0] := TEscolha.Criar('NOVO JOGO', '');

  for i := 0 to High(Arqs) do
  Result[i + 1] := TEscolha.Criar(ChangeFileExt(ExtractFileName(Arqs[i]), ''), Arqs[i]);

end;

procedure RegistrarJogos(Cat: TCatalogo);
var
J:TJogo;
T,Jack,Cryptic:TTitulo;
begin

  {ALONE IN THE DARK}
  J := Cat.Novo('aitd', 'Alone in the Dark', 'ico_aitd');
  J.Voz := 'BIN\WAV\alone_voice.wav'; {PASTA WAV - 01/22}
  J.Fundo := 'alone_bg';
  J.ModoFundo := miEsticar;
  //------------------------------------------------------------
  T := J.NovoTitulo('aitd1', 'ALONE IN THE DARK');
  T.Capa := 'aitd_1';
  T.Motor := TMotorDosBox.Create(CONF_PADRAO, 'aitd1_dosbox.conf')
    .Ajuste('fullscreen'    ,'true')
    .Ajuste('fullresolution','desktop')
    .Ajuste('aspect'        ,'false')
    .Ajuste('core'          ,'dynamic')
    .Ajuste('cputype'       ,'pentium_slow')
    .Ajuste('cycles'        ,'12000')
    .Linhas(['@ECHO OFF',
             'mount c "{APP}INSTALL\INFOGRAM\INDARK"',
             'imgmount d "{APP}ISO\ALONE1\ALONECD.cue" -t cdrom',
             'c:', 'cls', 'INDARK.exe', 'Exit.']);
  //------------------------------------------------------------
  T := J.NovoTitulo('aitd2', 'ALONE IN THE DARK 2');
  T.Capa := 'aitd_2';
  T.Motor := TMotorDosBox.Create(CONF_PADRAO, 'aitd2_dosbox.conf')
    .Ajuste('fullscreen'    ,'true')
    .Ajuste('fullresolution','desktop')
    .Ajuste('aspect'        ,'false')
    .Ajuste('core'          ,'dynamic')
    .Ajuste('cputype'       ,'486_slow')
    .Ajuste('cycles'        ,'19000')
    .Linhas(['@ECHO OFF',
             'mount c "{APP}INSTALL\INFOGRAM\INDARK2"',
             'imgmount d "{APP}ISO\ALONE2\AITD2.cue" -t cdrom',
             'c:', 'cls', 'AITD2.exe', 'Exit.']);
  //------------------------------------------------------------
  Jack := J.NovoTitulo('jack', 'JACK IN THE DARK');
  Jack.Capa := 'aitd_jack';
  Jack.Oculto := True;
  Jack.Motor := TMotorDosBox.Create(CONF_PADRAO, 'aitd2b_dosbox.conf')
    .Ajuste('fullscreen'    ,'true')
    .Ajuste('fullresolution','desktop')
    .Ajuste('aspect'        ,'false')
    .Ajuste('core'          ,'dynamic')
    .Ajuste('cputype'       ,'486_slow')
    .Linhas(['@ECHO OFF',
             'mount c "{APP}INSTALL\INFOGRAM\INDARK2\JACKDARK"',
             'imgmount d "{APP}ISO\ALONE2\AITD2.cue" -t cdrom',
             'c:', 'cls', 'indark2.exe 16 1', 'Exit.']);
  J.Titulos[1].Alternativo := Jack;
  Jack.Alternativo := J.Titulos[1];
  //------------------------------------------------------------
  T := J.NovoTitulo('aitd3', 'ALONE IN THE DARK 3');
  T.Capa := 'aitd_3';
  T.OpcaoRotulo := 'Áudio:';
  {ESCOLHA DUPLA - 02/03}
  T.Opcoes := [TEscolha.Criar('Português (Brasil)', 'INSTALL\INFOGRAM\INDARK3|ISO\ALONE3\AITD3.cue'),
               TEscolha.Criar('English'           , 'INSTALL\I-MOTION\INDARK3|ISO\ALONE3_ENG\AITD3.cue')];
  T.Motor := TMotorDosBox.Create(CONF_PADRAO, 'aitd3_dosbox.conf')
    .Ajuste('fullscreen'    ,'true')
    .Ajuste('fullresolution','desktop')
    .Ajuste('aspect'        ,'false')
    .Ajuste('core'          ,'dynamic')
    .Ajuste('cputype'       ,'486_slow')
    .Ajuste('cycles'        ,'26000')
    {ESCOLHA DUPLA - 03/03}
    .Linhas(['@ECHO OFF',
             'mount c "{APP}{ESCOLHA1}"',
             'imgmount d "{APP}{ESCOLHA2}" -t cdrom',
             'c:', 'cls', 'AITD3.exe', 'Exit.']);
  //------------------------------------------------------------

  {ATMOSFEAR}
  J := Cat.Novo('atmos', 'Atmosfear', 'ico_atmos');
  J.Fundo := 'atmos_bg';
  J.ModoFundo := miLadrilhar;
  J.AdicionarExtra('Manual (PDF)', 'ISO\ATMOSFEAR\CARDS\00.pdf');
  J.TelaImagem := 'atmos_cards';
  J.TelaSomErro := 'ISO\ATMOSFEAR\INSTALL\AT_0472C.wav';
  J.AdicionarHotspot(  8,   8, 201, 233, 'ISO\ATMOSFEAR\CARDS\01.pdf', 'ISO\ATMOSFEAR\INSTALL\BJUJU2.wav');
  J.AdicionarHotspot(224,   8, 417, 233, 'ISO\ATMOSFEAR\CARDS\02.pdf', 'ISO\ATMOSFEAR\INSTALL\BATS.wav');
  J.AdicionarHotspot(440,   8, 633, 233, 'ISO\ATMOSFEAR\CARDS\03.pdf', 'ISO\ATMOSFEAR\INSTALL\WITCH.wav');
  J.AdicionarHotspot(  8, 248, 201, 473, 'ISO\ATMOSFEAR\CARDS\04.pdf', 'ISO\ATMOSFEAR\INSTALL\EGYPT.wav');
  J.AdicionarHotspot(224, 248, 417, 473, 'ISO\ATMOSFEAR\CARDS\05.pdf', 'ISO\ATMOSFEAR\INSTALL\HELEN.wav');
  J.AdicionarHotspot(440, 248, 633, 473, 'ISO\ATMOSFEAR\CARDS\06.pdf', 'ISO\ATMOSFEAR\INSTALL\HOWL.wav');
  //------------------------------------------------------------
  T := J.NovoTitulo('atmos', 'JOGAR');  {BOTÃO JOGAR - 02/16}
  T.Capa := 'atmos_logo';
  {ESC DUPLO - 02/09}
  T.FecharComEsc := 'DOSBox.exe';
  //------------------------------------------------------------
  T.VozFn := function(Pasta: string): string
    begin
      Result := WavAleatorio(Pasta + 'ISO\ATMOSFEAR\', 'AT_', 110 * 1024);
    end;
  T.Motor := TMotorDosBox.Create(CONF_PADRAO, 'fear_dosbox.conf')
    .Ajuste('fullscreen'    ,'true')
    .Ajuste('fullresolution','original')
    .Ajuste('memsize'       ,'32')
    .Ajuste('aspect'        ,'false')
    .Ajuste('scaler'        ,'normal2x')
    .Ajuste('core'          ,'auto')
    .Ajuste('cputype'       ,'auto')
    .Ajuste('cycles'        ,'max')
    .Ajuste('cycleup'       ,'1000')
    .Ajuste('cycledown'     ,'1000')
    .Linhas(['@ECHO OFF',
             'mount c "{APP}INSTALL\WIN\FEAR" -freesize 5000',
             'mount d "{APP}ISO\ATMOSFEAR"',
             'c:'])
    .Linhas(LINHAS_WIN95)
    .Linhas(['win c:\runexit\runexit C:\FEAR\ATMOS.EXE', 'Exit.']);
  //------------------------------------------------------------

  {BLOOD}
  J := Cat.Novo('blood', 'Blood', 'ico_blood');
  J.CorFundo := clBlack;
  J.Voz := 'BIN\WAV\blood_voice.wav'; {PASTA WAV - 02/22}
  J.Dica := 'Dê dois cliques na imagem para alternar entre Blood e Cryptic Passage.';
  //------------------------------------------------------------
  T := J.NovoTitulo('blood', 'ONE UNIT: WHOLE BLOOD');
  T.Fundo := 'blood_1';
  T.Motor := TMotorDosBox.Create(CONF_PADRAO, 'blood_dosbox.conf')
    .Ajuste('fullscreen', 'true')
    .Ajuste('fullresolution', 'desktop')
    .Argumentos(' -noconsole -c "exit"', SW_SHOW)
    .Linhas(['@ECHO OFF',
             'mount c "{APP}INSTALL\BLOOD"',
             'c:',
             'imgmount D {APP}INSTALL\BLOOD\game.ins -t iso',
             'cls', 'BLOOD.exe', 'Exit.']);
  //------------------------------------------------------------
  Cryptic := J.NovoTitulo('cryptic', 'CRYPTIC PASSAGE');
  Cryptic.Fundo := 'blood_cryptic';
  Cryptic.Oculto := True;
  Cryptic.Motor := TMotorDosBox.Create(CONF_PADRAO, 'cryptic_dosbox.conf')
    .Ajuste('fullscreen', 'true')
    .Ajuste('fullresolution', 'desktop')
    .Argumentos(' -noconsole -c "exit"', SW_SHOW)
    .Linhas(['@ECHO OFF',
             'mount c "{APP}INSTALL\BLOOD"',
             'c:',
             'imgmount D {APP}INSTALL\BLOOD\game.ins -t iso',
             'cls', 'CRYPTIC.exe', 'Exit.']);
  J.Titulos[0].Alternativo := Cryptic;
  Cryptic.Alternativo := J.Titulos[0];
  //------------------------------------------------------------

  {CREATURE CRUNCH}
  J := Cat.Novo('crunch', 'Creature Crunch', 'ico_crunch');
  J.Fundo := 'crunch_bg';
  J.CorFundo := TColor(RGB(73, 35, 95));
  J.Voz := 'BIN\WAV\crunch_voice.wav'; {PASTA WAV - 03/22}
  //------------------------------------------------------------
  T := J.NovoTitulo('crunch', 'JOGAR');  {BOTÃO JOGAR - 03/16}
  T.OpcaoRotulo := 'Carregar:';
  {ESC DUPLO - 04/09}
  T.FecharComEsc := 'PIXRUN.exe';
  T.CarregarOpcoes := ListarSavegamesCrunch;
  T.Motor := TMotorPixRun.Create('ISO\ISO\PIXCEL\PIXRUN.exe', 'Crunch', 'ISO\ISO');
  //------------------------------------------------------------

  {THE DIG}
  JogoScummVMSimples(Cat, 'dig', 'The Dig', 'dig_logo', 'BIN\WAV\lucas_voice.wav', {PASTA WAV - 04/22}
    'POINT\DIG', 'dig', 0);
  //------------------------------------------------------------

  {MANIAC MANSION / DOTT}
  J := Cat.Novo('dott', 'Day of the Tentacle', 'ico_dott');
  FundoLucas(J);
  //------------------------------------------------------------
  T := J.NovoTitulo('maniac', 'MANIAC MANSION');
  T.Capa := 'dott_maniac';
  T.CapaEscala := 1.3;
  T.Voz := 'BIN\WAV\mmd_voice.wav'; {PASTA WAV - 05/22}
  T.Motor := TMotorExe.Create('POINT\MMD\Maniac.exe', 'LUCAS\MMD');
  //------------------------------------------------------------
  T := J.NovoTitulo('tentacle', 'DAY OF THE TENTACLE');
  T.Capa := 'dott_tentacle';
  T.CapaEscala := 1.3;
  T.Voz := 'BIN\WAV\tentacle_voice.wav'; {PASTA WAV - 06/22}
  T.Motor := TMotorScummVM.Create('POINT\DOTT\tentacle', 'tentacle');
  //------------------------------------------------------------

  {FULL THROTTLE}
  JogoScummVMSimples(Cat, 'ft', 'Full Throttle', 'ft_logo', 'BIN\WAV\ft_voice.wav', {PASTA WAV - 07/22}
    'POINT\FT\ft', 'ft', 0);
  //------------------------------------------------------------

  {TIMEGATE}
  J := Cat.Novo('gate', 'Timegate', 'ico_gate');
  J.Fundo := 'gate_bg';
  J.ModoFundo := miEsticar;
  J.CorFundo := TColor(RGB(49, 8, 10));
  J.Voz := 'BIN\WAV\timegate_voice.wav'; {PASTA WAV - 08/22}
  //------------------------------------------------------------
  T := J.NovoTitulo('gate', 'JOGAR');  {BOTÃO JOGAR - 04/16}
  T.Motor := TMotorDosBox.Create(CONF_PADRAO, 'timegate_dosbox.conf')
    .Ajuste('fullscreen', 'true')
    .Ajuste('fullresolution', 'desktop')
    .Ajuste('memsize', '16')
    .Ajuste('aspect', 'false')
    .Ajuste('core', 'auto')
    .Ajuste('cycles', 'auto')
    .Ajuste('cycleup', '1000')
    .Ajuste('cycledown', '500')
    .Ajuste('gus', 'true')
    .Linhas(['@ECHO OFF',
             'mount c "{APP}INSTALL\INFOGRAM\TIMEGATE"',
             'imgmount d "{APP}ISO\TIMEGATE\TIMEGATE.ISO" -t iso',
             'c:', 'cls', 'TIMEGATE.exe', 'Exit.']);
  //------------------------------------------------------------

  {HELL CAB}
  J := Cat.Novo('hell', 'Hell Cab', 'ico_hell');
  J.Fundo := 'hell_bg';
  J.CorFundo := TColor(RGB(255, 190, 0));
  J.Voz := 'BIN\WAV\hell_voice.wav'; {PASTA WAV - 09/22}
  //------------------------------------------------------------
  T := J.NovoTitulo('hell', 'JOGAR');  {BOTÃO JOGAR - 05/16}
  {ESC DUPLO - 03/09}
  T.FecharComEsc := 'DOSBox.exe';
  T.Motor := TMotorDosBox.Create(CONF_PADRAO, 'hell_dosbox.conf')
    .Ajuste('fullscreen'    ,'true')
    .Ajuste('fullresolution','original')
    .Ajuste('output'        ,'ddraw')
    .Ajuste('memsize'       ,'32')
    .Ajuste('aspect'        ,'false')
    .Ajuste('scaler'        ,'normal2x')
    .Ajuste('core'          ,'auto')
    .Ajuste('cputype'       ,'auto')
    .Ajuste('cycles'        ,'max')
    .Ajuste('cycleup'       ,'1000')
    .Ajuste('cycledown'     ,'1000')
    .Linhas(['@ECHO OFF',
             'mount c "{APP}INSTALL\WIN\HELLCAB" -freesize 5000',
             'imgmount d "{APP}ISO\HELLCAB\HELLCAB.iso" -t iso',
             'c:'])
    .Linhas(LINHAS_WIN95)
    .Linhas(['win c:\runexit\runexit C:\HELLCAB\HELLCAB.EXE', 'Exit.']);
  //------------------------------------------------------------

  {INDIANA JONES}
  J := Cat.Novo('indy', 'Indiana Jones', 'ico_indy');
  FundoLucas(J);
  J.Voz := 'BIN\WAV\indiana_voice.wav'; {PASTA WAV - 10/22}
  //------------------------------------------------------------
  T := J.NovoTitulo('indy3', 'LAST CRUSADE');
  T.Capa := 'indy_1';
  T.CapaEscala := 1.5;
  T.Motor := TMotorScummVM.Create('POINT\CRUSADE', 'indy3');
  //------------------------------------------------------------
  T := J.NovoTitulo('atlantis', 'FATE OF ATLANTIS');
  T.Capa := 'indy_2';
  T.CapaEscala := 1.5;
  T.Motor := TMotorScummVM.Create('POINT\ATLANTIS', 'atlantis');
  //------------------------------------------------------------

  {GABRIEL KNIGHT}
  JogoScummVMSimples(Cat, 'knight', 'Gabriel Knight: Sins of the Fathers', 'gk_logo',
    'BIN\WAV\gk_voice.wav', 'POINT\GK', 'gk1-cd-win', 0); {PASTA WAV - 11/22}
  //------------------------------------------------------------

  {LOOM}
  JogoScummVMSimples(Cat, 'loom', 'Loom', 'loom_logo', 'BIN\WAV\loom_voice.wav', {PASTA WAV - 12/22}
    'POINT\LOOM', 'loom', 0);
  //------------------------------------------------------------

  {MONKEY ISLAND}
  J := Cat.Novo('monkey', 'Monkey Island', 'ico_monkey');
  FundoLucas(J);
  J.Voz := 'BIN\WAV\monkey_voice.wav'; {PASTA WAV - 13/22}
  //------------------------------------------------------------
  T := J.NovoTitulo('monkey1', 'MONKEY ISLAND');
  T.Capa := 'monkey_1';
  T.CapaEscala := 1.5;
  T.Motor := TMotorScummVM.Create('POINT\MONKEY', 'monkey');
  //------------------------------------------------------------
  T := J.NovoTitulo('monkey2', 'MONKEY ISLAND 2');
  T.Capa := 'monkey_2';
  T.CapaEscala := 1.5;
  T.Motor := TMotorScummVM.Create('POINT\MONKEY2', 'monkey2');
  //------------------------------------------------------------

  {TWINSEN'S ODYSSEY}
  J := Cat.Novo('ody', 'Twinsen''s Odyssey', 'ico_ody');
  J.Fundo := 'ody_bg';
  J.ModoFundo := miEsticar;
  J.CorFundo := clBlack;
  J.Voz := 'BIN\WAV\to_voice.wav'; {PASTA WAV - 14/22}
  T := J.NovoTitulo('ody', 'JOGAR');  {BOTÃO JOGAR - 06/16}
  T.Capa := 'ody_logo';
  T.CapaEscala := 0.3;
  T.Motor := DosBoxAudio22k(TMotorDosBox.Create(CONF_PADRAO, 'twinsen_dosbox.conf'))
    .Linhas(['@ECHO OFF',
             'mount c "{APP}INSTALL\TWINSEN"',
             'imgmount d "{APP}ISO\TWINSEN\TWINSEN.CUE" -t iso',
             'c:', 'cls', 'TWINSEN.exe', 'Exit.']);
  //------------------------------------------------------------

  {SAM & MAX}
  JogoScummVMSimples(Cat, 'samnmax', 'Sam & Max Hit the Road', 'samnmax_logo',
    'BIN\WAV\samnmax_voice.wav', 'POINT\SAMNMAX', 'samnmax', 0); {PASTA WAV - 15/22}
  //------------------------------------------------------------

  {PHANTASMAGORIA}
  J := Cat.Novo('sierra', 'Phantasmagoria', 'ico_sierra');
  J.Fundo := 'sierra_bg';
  J.ModoFundo := miEsticar;
  J.CorFundo := TColor(RGB(0, 0, 0));
  J.Voz := 'BIN\WAV\sierra_voice.wav'; {PASTA WAV - 16/22}
  T := J.NovoTitulo('sierra', 'JOGAR');  {BOTÃO JOGAR - 07/16}
  T.Motor := TMotorDosBox.Create(CONF_PADRAO, 'sierra_dosbox.conf')
    .Ajuste('fullscreen', 'true')
    .Ajuste('fullresolution', 'original')
    .Ajuste('output', 'overlay')
    .Ajuste('machine', 'svga_s3')
    .Ajuste('memsize', '8')
    .Ajuste('aspect', 'false')
    .Ajuste('scaler', 'normal2x')
    .Ajuste('core', 'auto')
    .Ajuste('cycles', 'max')
    .Ajuste('rate', '22050')
    .Ajuste('blocksize', '2048')
    .Ajuste('prebuffer', '10')
    .Ajuste('sbtype', 'sb1')
    .Ajuste('oplrate', '22050')
    .Ajuste('pcrate', '22050')
    .Ajuste('tandyrate', '22050')
    .Ajuste('keyboardlayout', 'none')
    .Argumentos(' -noconsole -c "exit"', SW_SHOW)
    .Linhas(['mount c "{APP}INSTALL\SIERRA\Phantasmagoria\"', 'c:', 'sierra resource.cfg', 'cls']);
  //------------------------------------------------------------

  {TIME COMMANDO}
  J := Cat.Novo('time', 'Time Commando', 'ico_time');
  J.Fundo := 'time_bg';
  J.ModoFundo := miEsticar;
  J.CorFundo := TColor(RGB(0, 0, 0));
  J.Voz := 'BIN\WAV\time_voice.wav'; {PASTA WAV - 17/22}
  T := J.NovoTitulo('time', 'JOGAR');  {BOTÃO JOGAR - 08/16}
  T.Capa := 'time_logo';
  T.Motor := DosBoxAudio22k(TMotorDosBox.Create(CONF_PADRAO, 'timecomm_dosbox.conf'))
    .Linhas(['@ECHO OFF',
             'mount c "{APP}INSTALL\TIME"',
             'imgmount d "{APP}ISO\COMMANDO\GAME.DAT" -t iso',
             'c:', 'cls', 'TIMECO.exe', 'Exit.']);
  //------------------------------------------------------------

  {SOKOBAN}
  J := Cat.Novo('sban', 'Sokoban', 'ico_sban');
  J.Fundo := 'sban_bg';
  J.CorFundo := TColor(clWhite);
  //------------------------------------------------------------
  T := J.NovoTitulo('sban', 'JOGAR');  {BOTÃO JOGAR - 09/16}
  T.Motor := TMotorDosBox.Create(CONF_PADRAO, 'sokoban_dosbox.conf')
    .Ajuste('fullscreen'    ,'true')
    .Ajuste('fullresolution','desktop')
    .Ajuste('memsize'       ,'16')
    .Ajuste('aspect'        ,'false')
    .Ajuste('core'          ,'auto')
    .Ajuste('cputype'       ,'auto')
    .Ajuste('cycles'        ,'auto')
    .Ajuste('prebuffer'     ,'80')
    .Linhas(['@ECHO OFF',
             'mount c "{APP}DOS\SBAN"',
             'c:', 'cls', 'SOKOBAN.COM', 'Exit.']);
  //------------------------------------------------------------

  {CARMEN SANDIEGO}
  J := Cat.Novo('carmen', 'Carmen Sandiego', 'ico_carmen');
  J.Fundo := 'carmen_bg';
  J.ModoFundo := miEsticar;
  J.CorFundo := TColor(RGB(0, 0, 0));
  J.Voz := 'BIN\WAV\carmen_voice.wav'; {PASTA WAV - 18/22}
  //------------------------------------------------------------
  T := J.NovoTitulo('carmen', 'JOGAR');  {BOTÃO JOGAR - 10/16}
  T.Motor := TMotorDosBox.Create(CONF_PADRAO, 'carmen_dosbox.conf')
    .Ajuste('fullscreen'    ,'true')
    .Ajuste('fullresolution','desktop')
    .Ajuste('memsize'       ,'16')
    .Ajuste('aspect'        ,'false')
    .Ajuste('core'          ,'auto')
    .Ajuste('cputype'       ,'auto')
    .Ajuste('cycles'        ,'auto')
    .Ajuste('prebuffer'     ,'80')
    .Linhas(['@ECHO OFF',
             'mount c "{APP}DOS\CARMEN"',
             'c:', 'cls', 'CARMEN.exe', 'Exit.']);
  //------------------------------------------------------------

  {ELIFOOT 2}
  J := Cat.Novo('elifoot', 'Elifoot 2', 'ico_elifoot');
  J.Fundo := 'elifoot_bg';
  J.ModoFundo := miEsticar;
  J.CorFundo := TColor(RGB(0, 0, 0));
  //------------------------------------------------------------
  T := J.NovoTitulo('elifoot', 'JOGAR');  {BOTÃO JOGAR - 11/16}
  {ESC DUPLO}
  T.FecharComEsc := 'DOSBox.exe';
  T.Motor := TMotorDosBox.Create(CONF_PADRAO, 'elifoot_dosbox.conf')
    .Ajuste('fullscreen'    ,'true')
    .Ajuste('fullresolution','desktop')
    .Ajuste('memsize'       ,'16')
    .Ajuste('aspect'        ,'false')
    .Ajuste('core'          ,'auto')
    .Ajuste('cputype'       ,'auto')
    .Ajuste('cycles'        ,'auto')
    .Ajuste('prebuffer'     ,'80')
    .Linhas(['@ECHO OFF',
             'mount c "{APP}DOS\ELIFOOT"',
             'c:', 'cls', 'ELIFOOT2.exe', 'Exit.']);
  //------------------------------------------------------------

  {HOME ALONE}
  J := Cat.Novo('home', 'Home Alone', 'ico_home');
  J.Fundo := 'home_bg';
  J.CorFundo := TColor(RGB(0, 0, 0));
  J.Voz := 'BIN\WAV\home_voice.wav'; {PASTA WAV - 19/22}
  //------------------------------------------------------------
  T := J.NovoTitulo('home', 'JOGAR');  {BOTÃO JOGAR - 12/16}
  T.Motor := TMotorDosBox.Create(CONF_PADRAO, 'home_dosbox.conf')
    .Ajuste('fullscreen'    ,'true')
    .Ajuste('fullresolution','desktop')
    .Ajuste('memsize'       ,'16')
    .Ajuste('aspect'        ,'false')
    .Ajuste('core'          ,'auto')
    .Ajuste('cputype'       ,'auto')
    .Ajuste('cycles'        ,'auto')
    .Ajuste('prebuffer'     ,'80')
    .Linhas(['@ECHO OFF',
             'mount c "{APP}DOS\HOME"',
             'c:', 'cls', 'PLAY.exe', 'Exit.']);
  //------------------------------------------------------------

  {NECRODOME}
  J := Cat.Novo('necro', 'Necrodome', 'ico_necro');
  J.Fundo := 'necro_bg';
  J.ModoFundo := miLadrilhar;
  J.CorFundo := TColor(RGB(0, 0, 0));
  J.Voz := 'BIN\WAV\necro_voice.wav'; {PASTA WAV - 20/22}
  //------------------------------------------------------------
  T := J.NovoTitulo('necro', 'JOGAR');  {BOTÃO JOGAR - 13/16}
  T.Capa := 'necro_logo';
  T.Motor := TMotorExe.Create('INSTALL\NECRO\NECRO95.exe', 'NECRO');
  //------------------------------------------------------------

  {STREET ROD}
  J := Cat.Novo('srod', 'Street Rod', 'ico_srod');
  J.Fundo := 'srod_bg';
  J.CorFundo := TColor(RGB(0, 0, 0));
  J.Voz := 'BIN\WAV\srod_voice.wav'; {PASTA WAV - 21/22}
  //------------------------------------------------------------
  T := J.NovoTitulo('srod', 'JOGAR');  {BOTÃO JOGAR - 14/16}
  T.Motor := TMotorDosBox.Create(CONF_PADRAO, 'srod_dosbox.conf')
    .Ajuste('fullscreen'    ,'true')
    .Ajuste('fullresolution','desktop')
    .Ajuste('memsize'       ,'16')
    .Ajuste('aspect'        ,'false')
    .Ajuste('core'          ,'auto')
    .Ajuste('cputype'       ,'auto')
    .Ajuste('cycles'        ,'auto')
    .Ajuste('prebuffer'     ,'80')
    .Linhas(['@ECHO OFF',
             'mount c "{APP}DOS\SROD"',
             'c:', 'cls', 'SR.exe', 'Exit.'])
    .Teclas(8000, '3');
  //------------------------------------------------------------

  {PRINCE OF PERSIA}
  J := Cat.Novo('prince', 'Prince of Persia', 'ico_prince');
  J.Fundo := 'prince_bg';
  J.ModoFundo := miEsticar;
  J.CorFundo := TColor(RGB(0, 0, 0));
  J.Voz := 'BIN\WAV\prince_voice.wav'; {PASTA WAV - 22/22}
  //------------------------------------------------------------
  T := J.NovoTitulo('prince', 'JOGAR');  {BOTÃO JOGAR - 15/16}
  {ESC DUPLO}
  T.FecharComEsc := 'DOSBox.exe';
  T.Motor := TMotorDosBox.Create(CONF_PADRAO, 'prince_dosbox.conf')
    .Ajuste('fullscreen'    ,'true')
    .Ajuste('fullresolution','desktop')
    .Ajuste('memsize'       ,'16')
    .Ajuste('aspect'        ,'false')
    .Ajuste('core'          ,'auto')
    .Ajuste('cputype'       ,'auto')
    .Ajuste('cycles'        ,'auto')
    .Ajuste('prebuffer'     ,'80')
    .Linhas(['@ECHO OFF',
             'mount c "{APP}DOS\PRINCE"',
             'c:', 'cls', 'persia.bat', 'Exit.']);
  //------------------------------------------------------------

  {WARCRAFT II}
  J := Cat.Novo('war2', 'Warcraft II', 'ico_war2');
  J.Fundo := 'war2_bg';
  J.ModoFundo := miEsticar;
  J.CorFundo := TColor(RGB(49, 8, 10));
  J.Dica := 'No jogo, selecione apenas as campanhas de Beyond the Dark Portal.';
  //------------------------------------------------------------
  T := J.NovoTitulo('war2', 'JOGAR');  {BOTÃO JOGAR - 16/16}
  T.Capa := 'war2_logo';
  T.CapaEscala := 0.7;
  T.Motor := TMotorDosBox.Create(CONF_PADRAO, 'war2_dosbox.conf')
    .Ajuste('fullscreen'    ,'true')
    .Ajuste('fullresolution','desktop')
    .Ajuste('output'        ,'overlay')
    .Ajuste('memsize'       ,'64')
    .Ajuste('aspect'        ,'true')
    .Ajuste('scaler'        ,'normal2x')
    .Ajuste('core'          ,'dynamic')
    .Ajuste('cputype'       ,'auto')
    .Ajuste('cycles'        ,'max')
    .Ajuste('prebuffer'     ,'20')
    .Linhas(['@ECHO OFF',
             'mount c "{APP}INSTALL\WAR2"',
             'mount d "{APP}INSTALL\WAR2" -t cdrom',
             'c:', 'cls', 'war2.exe', 'Exit.']);
  //------------------------------------------------------------

  {CONSTRUCTOR}
  J := Cat.Novo('constructor', 'Constructor', 'ico_constructor');
  J.Fundo := 'constructor_bg';
  J.ModoFundo := miEsticar;
  J.CorFundo := clBlack;
  J.Voz := 'INSTALL\ACCLAIM\CN\MUSIC\TEST.wav';
  //------------------------------------------------------------
  T := J.NovoTitulo('constructor', 'JOGAR');  {BOTÃO JOGAR - 17/17}
  T.Motor := TMotorDosBox.Create(CONF_PADRAO, 'constructor_dosbox.conf')
    .Ajuste('fullscreen'    ,'true')
    .Ajuste('fullresolution','desktop')
    .Ajuste('output'        ,'overlay')
    .Ajuste('memsize'       ,'32')
    .Ajuste('aspect'        ,'true')
    .Ajuste('scaler'        ,'normal2x')
    .Ajuste('core'          ,'dynamic')
    .Ajuste('cputype'       ,'auto')
    .Ajuste('cycles'        ,'max')
    {CONSTRUCTOR CAMINHO - 01/01}
    .Linhas(['@ECHO OFF',
             'mount c "{APP}INSTALL"',
             'imgmount d "{APP}ISO\CONSTRUCTOR\CONSTRUCTOR.img" -t iso',
             'c:', 'cd ACCLAIM\CN', 'cls', 'GAME.EXE', 'Exit.']);
  //------------------------------------------------------------

  {CALIFORNIA GAMES 2}
  J := Cat.Novo('california', 'Califórnia Games II', 'ico_california');
  J.Fundo := 'california_bg';
  J.ModoFundo := miEsticar;
  J.CorFundo := TColor(RGB(0, 0, 0));
  //J.Voz := 'BIN\WAV\prince_voice.wav';
  //------------------------------------------------------------
  T := J.NovoTitulo('california', 'JOGAR');
  T.Capa := 'california_logo';
  {ESC DUPLO}
  //T.FecharComEsc := 'DOSBox.exe';
  T.Motor := TMotorDosBox.Create(CONF_PADRAO, 'california_dosbox.conf')
    .Ajuste('fullscreen'    ,'false')
    .Ajuste('fullresolution','desktop')
    .Ajuste('memsize'       ,'16')
    .Ajuste('aspect'        ,'false')
    .Ajuste('output'        ,'surface')
    .Ajuste('scaler'        ,'none')
     .Ajuste('priority'      ,'normal,normal')
    .Ajuste('core'          ,'normal')
    .Ajuste('cputype'       ,'auto')
    .Ajuste('cycles'        ,'fixed 6000')
    .Ajuste('rate'          ,'48000')
    .Ajuste('oplrate'       ,'48000')
    .Ajuste('pcrate'        ,'48000')
    .Ajuste('tandyrate'     ,'48000')
    .Ajuste('blocksize'     ,'2048')
    .Ajuste('prebuffer'     ,'40')
    .Ajuste('sbtype'        ,'sb2')
    .Linhas(['@ECHO OFF',
             'mount c "{APP}DOS\CG2"',
             'c:', 'cls', 'CGII.EXE', 'Exit.']);
  //------------------------------------------------------------

  {INDY}
  J := Cat.Novo('indy', 'Indianapolis 500', 'ico_indydos');
  J.Fundo := 'indy_bg';
  J.ModoFundo := miEsticar;
  J.CorFundo := TColor(RGB(0, 0, 0));
  //J.Voz := 'BIN\WAV\prince_voice.wav';
  //------------------------------------------------------------
  T := J.NovoTitulo('indy', 'JOGAR');
  {ESC DUPLO}
  //T.FecharComEsc := 'DOSBox.exe';
  T.Motor := TMotorDosBox.Create(CONF_PADRAO, 'indy_dosbox.conf')
    .Ajuste('fullscreen'    ,'true')
    .Ajuste('fullresolution','desktop')
    .Ajuste('memsize'       ,'16')
    .Ajuste('aspect'        ,'false')
    .Ajuste('output'        ,'openglnb')
    .Ajuste('scaler'        ,'none')
    .Ajuste('priority'      ,'highest,normal')
    .Ajuste('core'          ,'normal')
    .Ajuste('cputype'       ,'auto')
    .Ajuste('cycles'        ,'fixed 12000')
    .Ajuste('rate'          ,'48000')
    .Ajuste('oplrate'       ,'48000')
    .Ajuste('pcrate'        ,'48000')
    .Ajuste('tandyrate'     ,'48000')
    .Ajuste('blocksize'     ,'2048')
    .Ajuste('prebuffer'     ,'40')
    .Ajuste('sbtype'        ,'sb2')
    .Linhas(['@ECHO OFF',
             'mount c "{APP}DOS\INDY"',
             'c:', 'cls', 'INDY.EXE', 'Exit.']);
  //------------------------------------------------------------

  {TUNNELS}
  J := Cat.Novo('tunnels', 'Tunnels of Armageddon', 'ico_tunnels');
  J.Fundo := 'tunnels_bg';
  J.ModoFundo := miEsticar;
  J.CorFundo := TColor(RGB(0, 0, 0));
  //J.Voz := 'BIN\WAV\prince_voice.wav';
  //------------------------------------------------------------
  T := J.NovoTitulo('tunnels', 'JOGAR');
  {ESC DUPLO}
  //T.FecharComEsc := 'DOSBox.exe';
  T.Motor := TMotorDosBox.Create(CONF_PADRAO, 'tunnels_dosbox.conf')
    .Ajuste('fullscreen'    ,'true')
    .Ajuste('fullresolution','desktop')
    .Ajuste('memsize'       ,'16')
    .Ajuste('aspect'        ,'false')
    .Ajuste('output'        ,'openglnb')
    .Ajuste('scaler'        ,'none')
    .Ajuste('priority'      ,'highest,normal')
    .Ajuste('core'          ,'normal')
    .Ajuste('cputype'       ,'auto')
    .Ajuste('cycles'        ,'fixed 5000')
    .Ajuste('rate'          ,'48000')
    .Ajuste('oplrate'       ,'48000')
    .Ajuste('pcrate'        ,'48000')
    .Ajuste('tandyrate'     ,'48000')
    .Ajuste('blocksize'     ,'2048')
    .Ajuste('prebuffer'     ,'40')
    .Ajuste('sbtype'        ,'sb2')
    .Linhas(['@ECHO OFF',
             'mount c "{APP}DOS\TUNNELS"',
             'c:', 'cls', 'TUNNELS.EXE', 'Exit.']);
  //------------------------------------------------------------

  {BBALL}
  J := Cat.Novo('bball', 'Lakers vs Celtics', 'ico_bball');
  J.Fundo := 'bball_bg';
  J.ModoFundo := miEsticar;
  J.CorFundo := TColor(RGB(0, 0, 0));
  //J.Voz := 'BIN\WAV\prince_voice.wav';
  //------------------------------------------------------------
  T := J.NovoTitulo('bball', 'JOGAR');
  {ESC DUPLO}
  //T.FecharComEsc := 'DOSBox.exe';
  T.Motor := TMotorDosBox.Create(CONF_PADRAO, 'bball_dosbox.conf')
    .Ajuste('fullscreen'    ,'true')
    .Ajuste('fullresolution','desktop')
    .Ajuste('memsize'       ,'16')
    .Ajuste('aspect'        ,'false')
    .Ajuste('output'        ,'openglnb')
    .Ajuste('scaler'        ,'none')
    .Ajuste('priority'      ,'highest,normal')
    .Ajuste('core'          ,'normal')
    .Ajuste('cputype'       ,'auto')
    .Ajuste('cycles'        ,'fixed 3000')
    .Ajuste('rate'          ,'48000')
    .Ajuste('oplrate'       ,'48000')
    .Ajuste('pcrate'        ,'48000')
    .Ajuste('tandyrate'     ,'48000')
    .Ajuste('blocksize'     ,'2048')
    .Ajuste('prebuffer'     ,'40')
    .Ajuste('sbtype'        ,'sb2')
    .Linhas(['@ECHO OFF',
             'mount c "{APP}DOS\BBALL"',
             'c:', 'cls', 'BBALL.EXE', 'Exit.']);
  //------------------------------------------------------------

end;

end.
