unit Sobre;

{ Janela "Registro": mostra os dados do comprador gravados no registro do Windows
  (HKCU\Software\ML Launcher\Registro), preenchidos a cada login a partir do JSON.
  Os dados do comprador ficam FORA do código, para não irem junto no projeto. }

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
  Funcoes, Imagens, RegistroWin;

{$R *.dfm}

procedure TfrmSobre.FormCreate(Sender: TObject);
var
  D: TDadosRegistro;
  Cabecalho: string;
  GapBotao, AlturaAntes: Integer;
begin
  Cabecalho := 'ML Launcher' + sLineBreak + 'Versão ' + VERSAO_APP + sLineBreak +
    sLineBreak + 'Powered by DOSBox and ScummVM';

  GapBotao := ClientHeight - btnOk.Top;   // distância do botão OK até o fim da janela
  AlturaAntes := lblTexto.Height;

  if LerRegistro(D) then
    lblTexto.Caption := Cabecalho + sLineBreak + sLineBreak + MontarTextoRegistro(D)
  else
    lblTexto.Caption := Cabecalho;

  lblTexto.WordWrap := True;
  lblTexto.AutoSize := True;

  if lblTexto.Height > AlturaAntes then
  begin
    ClientHeight := ClientHeight + (lblTexto.Height - AlturaAntes);
    btnOk.Top := ClientHeight - GapBotao;
  end;
end;

procedure TfrmSobre.pbLogoPaint(Sender: TObject);
begin
  DesenharImagem(pbLogo.Canvas, pbLogo.ClientRect, dmImagens.Imagem('ml_logo'), miAjustar);
end;

end.
