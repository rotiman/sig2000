unit Sig.Repo.Estoque;

interface

uses
  System.SysUtils,
  Data.DB, FireDAC.Stan.Param, FireDAC.Comp.Client;

type
  TSaldo = record
    ProdutoId: Integer;
    Fisico: Integer;
    Reservado: Integer;
    Existe: Boolean;
    function Disponivel: Integer;
  end;

  TTipoMovimento = (tmEntrada, tmSaida);

  TRepoEstoque = class
  public
    class function TravarSaldo(ATx: TFDTransaction; AProdutoId: Integer): TSaldo;
    class function LerSaldo(ATx: TFDTransaction; AProdutoId: Integer): TSaldo;
    class procedure InserirLinhaEstoque(ATx: TFDTransaction; AProdutoId: Integer);
    class procedure Reservar(ATx: TFDTransaction; AProdutoId, AQuantidade: Integer);
    class procedure GravarFisico(ATx: TFDTransaction; AProdutoId, ANovoFisico: Integer);
    class function InserirMovimento(ATx: TFDTransaction; AProdutoId: Integer;
      ATipo: TTipoMovimento; AQuantidade: Integer; const AMotivo: string;
      AFisicoAnterior, AFisicoPosterior: Integer): Integer;
  end;

const
  TIPO_MOVIMENTO_TEXTO: array[TTipoMovimento] of string = ('ENTRADA', 'SAIDA');

implementation

uses
  Sig.Banco;

function TSaldo.Disponivel: Integer;
begin
  Result := Fisico - Reservado;
end;

function LerLinha(Q: TFDQuery; AProdutoId: Integer): TSaldo;
begin
  Result := Default(TSaldo);
  Result.ProdutoId := AProdutoId;
  Q.ParamByName('ID').AsInteger := AProdutoId;
  Q.Open;
  Result.Existe := not Q.IsEmpty;
  if Result.Existe then
  begin
    Result.Fisico := Q.FieldByName('QTD_FISICA').AsInteger;
    Result.Reservado := Q.FieldByName('QTD_RESERVADA').AsInteger;
  end;
end;

class function TRepoEstoque.TravarSaldo(ATx: TFDTransaction; AProdutoId: Integer): TSaldo;
var
  Q: TFDQuery;
begin
  Q := NovaQuery(ATx,
    'SELECT QTD_FISICA, QTD_RESERVADA FROM ESTOQUE WHERE PRODUTO_ID = :ID WITH LOCK');
  try
    Result := LerLinha(Q, AProdutoId);
  finally
    Q.Free;
  end;
end;

class function TRepoEstoque.LerSaldo(ATx: TFDTransaction; AProdutoId: Integer): TSaldo;
var
  Q: TFDQuery;
begin
  Q := NovaQuery(ATx, 'SELECT QTD_FISICA, QTD_RESERVADA FROM ESTOQUE WHERE PRODUTO_ID = :ID');
  try
    Result := LerLinha(Q, AProdutoId);
  finally
    Q.Free;
  end;
end;

class procedure TRepoEstoque.InserirLinhaEstoque(ATx: TFDTransaction; AProdutoId: Integer);
var
  Q: TFDQuery;
begin
  Q := NovaQuery(ATx,
    'INSERT INTO ESTOQUE (PRODUTO_ID, QTD_FISICA, QTD_RESERVADA) VALUES (:ID, 0, 0)');
  try
    Q.ParamByName('ID').AsInteger := AProdutoId;
    Q.ExecSQL;
  finally
    Q.Free;
  end;
end;

class procedure TRepoEstoque.Reservar(ATx: TFDTransaction; AProdutoId, AQuantidade: Integer);
var
  Q: TFDQuery;
begin
  Q := NovaQuery(ATx,
    'UPDATE ESTOQUE SET QTD_RESERVADA = QTD_RESERVADA + :QTD WHERE PRODUTO_ID = :ID');
  try
    Q.ParamByName('QTD').AsInteger := AQuantidade;
    Q.ParamByName('ID').AsInteger := AProdutoId;
    Q.ExecSQL;
    if Q.RowsAffected <> 1 then
      raise Exception.CreateFmt('linha de estoque do produto %d não encontrada', [AProdutoId]);
  finally
    Q.Free;
  end;
end;

class procedure TRepoEstoque.GravarFisico(ATx: TFDTransaction; AProdutoId, ANovoFisico: Integer);
var
  Q: TFDQuery;
begin
  Q := NovaQuery(ATx, 'UPDATE ESTOQUE SET QTD_FISICA = :FISICO WHERE PRODUTO_ID = :ID');
  try
    Q.ParamByName('FISICO').AsInteger := ANovoFisico;
    Q.ParamByName('ID').AsInteger := AProdutoId;
    Q.ExecSQL;
    if Q.RowsAffected <> 1 then
      raise Exception.CreateFmt('linha de estoque do produto %d não encontrada', [AProdutoId]);
  finally
    Q.Free;
  end;
end;

class function TRepoEstoque.InserirMovimento(ATx: TFDTransaction; AProdutoId: Integer;
  ATipo: TTipoMovimento; AQuantidade: Integer; const AMotivo: string;
  AFisicoAnterior, AFisicoPosterior: Integer): Integer;
var
  Q: TFDQuery;
begin
  Result := GerarId(ATx, 'GEN_MOVIMENTO');
  Q := NovaQuery(ATx,
    'INSERT INTO MOVIMENTO_ESTOQUE (ID, PRODUTO_ID, DATA_HORA, TIPO, QUANTIDADE, MOTIVO, ' +
    'FISICO_ANTERIOR, FISICO_POSTERIOR) VALUES (:ID, :PRODUTO, CURRENT_TIMESTAMP, :TIPO, ' +
    ':QTD, :MOTIVO, :ANTERIOR, :POSTERIOR)');
  try
    Q.ParamByName('ID').AsInteger := Result;
    Q.ParamByName('PRODUTO').AsInteger := AProdutoId;
    Q.ParamByName('TIPO').AsString := TIPO_MOVIMENTO_TEXTO[ATipo];
    Q.ParamByName('QTD').AsInteger := AQuantidade;
    Q.ParamByName('MOTIVO').AsString := AMotivo;
    Q.ParamByName('ANTERIOR').AsInteger := AFisicoAnterior;
    Q.ParamByName('POSTERIOR').AsInteger := AFisicoPosterior;
    Q.ExecSQL;
  finally
    Q.Free;
  end;
end;

end.
