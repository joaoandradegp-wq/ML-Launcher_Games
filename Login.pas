unit Login;

{ Tela de login do ML Launcher. Criada toda em código (não precisa de .dfm):
  basta adicionar esta unit ao projeto. }

interface

uses
  System.SysUtils, System.Classes, Winapi.Windows,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.StdCtrls,
  Acesso;

type
  TfrmLogin = class(TForm)
  private
    FAcesso: TAcesso;
    edtUsuario: TEdit;
    edtSenha: TEdit;
    lblStatus: TLabel;
    btnEntrar: TButton;
    btnCancelar: TButton;
    procedure EntrarClick(Sender: TObject);
  public
    constructor CriarLogin(AOwner: TComponent; AAcesso: TAcesso);
    { Mostra a tela; True = login aceito. }
    class function Pedir(AAcesso: TAcesso): Boolean;
  end;

implementation

function Esc(Valor: Integer): Integer;
begin
  Result := MulDiv(Valor, Screen.PixelsPerInch, 96);
end;

constructor TfrmLogin.CriarLogin(AOwner: TComponent; AAcesso: TAcesso);
var
  Lbl: TLabel;
begin
  inherited CreateNew(AOwner);
  FAcesso := AAcesso;

  BorderStyle := bsDialog;
  Position := poScreenCenter;
  Caption := 'ML Launcher - Acesso';
  Font.Name := 'Segoe UI';
  Font.Size := 9;
  ClientWidth := Esc(300);
  ClientHeight := Esc(196);

  Lbl := TLabel.Create(Self);
  Lbl.Parent := Self;
  Lbl.Caption := 'Usuário:';
  Lbl.SetBounds(Esc(16), Esc(14), Esc(268), Esc(15));

  edtUsuario := TEdit.Create(Self);
  edtUsuario.Parent := Self;
  edtUsuario.SetBounds(Esc(16), Esc(32), Esc(268), Esc(23));

  Lbl := TLabel.Create(Self);
  Lbl.Parent := Self;
  Lbl.Caption := 'Senha:';
  Lbl.SetBounds(Esc(16), Esc(66), Esc(268), Esc(15));

  edtSenha := TEdit.Create(Self);
  edtSenha.Parent := Self;
  edtSenha.PasswordChar := '*';
  edtSenha.SetBounds(Esc(16), Esc(84), Esc(268), Esc(23));

  lblStatus := TLabel.Create(Self);
  lblStatus.Parent := Self;
  lblStatus.AutoSize := False;
  lblStatus.WordWrap := True;
  lblStatus.Caption := '';
  lblStatus.SetBounds(Esc(16), Esc(116), Esc(268), Esc(34));

  btnEntrar := TButton.Create(Self);
  btnEntrar.Parent := Self;
  btnEntrar.Caption := 'Entrar';
  btnEntrar.Default := True;
  btnEntrar.OnClick := EntrarClick;
  btnEntrar.SetBounds(Esc(124), Esc(156), Esc(78), Esc(28));

  btnCancelar := TButton.Create(Self);
  btnCancelar.Parent := Self;
  btnCancelar.Caption := 'Cancelar';
  btnCancelar.Cancel := True;
  btnCancelar.ModalResult := mrCancel;
  btnCancelar.SetBounds(Esc(206), Esc(156), Esc(78), Esc(28));

  ActiveControl := edtUsuario;
end;

procedure TfrmLogin.EntrarClick(Sender: TObject);
var
  R: TResultadoLogin;
begin
  if Trim(edtUsuario.Text) = '' then
  begin
    lblStatus.Font.Color := clRed;
    lblStatus.Caption := 'Informe o usuário.';
    edtUsuario.SetFocus;
    Exit;
  end;

  btnEntrar.Enabled := False;
  lblStatus.Font.Color := clWindowText;
  lblStatus.Caption := 'Verificando...';
  Screen.Cursor := crHourGlass;
  Update;
  try
    R := FAcesso.Entrar(Trim(edtUsuario.Text), edtSenha.Text);
  finally
    Screen.Cursor := crDefault;
    btnEntrar.Enabled := True;
  end;

  case R of
    rlOk:
      ModalResult := mrOk;
    rlInvalido:
      begin
        lblStatus.Font.Color := clRed;
        lblStatus.Caption := 'Usuário ou senha inválidos.';
        edtSenha.Clear;
        edtSenha.SetFocus;
      end;
    rlSemInternet:
      begin
        lblStatus.Font.Color := clRed;
        lblStatus.Caption := 'Não foi possível consultar o servidor. Verifique a conexão com a internet.';
      end;
  end;
end;

class function TfrmLogin.Pedir(AAcesso: TAcesso): Boolean;
var
  F: TfrmLogin;
begin
  F := TfrmLogin.CriarLogin(Application, AAcesso);
  try
    Result := F.ShowModal = mrOk;
  finally
    F.Free;
  end;
end;

end.
