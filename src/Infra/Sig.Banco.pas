unit Sig.Banco;

interface

uses
  System.SysUtils, System.Classes,
  Data.DB,
  FireDAC.Stan.Intf, FireDAC.Stan.Option, FireDAC.Stan.Error, FireDAC.Stan.Def,
  FireDAC.Stan.Pool, FireDAC.Stan.Async, FireDAC.Stan.Param,
  FireDAC.UI.Intf, FireDAC.Phys.Intf, FireDAC.Phys, FireDAC.Phys.FB, FireDAC.Phys.FBDef,
  FireDAC.DatS, FireDAC.DApt.Intf, FireDAC.DApt, FireDAC.Comp.Client,
  Sig.Config;

type
  TUnidadeTrabalho = reference to function(ATx: TFDTransaction): Boolean;

  TBanco = class
  private
    FConexao: TFDConnection;
    FTransacaoLeitura: TFDTransaction;
    FRepeticoes: Integer;
  public
    constructor Create(const AConfig: TConfigBanco; const APastaBase: string);
    destructor Destroy; override;

    procedure Conectar;
    function Conectado: Boolean;

    function NovaTransacao: TFDTransaction;

    procedure Executar(const AUnidade: TUnidadeTrabalho);

    property Conexao: TFDConnection read FConexao;
    property TransacaoLeitura: TFDTransaction read FTransacaoLeitura;
    property Repeticoes: Integer read FRepeticoes;
  end;

function NovaQuery(ATx: TFDTransaction; const ASQL: string): TFDQuery;

function GerarId(ATx: TFDTransaction; const AGerador: string): Integer;

function ErroDeConcorrencia(E: Exception): Boolean;

function ErroDeChaveEstrangeira(E: Exception): Boolean;

function DescreverErroBanco(E: Exception): string;

procedure ConfigurarBibliotecaCliente(const ABiblioteca: string);

function LocalizarBibliotecaCliente(const AConfigurada: string): string;

implementation

uses
  System.SyncObjs, System.IOUtils, Winapi.Windows;

const
  MAX_EXECUCOES = 8;

  ISC_DEADLOCK = 335544336;
  ISC_LOCK_CONFLICT = 335544345;
  ISC_UPDATE_CONFLICT = 335544451;
  ISC_LOCK_TIMEOUT = 335544510;
  ISC_UNIQUE_KEY = 335544665;
  ISC_NO_DUP = 335544349;
  ISC_FOREIGN_KEY = 335544466;

var
  GTravaDriver: TCriticalSection;
  GDriverFB: TFDPhysFBDriverLink;

procedure ConfigurarBibliotecaCliente(const ABiblioteca: string);
begin
  GTravaDriver.Enter;
  try
    if GDriverFB = nil then
      GDriverFB := TFDPhysFBDriverLink.Create(nil);
    if not SameText(GDriverFB.VendorLib, ABiblioteca) then
    begin
      GDriverFB.Release;
      GDriverFB.VendorLib := ABiblioteca;
    end;
  finally
    GTravaDriver.Leave;
  end;
end;

function LocalizarBibliotecaCliente(const AConfigurada: string): string;
const
  BIBLIOTECA = 'fbclient.dll';
  VERSOES: array[0..2] of string = ('Firebird_5_0', 'Firebird_4_0', 'Firebird_3_0');
var
  PastaSistema: array[0..MAX_PATH] of Char;
  Candidatos: TArray<string>;
  Versao, Candidato, ProgramFiles64: string;
  {$IFDEF WIN32}
  ProgramFiles32: string;
  {$ENDIF}
