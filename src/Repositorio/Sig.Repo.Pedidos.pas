unit Sig.Repo.Pedidos;

interface

uses
  System.SysUtils,
  Data.DB, FireDAC.Stan.Param, FireDAC.Comp.Client,
  Sig.Tipos;

type
  TRepoPedidos = class
  public
    class function BuscarIdPorCodPortal(ATx: TFDTransaction; ACodPortal: Integer): Integer;
    class function ProximoNumero(ATx: TFDTransaction): Integer;
    class function Inserir(ATx: TFDTransaction; ACodPortal, AClienteId: Integer;
      ATotalLiquido: Currency): Integer;
    class function InserirManual(ATx: TFDTransaction; AClienteId: Integer;
      ADataPedido: TDateTime; ATotalLiquido: Currency; const AObservacao: string): Integer;
    class procedure InserirItem(ATx: TFDTransaction; APedidoId, ASequencia, AProdutoId,
      AQuantidade: Integer; APrecoUnitario, ATotalLiquido: Currency);
    class procedure PreencherSituacaoNoErp(ATx: TFDTransaction;
      var APedidos: TArray<TResumoPedidoPortal>);
  end;

implementation

uses
  System.Generics.Collections,
  Sig.Banco;

class function TRepoPedidos.BuscarIdPorCodPortal(ATx: TFDTransaction; ACodPortal: Integer): Integer;
var
  Q: TFDQuery;
begin
  Q := NovaQuery(ATx, 'SELECT ID FROM PEDIDO WHERE COD_PORTAL = :COD');
  try
    Q.ParamByName('COD').AsInteger := ACodPortal;
    Q.Open;
    if Q.IsEmpty then
      Result := 0
    else
      Result := Q.Fields[0].AsInteger;
  finally
    Q.Free;
  end;
end;

class function TRepoPedidos.ProximoNumero(ATx: TFDTransaction): Integer;
var
  Q: TFDQuery;
begin
  Q := NovaQuery(ATx, 'SELECT GEN_ID(GEN_PEDIDO, 0) + 1 AS PROXIMO FROM RDB$DATABASE');
  try
    Q.Open;
    Result := Q.Fields[0].AsInteger;
  finally
    Q.Free;
  end;
end;

class function TRepoPedidos.Inserir(ATx: TFDTransaction; ACodPortal, AClienteId: Integer;
  ATotalLiquido: Currency): Integer;
var
  Q: TFDQuery;
begin
  Result := GerarId(ATx, 'GEN_PEDIDO');
  Q := NovaQuery(ATx,
    'INSERT INTO PEDIDO (ID, COD_PORTAL, CLIENTE_ID, DATA_IMPORTACAO, TOTAL_LIQUIDO, ORIGEM) ' +
    'VALUES (:ID, :COD, :CLIENTE, CURRENT_TIMESTAMP, :TOTAL, :ORIGEM)');
  try
    Q.ParamByName('ID').AsInteger := Result;
    Q.ParamByName('COD').AsInteger := ACodPortal;
    Q.ParamByName('CLIENTE').AsInteger := AClienteId;
    Q.ParamByName('TOTAL').AsCurrency := ATotalLiquido;
    Q.ParamByName('ORIGEM').AsString := ORIGEM_PEDIDO_TEXTO[opPortal];
    Q.ExecSQL;
  finally
    Q.Free;
  end;
end;

class function TRepoPedidos.InserirManual(ATx: TFDTransaction; AClienteId: Integer;
  ADataPedido: TDateTime; ATotalLiquido: Currency; const AObservacao: string): Integer;
var
  Q: TFDQuery;
  Obs: string;
