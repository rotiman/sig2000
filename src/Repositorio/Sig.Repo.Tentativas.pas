unit Sig.Repo.Tentativas;

interface

uses
  System.SysUtils,
  FireDAC.Comp.Client,
  Sig.Tipos;

type
  TTentativa = record
    Id: Integer;
    CodPedidoPortal: Integer;
    Inicio: TDateTime;
    Fim: TDateTime;
    Status: TStatusTentativa;
    Mensagem: string;
    OrigemId: Integer;
  end;

  TRepoTentativas = class
  public
    class function Inserir(ATx: TFDTransaction; ACodPedidoPortal, AOrigemId: Integer): Integer;
    class function Finalizar(ATx: TFDTransaction; ATentativaId: Integer;
      AStatus: TStatusTentativa; const AMensagem: string): Boolean;
    class function Buscar(ATx: TFDTransaction; ATentativaId: Integer;
      out ATentativa: TTentativa): Boolean;
  end;

implementation

uses
  Data.DB, FireDAC.Stan.Param,
  Sig.Banco, Sig.Mensagens;

class function TRepoTentativas.Inserir(ATx: TFDTransaction; ACodPedidoPortal,
  AOrigemId: Integer): Integer;
var
  Q: TFDQuery;
begin
  Result := GerarId(ATx, 'GEN_TENTATIVA');
  Q := NovaQuery(ATx,
    'INSERT INTO IMPORTACAO_TENTATIVA (ID, COD_PEDIDO_PORTAL, INICIO, STATUS, TENTATIVA_ORIGEM_ID) ' +
    'VALUES (:ID, :COD, CURRENT_TIMESTAMP, :STATUS, :ORIGEM)');
  try
    Q.ParamByName('ID').AsInteger := Result;
    Q.ParamByName('COD').AsInteger := ACodPedidoPortal;
    Q.ParamByName('STATUS').AsString := StatusParaTexto(stEmAndamento);
    Q.ParamByName('ORIGEM').DataType := ftInteger;
    if AOrigemId > 0 then
      Q.ParamByName('ORIGEM').AsInteger := AOrigemId
    else
      Q.ParamByName('ORIGEM').Clear;
    Q.ExecSQL;
  finally
    Q.Free;
  end;
end;

class function TRepoTentativas.Finalizar(ATx: TFDTransaction; ATentativaId: Integer;
  AStatus: TStatusTentativa; const AMensagem: string): Boolean;
var
  Q: TFDQuery;
begin
  Q := NovaQuery(ATx,
    'UPDATE IMPORTACAO_TENTATIVA SET FIM = CURRENT_TIMESTAMP, STATUS = :STATUS, ' +
    'MENSAGEM = :MENSAGEM WHERE ID = :ID AND STATUS = ''EM_ANDAMENTO''');
  try
    Q.ParamByName('STATUS').AsString := StatusParaTexto(AStatus);
    Q.ParamByName('MENSAGEM').AsString := LimitarMensagem(AMensagem);
    Q.ParamByName('ID').AsInteger := ATentativaId;
    Q.ExecSQL;
    Result := Q.RowsAffected = 1;
  finally
    Q.Free;
  end;
end;

class function TRepoTentativas.Buscar(ATx: TFDTransaction; ATentativaId: Integer;
  out ATentativa: TTentativa): Boolean;
var
  Q: TFDQuery;
begin
  ATentativa := Default(TTentativa);
  Q := NovaQuery(ATx,
    'SELECT ID, COD_PEDIDO_PORTAL, INICIO, FIM, STATUS, MENSAGEM, TENTATIVA_ORIGEM_ID ' +
    'FROM IMPORTACAO_TENTATIVA WHERE ID = :ID');
  try
    Q.ParamByName('ID').AsInteger := ATentativaId;
    Q.Open;
    Result := not Q.IsEmpty;
    if Result then
    begin
      ATentativa.Id := Q.FieldByName('ID').AsInteger;
      ATentativa.CodPedidoPortal := Q.FieldByName('COD_PEDIDO_PORTAL').AsInteger;
      ATentativa.Inicio := Q.FieldByName('INICIO').AsDateTime;
      if not Q.FieldByName('FIM').IsNull then
        ATentativa.Fim := Q.FieldByName('FIM').AsDateTime;
      TextoParaStatus(Q.FieldByName('STATUS').AsString, ATentativa.Status);
      ATentativa.Mensagem := Q.FieldByName('MENSAGEM').AsString;
      ATentativa.OrigemId := Q.FieldByName('TENTATIVA_ORIGEM_ID').AsInteger;
    end;
  finally
    Q.Free;
  end;
end;

end.
