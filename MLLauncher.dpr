program MLLauncher;

uses
  Winapi.Windows, {INSTANCIA UNICA - 01/03}
  Vcl.Forms,
  Funcoes in 'Funcoes.pas',
  Jogos in 'Jogos.pas',
  Motores in 'Motores.pas',
  Catalogo in 'Catalogo.pas',
  Imagens in 'Imagens.pas' {dmImagens: TDataModule},
  Sobre in 'Sobre.pas' {frmSobre},
  Principal in 'Principal.pas' {frmPrincipal},
  Cartoes in 'Cartoes.pas' {frmCartoes};

{$R *.res}

{INSTANCIA UNICA - 02/03}
var
  MutexUnico: THandle;

begin

  {INSTANCIA UNICA - 03/03}
  MutexUnico := CreateMutex(nil, True, 'MLLauncher_InstanciaUnica');
  if GetLastError = ERROR_ALREADY_EXISTS then
  begin
    MessageBox(0, 'O ML Launcher já está aberto.', 'ML Launcher',
      MB_ICONINFORMATION or MB_OK);
    Exit;
  end;

  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.Title := 'ML Launcher';
  Application.CreateForm(TdmImagens, dmImagens);
  Application.CreateForm(TfrmPrincipal, frmPrincipal);
  Application.Run;
end.
