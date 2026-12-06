unit Splash;

interface

uses
  System.SysUtils, System.Classes, System.Types,
  Winapi.Windows,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.StdCtrls, Vcl.ComCtrls;

type
  { Tela de abertura montada só por código (não tem .dfm). }
  TfrmSplash = class(TForm)
  private
    FTitulo: TLabel;
    FStatus: TLabel;
    FBarra: TProgressBar;
  public
    constructor Create(AOwner: TComponent); override;
    procedure Progresso(Atual, Total: Integer);
  end;

implementation

constructor TfrmSplash.Create(AOwner: TComponent);
var
  Esc: Integer;

  function S(V: Integer): Integer;
  begin
    Result := MulDiv(V, Esc, 96);
  end;

begin
  inherited CreateNew(AOwner);   // form só por código, sem .dfm
  Esc := Screen.PixelsPerInch;

  BorderStyle := bsNone;
  Position := poScreenCenter;
  FormStyle := fsStayOnTop;
  Color := TColor(RGB(24, 26, 32));
  ClientWidth := S(600);
  ClientHeight := S(200);

  FTitulo := TLabel.Create(Self);
  FTitulo.Parent := Self;
  FTitulo.Caption := 'PHOBOS GAME LAUNCHER';
  FTitulo.Font.Name := 'Segoe UI';
  FTitulo.Font.Height := -S(36);
  FTitulo.Font.Style := [fsBold];
  FTitulo.Font.Color := clWhite;
  FTitulo.AutoSize := False;
  FTitulo.Alignment := taCenter;
  FTitulo.SetBounds(0, S(50), ClientWidth, S(52));

  FStatus := TLabel.Create(Self);
  FStatus.Parent := Self;
  FStatus.Caption := 'Carregando...';
  FStatus.Font.Name := 'Segoe UI';
  FStatus.Font.Height := -S(14);
  FStatus.Font.Color := TColor(RGB(150, 158, 168));
  FStatus.AutoSize := False;
  FStatus.Alignment := taCenter;
  FStatus.SetBounds(0, S(112), ClientWidth, S(24));

  FBarra := TProgressBar.Create(Self);
  FBarra.Parent := Self;
  FBarra.SetBounds(S(40), S(156), ClientWidth - S(80), S(10));
  FBarra.Min := 0;
  FBarra.Max := 100;
end;

procedure TfrmSplash.Progresso(Atual, Total: Integer);
begin
  if Total > 0 then
    FBarra.Position := Atual * 100 div Total;
  FStatus.Caption := Format('Carregando (%d/%d)', [Atual, Total]);
  Application.ProcessMessages;   // repinta a splash enquanto o carregamento roda
end;

end.
