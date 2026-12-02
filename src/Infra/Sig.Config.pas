unit Sig.Config;

interface

uses
  System.SysUtils;

type
  TConfigBanco = record
    Servidor: string;
    Porta: Integer;
    Arquivo: string;
    Usuario: string;
    Senha: string;
    BibliotecaCliente: string;
    function ArquivoCompleto(const APastaBase: string): string;
  end;

  TConfigPortal = record
    UrlBase: string;
    Usuario: string;
    Senha: string;
    TempoLimiteMs: Integer;
  end;

  TConfigSimulacao = record
    Ativo: Boolean;
    StatusLogin: Integer;
    StatusConsulta: Integer;
    StatusRenovacao: Integer;
    StatusConsultaRepetida: Integer;
    AtrasoMs: Integer;
    PausaAntesConfirmarMs: Integer;
    CarrinhoJson: string;
  end;

  TConfiguracao = record
    Banco: TConfigBanco;
    Portal: TConfigPortal;
    Simulacao: TConfigSimulacao;
    class function Padrao: TConfiguracao; static;
  end;

const
  URL_PADRAO_PORTAL = 'https://dummyjson.com';

function CaminhoConfiguracaoPadrao: string;
function CarregarConfiguracao(const ACaminho: string): TConfiguracao;
procedure SalvarConfiguracao(const ACaminho: string; const AConfig: TConfiguracao);

implementation

uses
  System.IOUtils, System.IniFiles;

const
  SEC_BANCO = 'Banco';
  SEC_PORTAL = 'Portal';
  SEC_SIMULACAO = 'Simulacao';

function CaminhoConfiguracaoPadrao: string;
begin
  Result := ChangeFileExt(ParamStr(0), '.ini');
end;

function TConfigBanco.ArquivoCompleto(const APastaBase: string): string;
begin
  Result := Trim(Arquivo);
  if (Result <> '') and TPath.IsRelativePath(Result) then
    Result := TPath.GetFullPath(TPath.Combine(APastaBase, Result));
end;

class function TConfiguracao.Padrao: TConfiguracao;
begin
  Result := Default(TConfiguracao);

  Result.Banco.Servidor := 'localhost';
  Result.Banco.Porta := 3050;
  Result.Banco.Arquivo := '..\banco\SIG2000.FDB';
  Result.Banco.Usuario := 'SYSDBA';
  Result.Banco.Senha := '';
  Result.Banco.BibliotecaCliente := '';

  Result.Portal.UrlBase := URL_PADRAO_PORTAL;
  Result.Portal.Usuario := 'emilys';
  Result.Portal.Senha := '';
  Result.Portal.TempoLimiteMs := 15000;

  Result.Simulacao.Ativo := False;
  Result.Simulacao.StatusLogin := 200;
  Result.Simulacao.StatusConsulta := 200;
  Result.Simulacao.StatusRenovacao := 200;
  Result.Simulacao.StatusConsultaRepetida := 200;
  Result.Simulacao.AtrasoMs := 0;
  Result.Simulacao.PausaAntesConfirmarMs := 0;
  Result.Simulacao.CarrinhoJson := '';
end;

function CarregarConfiguracao(const ACaminho: string): TConfiguracao;
var
  Ini: TMemIniFile;
