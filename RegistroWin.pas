unit RegistroWin;

{ Dados de registro do cliente (site, nome, obs, login do site), gravados no registro do
  Windows em HKEY_CURRENT_USER\Software\ML Launcher\Registro (não exige administrador).
  São preenchidos a cada login a partir do JSON e lidos pela janela Registro (Sobre.pas). }

interface

type
  TDadosRegistro = record
    Site, Nome, Obs, LoginSite: string;
  end;

procedure GravarRegistro(const D: TDadosRegistro);
function  LerRegistro(out D: TDadosRegistro): Boolean;
procedure ApagarRegistro;
function  MontarTextoRegistro(const D: TDadosRegistro): string;

implementation

uses
  System.SysUtils, System.Win.Registry, Winapi.Windows;

const
  CHAVE = 'Software\ML Launcher\Registro';

function LerValor(R: TRegistry; const Nome: string): string;
begin
  if R.ValueExists(Nome) then
    Result := R.ReadString(Nome)
  else
    Result := '';
end;

procedure GravarRegistro(const D: TDadosRegistro);
var
  R: TRegistry;
begin
  try
    R := TRegistry.Create(KEY_WRITE);
    try
      R.RootKey := HKEY_CURRENT_USER;
      if R.OpenKey(CHAVE, True) then
      try
        R.WriteString('Site', D.Site);
        R.WriteString('Nome', D.Nome);
        R.WriteString('Obs', D.Obs);
        R.WriteString('LoginSite', D.LoginSite);
      finally
        R.CloseKey;
      end;
    finally
      R.Free;
    end;
  except
    // sem permissão de gravação: a janela Registro mostra só o cabeçalho
  end;
end;

function LerRegistro(out D: TDadosRegistro): Boolean;
var
  R: TRegistry;
begin
  Result := False;
  D := Default(TDadosRegistro);
  try
    R := TRegistry.Create(KEY_READ);
    try
      R.RootKey := HKEY_CURRENT_USER;
      if R.OpenKeyReadOnly(CHAVE) then
      try
        D.Site      := LerValor(R, 'Site');
        D.Nome      := LerValor(R, 'Nome');
        D.Obs       := LerValor(R, 'Obs');
        D.LoginSite := LerValor(R, 'LoginSite');
        Result := D.Nome <> '';
      finally
        R.CloseKey;
      end;
    finally
      R.Free;
    end;
  except
    Result := False;
  end;
end;

procedure ApagarRegistro;
var
  R: TRegistry;
begin
  try
    R := TRegistry.Create(KEY_WRITE);
    try
      R.RootKey := HKEY_CURRENT_USER;
      R.DeleteKey(CHAVE);
    finally
      R.Free;
    end;
  except
  end;
end;

function MontarTextoRegistro(const D: TDadosRegistro): string;
var
  Texto: string;

  procedure Add(const Linha: string);
  begin
    if Texto <> '' then
      Texto := Texto + sLineBreak;
    Texto := Texto + Linha;
  end;

begin
  Texto := '';
  if D.Site <> '' then
    Add('Este software foi adquirido via site ' + D.Site + ' por:');
  Add(D.Nome);
  if D.Obs <> '' then
    Add(D.Obs);
  if (D.Site <> '') and (D.LoginSite <> '') then
    Add(D.Site + ': ' + D.LoginSite);
  Result := Texto;
end;

end.
