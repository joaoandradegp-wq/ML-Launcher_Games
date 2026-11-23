program MLLauncher;

uses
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

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.Title := 'ML Launcher';
  Application.CreateForm(TdmImagens, dmImagens);
  Application.CreateForm(TfrmPrincipal, frmPrincipal);
  Application.Run;
end.