begin
  Result := GerarId(ATx, 'GEN_PEDIDO');
  Obs := Trim(AObservacao);
  if ADataPedido > 0 then
    Q := NovaQuery(ATx,
      'INSERT INTO PEDIDO (ID, COD_PORTAL, CLIENTE_ID, DATA_IMPORTACAO, TOTAL_LIQUIDO, ' +
      'ORIGEM, OBSERVACAO) VALUES (:ID, NULL, :CLIENTE, :DATA, :TOTAL, :ORIGEM, :OBS)')
  else
    Q := NovaQuery(ATx,
      'INSERT INTO PEDIDO (ID, COD_PORTAL, CLIENTE_ID, DATA_IMPORTACAO, TOTAL_LIQUIDO, ' +
      'ORIGEM, OBSERVACAO) VALUES (:ID, NULL, :CLIENTE, CURRENT_TIMESTAMP, :TOTAL, :ORIGEM, :OBS)');
  try
    Q.ParamByName('ID').AsInteger := Result;
    Q.ParamByName('CLIENTE').AsInteger := AClienteId;
    if ADataPedido > 0 then
      Q.ParamByName('DATA').AsDateTime := ADataPedido;
    Q.ParamByName('TOTAL').AsCurrency := ATotalLiquido;
    Q.ParamByName('ORIGEM').AsString := ORIGEM_PEDIDO_TEXTO[opManual];
    Q.ParamByName('OBS').DataType := ftString;
    if Obs <> '' then
      Q.ParamByName('OBS').AsString := Obs
    else
      Q.ParamByName('OBS').Clear;
    Q.ExecSQL;
  finally
    Q.Free;
  end;
end;

class procedure TRepoPedidos.InserirItem(ATx: TFDTransaction; APedidoId, ASequencia,
  AProdutoId, AQuantidade: Integer; APrecoUnitario, ATotalLiquido: Currency);
var
  Q: TFDQuery;
begin
  Q := NovaQuery(ATx,
    'INSERT INTO PEDIDO_ITEM (PEDIDO_ID, SEQUENCIA, PRODUTO_ID, QUANTIDADE, ' +
    'PRECO_UNITARIO, TOTAL_LIQUIDO) VALUES (:PEDIDO, :SEQ, :PRODUTO, :QTD, :PRECO, :TOTAL)');
  try
    Q.ParamByName('PEDIDO').AsInteger := APedidoId;
    Q.ParamByName('SEQ').AsInteger := ASequencia;
    Q.ParamByName('PRODUTO').AsInteger := AProdutoId;
    Q.ParamByName('QTD').AsInteger := AQuantidade;
    Q.ParamByName('PRECO').AsCurrency := APrecoUnitario;
    Q.ParamByName('TOTAL').AsCurrency := ATotalLiquido;
    Q.ExecSQL;
  finally
    Q.Free;
  end;
end;

class procedure TRepoPedidos.PreencherSituacaoNoErp(ATx: TFDTransaction;
  var APedidos: TArray<TResumoPedidoPortal>);
var
  Q: TFDQuery;
  Vendas: TDictionary<Integer, Integer>;
  Ultimos: TDictionary<Integer, string>;
  I, Id: Integer;
  Status: string;
begin
  Vendas := TDictionary<Integer, Integer>.Create;
  Ultimos := TDictionary<Integer, string>.Create;
  try
    Q := NovaQuery(ATx, 'SELECT COD_PORTAL, ID FROM PEDIDO WHERE COD_PORTAL IS NOT NULL');
    try
      Q.Open;
      while not Q.Eof do
      begin
        Vendas.AddOrSetValue(Q.Fields[0].AsInteger, Q.Fields[1].AsInteger);
        Q.Next;
      end;
    finally
      Q.Free;
    end;

    Q := NovaQuery(ATx,
      'SELECT T.COD_PEDIDO_PORTAL, T.STATUS FROM IMPORTACAO_TENTATIVA T ' +
      'JOIN (SELECT COD_PEDIDO_PORTAL, MAX(ID) AS ULTIMA FROM IMPORTACAO_TENTATIVA ' +
      'GROUP BY COD_PEDIDO_PORTAL) U ON U.ULTIMA = T.ID');
    try
      Q.Open;
      while not Q.Eof do
      begin
        Ultimos.AddOrSetValue(Q.Fields[0].AsInteger, Trim(Q.Fields[1].AsString));
        Q.Next;
      end;
    finally
      Q.Free;
    end;

    for I := 0 to High(APedidos) do
    begin
      if Vendas.TryGetValue(APedidos[I].Numero, Id) then
        APedidos[I].PedidoId := Id
      else
        APedidos[I].PedidoId := 0;
      if Ultimos.TryGetValue(APedidos[I].Numero, Status) then
        APedidos[I].UltimoStatus := Status
      else
        APedidos[I].UltimoStatus := '';
    end;
  finally
    Ultimos.Free;
    Vendas.Free;
  end;
end;

end.
