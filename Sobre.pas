unit Sobre;

{ Janela "Registro": mostra o texto do arquivo Registro.txt (ao lado do .exe ou na pasta dos
  jogos). Os dados do comprador ficam FORA do código, para não irem junto no projeto. }

interface

uses
  System.SysUtils, System.Classes, System.IOUtils, Vcl.Graphics, Vcl.Controls, Vcl.Forms,
  Vcl.StdCtrls, Vcl.ExtCtrls;

type
  TfrmSobre = class(TForm)
    pbLogo: TPaintBox;
    lblTexto: TLabel;
    btnOk: TButton;
    procedure FormCreate(Sender: TObject);
    procedure pbLogoPaint(Sender: TObject);
  end;

implementation

uses
  Funcoes, Imagens;

{$R *.dfm}

procedure TfrmSobre.FormCreate(Sender: TObject);
var
  Arq: string;
begin
  Arq := PastaDoExe + 'Registro.txt';
  if not FileExists(Arq) then
    Arq := PastaJogos + 'Registro.txt';

  if FileExists(Arq) then
    lblTexto.Caption := Trim(TFile.ReadAllText(Arq))
  else
    lblTexto.Caption := 'ML Launcher'#13#10'Versão ' + VERSAO_APP + #13#10#13#10 +
      'Para exibir aqui os dados de registro, crie um arquivo Registro.txt ' +
      'ao lado do executável.';
end;

procedure TfrmSobre.pbLogoPaint(Sender: TObject);
begin
  DesenharImagem(pbLogo.Canvas, pbLogo.ClientRect, dmImagens.Imagem('ml_logo'), miAjustar);
end;

end.