begin
  Result := Trim(AConfigurada);
  if Result <> '' then
    Exit;

  if TFile.Exists(TPath.Combine(ExtractFilePath(ParamStr(0)), BIBLIOTECA)) then
    Exit('');
  SetString(Candidato, PastaSistema, GetSystemDirectory(PastaSistema, MAX_PATH));
  if (Candidato <> '') and TFile.Exists(TPath.Combine(Candidato, BIBLIOTECA)) then
    Exit('');

  Candidatos := [];
  {$IFDEF WIN32}
  ProgramFiles64 := System.SysUtils.GetEnvironmentVariable('ProgramW6432');
  ProgramFiles32 := System.SysUtils.GetEnvironmentVariable('ProgramFiles');
  for Versao in VERSOES do
  begin
    if ProgramFiles64 <> '' then
      Candidatos := Candidatos + [ProgramFiles64 + '\Firebird\' + Versao + '\WOW64\' + BIBLIOTECA];
    if ProgramFiles32 <> '' then
      Candidatos := Candidatos + [ProgramFiles32 + '\Firebird\' + Versao + '\' + BIBLIOTECA];
  end;
  {$ELSE}
  ProgramFiles64 := System.SysUtils.GetEnvironmentVariable('ProgramFiles');
  for Versao in VERSOES do
    if ProgramFiles64 <> '' then
      Candidatos := Candidatos + [ProgramFiles64 + '\Firebird\' + Versao + '\' + BIBLIOTECA];
  {$ENDIF}

  for Candidato in Candidatos do
    if TFile.Exists(Candidato) then
      Exit(Candidato);
  Result := '';
end;

function NovaQuery(ATx: TFDTransaction; const ASQL: string): TFDQuery;
begin
  Result := TFDQuery.Create(nil);
  try
    Result.Connection := ATx.Connection;
    Result.Transaction := ATx;
    Result.UpdateTransaction := ATx;
    Result.ResourceOptions.MacroCreate := False;
    Result.ResourceOptions.MacroExpand := False;
    Result.SQL.Text := ASQL;
  except
    Result.Free;
    raise;
  end;
end;

function GerarId(ATx: TFDTransaction; const AGerador: string): Integer;
var
  Q: TFDQuery;
begin
  Q := NovaQuery(ATx, 'SELECT GEN_ID(' + AGerador + ', 1) AS ID FROM RDB$DATABASE');
  try
    Q.Open;
    Result := Q.Fields[0].AsInteger;
  finally
    Q.Free;
  end;
end;

function ErroDeConcorrencia(E: Exception): Boolean;
const
  CODIGOS: array[0..5] of Integer = (ISC_DEADLOCK, ISC_LOCK_CONFLICT,
    ISC_UPDATE_CONFLICT, ISC_LOCK_TIMEOUT, ISC_UNIQUE_KEY, ISC_NO_DUP);
var
  Erro: EFDDBEngineException;
  I, Codigo: Integer;
begin
  Result := False;
  if not (E is EFDDBEngineException) then
    Exit;
  Erro := EFDDBEngineException(E);
  if Erro.Kind in [ekRecordLocked, ekUKViolated] then
    Exit(True);
  for I := 0 to Erro.ErrorCount - 1 do
    for Codigo in CODIGOS do
      if Erro.Errors[I].ErrorCode = Codigo then
        Exit(True);
end;

function ErroDeChaveEstrangeira(E: Exception): Boolean;
var
  Erro: EFDDBEngineException;
  I: Integer;
begin
  Result := False;
  if not (E is EFDDBEngineException) then
    Exit;
  Erro := EFDDBEngineException(E);
  if Erro.Kind = ekFKViolated then
    Exit(True);
  for I := 0 to Erro.ErrorCount - 1 do
    if Erro.Errors[I].ErrorCode = ISC_FOREIGN_KEY then
      Exit(True);
end;

function DescreverErroBanco(E: Exception): string;
var
  P: Integer;
begin
  Result := E.Message.Replace(#13#10, ' ').Replace(#13, ' ').Replace(#10, ' ');
  while Result.StartsWith('[') do
  begin
    P := Pos(']', Result);
    if P = 0 then
      Break;
    Delete(Result, 1, P);
  end;
  Result := Trim(Result);
  if Result = '' then
    Result := E.ClassName;
end;

constructor TBanco.Create(const AConfig: TConfigBanco; const APastaBase: string);
begin
  inherited Create;
  ConfigurarBibliotecaCliente(LocalizarBibliotecaCliente(AConfig.BibliotecaCliente));

  FConexao := TFDConnection.Create(nil);
  FConexao.LoginPrompt := False;
  FConexao.ResourceOptions.SilentMode := True;
  FConexao.ResourceOptions.MacroCreate := False;
  FConexao.ResourceOptions.MacroExpand := False;
  FConexao.Params.DriverID := 'FB';
  FConexao.Params.Database := AConfig.ArquivoCompleto(APastaBase);
  FConexao.Params.UserName := AConfig.Usuario;
  FConexao.Params.Password := AConfig.Senha;
  FConexao.Params.Values['CharacterSet'] := 'UTF8';
  if Trim(AConfig.Servidor) <> '' then
  begin
    FConexao.Params.Values['Protocol'] := 'TCPIP';
    FConexao.Params.Values['Server'] := Trim(AConfig.Servidor);
    if AConfig.Porta > 0 then
      FConexao.Params.Values['Port'] := AConfig.Porta.ToString;
  end
  else
    FConexao.Params.Values['Protocol'] := 'Local';
  FConexao.TxOptions.Isolation := xiReadCommitted;

  FTransacaoLeitura := TFDTransaction.Create(nil);
  FTransacaoLeitura.Connection := FConexao;
  FTransacaoLeitura.Options.Isolation := xiReadCommitted;
  FTransacaoLeitura.Options.ReadOnly := True;
  FTransacaoLeitura.Options.AutoStart := True;
  FTransacaoLeitura.Options.AutoStop := False;
end;

destructor TBanco.Destroy;
begin
  if Assigned(FConexao) then
    FConexao.Connected := False;
  FTransacaoLeitura.Free;
  FConexao.Free;
  inherited;
end;

procedure TBanco.Conectar;
begin
  FConexao.Connected := True;
end;

function TBanco.Conectado: Boolean;
begin
  Result := FConexao.Connected;
end;

function TBanco.NovaTransacao: TFDTransaction;
begin
  Result := TFDTransaction.Create(nil);
  try
    Result.Connection := FConexao;
    Result.Options.Isolation := xiReadCommitted;
    Result.Options.ReadOnly := False;
    Result.Options.AutoStart := False;
    Result.Options.AutoStop := False;
    Result.Options.Params.Add('wait');
    Result.Options.Params.Add('lock_timeout=10');
  except
    Result.Free;
    raise;
  end;
end;

procedure TBanco.Executar(const AUnidade: TUnidadeTrabalho);
var
  Tx: TFDTransaction;
  Execucao: Integer;
  Repetir: Boolean;
begin
  Execucao := 0;
  repeat
    Inc(Execucao);
    Repetir := False;
    Tx := NovaTransacao;
    try
      Tx.StartTransaction;
      try
        if AUnidade(Tx) then
          Tx.Commit
        else
          Tx.Rollback;
      except
        on E: Exception do
        begin
          if Tx.Active then
            try
              Tx.Rollback;
            except
            end;
          if (Execucao < MAX_EXECUCOES) and ErroDeConcorrencia(E) then
            Repetir := True
          else
            raise;
        end;
      end;
    finally
      Tx.Free;
    end;

    if Repetir then
    begin
      TInterlocked.Increment(FRepeticoes);
      Sleep(Cardinal(20 + Random(80 * Execucao)));
    end;
  until not Repetir;
end;

initialization
  Randomize;
  GTravaDriver := TCriticalSection.Create;

finalization
  FreeAndNil(GDriverFB);
  FreeAndNil(GTravaDriver);

end.