begin
  Result := TConfiguracao.Padrao;
  if not FileExists(ACaminho) then
    Exit;

  Ini := TMemIniFile.Create(ACaminho, TEncoding.UTF8);
  try
    Result.Banco.Servidor := Ini.ReadString(SEC_BANCO, 'Servidor', Result.Banco.Servidor);
    Result.Banco.Porta := Ini.ReadInteger(SEC_BANCO, 'Porta', Result.Banco.Porta);
    Result.Banco.Arquivo := Ini.ReadString(SEC_BANCO, 'Arquivo', Result.Banco.Arquivo);
    Result.Banco.Usuario := Ini.ReadString(SEC_BANCO, 'Usuario', Result.Banco.Usuario);
    Result.Banco.Senha := Ini.ReadString(SEC_BANCO, 'Senha', Result.Banco.Senha);
    Result.Banco.BibliotecaCliente := Ini.ReadString(SEC_BANCO, 'BibliotecaCliente',
      Result.Banco.BibliotecaCliente);

    Result.Portal.UrlBase := Ini.ReadString(SEC_PORTAL, 'UrlBase', Result.Portal.UrlBase);
    Result.Portal.Usuario := Ini.ReadString(SEC_PORTAL, 'Usuario', Result.Portal.Usuario);
    Result.Portal.Senha := Ini.ReadString(SEC_PORTAL, 'Senha', Result.Portal.Senha);
    Result.Portal.TempoLimiteMs := Ini.ReadInteger(SEC_PORTAL, 'TempoLimiteMs',
      Result.Portal.TempoLimiteMs);

    Result.Simulacao.Ativo := Ini.ReadBool(SEC_SIMULACAO, 'Ativo', False);
    Result.Simulacao.StatusLogin := Ini.ReadInteger(SEC_SIMULACAO, 'StatusLogin', 200);
    Result.Simulacao.StatusConsulta := Ini.ReadInteger(SEC_SIMULACAO, 'StatusConsulta', 200);
    Result.Simulacao.StatusRenovacao := Ini.ReadInteger(SEC_SIMULACAO, 'StatusRenovacao', 200);
    Result.Simulacao.StatusConsultaRepetida := Ini.ReadInteger(SEC_SIMULACAO,
      'StatusConsultaRepetida', 200);
    Result.Simulacao.AtrasoMs := Ini.ReadInteger(SEC_SIMULACAO, 'AtrasoMs', 0);
    Result.Simulacao.PausaAntesConfirmarMs := Ini.ReadInteger(SEC_SIMULACAO,
      'PausaAntesConfirmarMs', 0);
    Result.Simulacao.CarrinhoJson := Ini.ReadString(SEC_SIMULACAO, 'CarrinhoJson', '');
  finally
    Ini.Free;
  end;
end;

procedure SalvarConfiguracao(const ACaminho: string; const AConfig: TConfiguracao);
var
  Ini: TMemIniFile;
begin
  Ini := TMemIniFile.Create(ACaminho, TEncoding.UTF8);
  try
    Ini.WriteString(SEC_BANCO, 'Servidor', AConfig.Banco.Servidor);
    Ini.WriteInteger(SEC_BANCO, 'Porta', AConfig.Banco.Porta);
    Ini.WriteString(SEC_BANCO, 'Arquivo', AConfig.Banco.Arquivo);
    Ini.WriteString(SEC_BANCO, 'Usuario', AConfig.Banco.Usuario);
    Ini.WriteString(SEC_BANCO, 'Senha', AConfig.Banco.Senha);
    Ini.WriteString(SEC_BANCO, 'BibliotecaCliente', AConfig.Banco.BibliotecaCliente);

    Ini.WriteString(SEC_PORTAL, 'UrlBase', AConfig.Portal.UrlBase);
    Ini.WriteString(SEC_PORTAL, 'Usuario', AConfig.Portal.Usuario);
    Ini.WriteString(SEC_PORTAL, 'Senha', AConfig.Portal.Senha);
    Ini.WriteInteger(SEC_PORTAL, 'TempoLimiteMs', AConfig.Portal.TempoLimiteMs);

    Ini.WriteBool(SEC_SIMULACAO, 'Ativo', AConfig.Simulacao.Ativo);
    Ini.WriteInteger(SEC_SIMULACAO, 'StatusLogin', AConfig.Simulacao.StatusLogin);
    Ini.WriteInteger(SEC_SIMULACAO, 'StatusConsulta', AConfig.Simulacao.StatusConsulta);
    Ini.WriteInteger(SEC_SIMULACAO, 'StatusRenovacao', AConfig.Simulacao.StatusRenovacao);
    Ini.WriteInteger(SEC_SIMULACAO, 'StatusConsultaRepetida',
      AConfig.Simulacao.StatusConsultaRepetida);
    Ini.WriteInteger(SEC_SIMULACAO, 'AtrasoMs', AConfig.Simulacao.AtrasoMs);
    Ini.WriteInteger(SEC_SIMULACAO, 'PausaAntesConfirmarMs',
      AConfig.Simulacao.PausaAntesConfirmarMs);
    Ini.WriteString(SEC_SIMULACAO, 'CarrinhoJson',
      AConfig.Simulacao.CarrinhoJson.Replace(#13, ' ').Replace(#10, ' '));
    Ini.UpdateFile;
  finally
    Ini.Free;
  end;
end;

end.
