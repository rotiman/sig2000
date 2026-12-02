unit Sig.Repo.Cadastros;

interface

uses
  System.SysUtils,
  Data.DB, FireDAC.Stan.Param, FireDAC.Comp.Client;

type
  TClienteErp = record
    Id: Integer;
    CodPortal: Integer;
    Nome: string;
  end;

  TProdutoErp = record
    Id: Integer;
    CodPortal: Integer;
    Descricao: string;
  end;

  TProdutoEstoque = record
    Id: Integer;
    CodPortal: Integer;
    Descricao: string;
    QtdFisica: Integer;
    QtdReservada: Integer;
    PrecoUnitario: Currency;
    function Disponivel: Integer;
  end;

  TRepoCadastros = class
  public
    class function ClientePorCodPortal(ATx: TFDTransaction; ACodPortal: Integer;
      out ACliente: TClienteErp): Boolean;
    class function ClientePorId(ATx: TFDTransaction; AId: Integer;
      out ACliente: TClienteErp): Boolean;
    class function TravarClientePorId(ATx: TFDTransaction; AId: Integer;
      out ACliente: TClienteErp): Boolean;
    class function ListarClientes(ATx: TFDTransaction): TArray<TClienteErp>;
    class function ProdutoPorCodPortal(ATx: TFDTransaction; ACodPortal: Integer;
      out AProduto: TProdutoErp): Boolean;
    class function ProdutoPorId(ATx: TFDTransaction; AId: Integer;
      out AProduto: TProdutoErp): Boolean;
    class function ConsultarProdutosEstoque(ATx: TFDTransaction;
      const AFiltro: string): TArray<TProdutoEstoque>;
    class function InserirCliente(ATx: TFDTransaction; ACodPortal: Integer;
      const ANome: string): Integer;
    class function AtualizarCliente(ATx: TFDTransaction; AId, ACodPortal: Integer;
      const ANome: string): Boolean;
    class function ClientePossuiPedidos(ATx: TFDTransaction; AClienteId: Integer): Boolean;
    class function ExcluirCliente(ATx: TFDTransaction; AId: Integer): Boolean;
  end;

implementation

uses
  System.Generics.Collections,
  Sig.Banco;

function TProdutoEstoque.Disponivel: Integer;
begin
  Result := QtdFisica - QtdReservada;
end;

function LerCliente(Q: TFDQuery; out ACliente: TClienteErp): Boolean;
begin
  ACliente := Default(TClienteErp);
  Q.Open;
  Result := not Q.IsEmpty;
  if Result then
  begin
    ACliente.Id := Q.FieldByName('ID').AsInteger;
    ACliente.CodPortal := Q.FieldByName('COD_PORTAL').AsInteger;
    ACliente.Nome := Q.FieldByName('NOME').AsString;
  end;
end;

class function TRepoCadastros.ClientePorCodPortal(ATx: TFDTransaction; ACodPortal: Integer;
  out ACliente: TClienteErp): Boolean;
var
  Q: TFDQuery;
begin
  Q := NovaQuery(ATx, 'SELECT ID, COD_PORTAL, NOME FROM CLIENTE WHERE COD_PORTAL = :COD');
  try
    Q.ParamByName('COD').AsInteger := ACodPortal;
    Result := LerCliente(Q, ACliente);
  finally
    Q.Free;
  end;
end;

class function TRepoCadastros.ClientePorId(ATx: TFDTransaction; AId: Integer;
  out ACliente: TClienteErp): Boolean;
var
  Q: TFDQuery;
begin
  Q := NovaQuery(ATx, 'SELECT ID, COD_PORTAL, NOME FROM CLIENTE WHERE ID = :ID');
  try
    Q.ParamByName('ID').AsInteger := AId;
    Result := LerCliente(Q, ACliente);
  finally
    Q.Free;
  end;
end;

class function TRepoCadastros.TravarClientePorId(ATx: TFDTransaction; AId: Integer;
  out ACliente: TClienteErp): Boolean;
var
  Q: TFDQuery;
begin
  Q := NovaQuery(ATx, 'SELECT ID, COD_PORTAL, NOME FROM CLIENTE WHERE ID = :ID WITH LOCK');
  try
    Q.ParamByName('ID').AsInteger := AId;
    Result := LerCliente(Q, ACliente);
  finally
    Q.Free;
  end;
end;

class function TRepoCadastros.ListarClientes(ATx: TFDTransaction): TArray<TClienteErp>;
var
  Q: TFDQuery;
  Lista: TList<TClienteErp>;
  Cliente: TClienteErp;
begin
  Lista := TList<TClienteErp>.Create;
  Q := NovaQuery(ATx, 'SELECT ID, COD_PORTAL, NOME FROM CLIENTE ORDER BY NOME, ID');
  try
    Q.Open;
    while not Q.Eof do
    begin
      Cliente.Id := Q.FieldByName('ID').AsInteger;
      Cliente.CodPortal := Q.FieldByName('COD_PORTAL').AsInteger;
      Cliente.Nome := Q.FieldByName('NOME').AsString;
      Lista.Add(Cliente);
      Q.Next;
    end;
    Result := Lista.ToArray;
  finally
    Q.Free;
    Lista.Free;
  end;
end;

function LerProduto(Q: TFDQuery; out AProduto: TProdutoErp): Boolean;
begin
  AProduto := Default(TProdutoErp);
  Q.Open;
  Result := not Q.IsEmpty;
  if Result then
  begin
    AProduto.Id := Q.FieldByName('ID').AsInteger;
    AProduto.CodPortal := Q.FieldByName('COD_PORTAL').AsInteger;
    AProduto.Descricao := Q.FieldByName('DESCRICAO').AsString;
  end;
end;

class function TRepoCadastros.ProdutoPorCodPortal(ATx: TFDTransaction; ACodPortal: Integer;
  out AProduto: TProdutoErp): Boolean;
var
  Q: TFDQuery;
begin
  Q := NovaQuery(ATx, 'SELECT ID, COD_PORTAL, DESCRICAO FROM PRODUTO WHERE COD_PORTAL = :COD');
  try
    Q.ParamByName('COD').AsInteger := ACodPortal;
    Result := LerProduto(Q, AProduto);
  finally
    Q.Free;
  end;
end;

class function TRepoCadastros.ProdutoPorId(ATx: TFDTransaction; AId: Integer;
  out AProduto: TProdutoErp): Boolean;
var
  Q: TFDQuery;
begin
  Q := NovaQuery(ATx, 'SELECT ID, COD_PORTAL, DESCRICAO FROM PRODUTO WHERE ID = :ID');
  try
    Q.ParamByName('ID').AsInteger := AId;
    Result := LerProduto(Q, AProduto);
  finally
    Q.Free;
  end;
end;

class function TRepoCadastros.ConsultarProdutosEstoque(ATx: TFDTransaction;
  const AFiltro: string): TArray<TProdutoEstoque>;
const
  SQL_BASE =
    'SELECT P.ID, P.COD_PORTAL, P.DESCRICAO, E.QTD_FISICA, E.QTD_RESERVADA, ' +
    'COALESCE((SELECT FIRST 1 I.PRECO_UNITARIO FROM PEDIDO_ITEM I ' +
    'WHERE I.PRODUTO_ID = P.ID ORDER BY I.PEDIDO_ID DESC, I.SEQUENCIA DESC), 0) AS PRECO_UNITARIO ' +
    'FROM PRODUTO P JOIN ESTOQUE E ON E.PRODUTO_ID = P.ID ';
var
  Filtro: string;
  Numero: Integer;
  Q: TFDQuery;
  Lista: TList<TProdutoEstoque>;
  Item: TProdutoEstoque;
begin
  Filtro := Trim(AFiltro);
  Lista := TList<TProdutoEstoque>.Create;
  try
    if Filtro = '' then
      Q := NovaQuery(ATx, SQL_BASE + 'ORDER BY P.ID')
    else if TryStrToInt(Filtro, Numero) then
    begin
      Q := NovaQuery(ATx, SQL_BASE +
        'WHERE P.ID = :N OR P.COD_PORTAL = :N OR P.DESCRICAO CONTAINING :T ORDER BY P.ID');
      Q.ParamByName('N').AsInteger := Numero;
      Q.ParamByName('T').AsString := Filtro;
    end
    else
    begin
      Q := NovaQuery(ATx, SQL_BASE + 'WHERE P.DESCRICAO CONTAINING :T ORDER BY P.ID');
      Q.ParamByName('T').AsString := Filtro;
    end;
    try
      Q.Open;
      while not Q.Eof do
      begin
        Item.Id := Q.FieldByName('ID').AsInteger;
        Item.CodPortal := Q.FieldByName('COD_PORTAL').AsInteger;
        Item.Descricao := Q.FieldByName('DESCRICAO').AsString;
        Item.QtdFisica := Q.FieldByName('QTD_FISICA').AsInteger;
        Item.QtdReservada := Q.FieldByName('QTD_RESERVADA').AsInteger;
        Item.PrecoUnitario := Q.FieldByName('PRECO_UNITARIO').AsCurrency;
        Lista.Add(Item);
        Q.Next;
      end;
      Result := Lista.ToArray;
    finally
      Q.Free;
    end;
  finally
    Lista.Free;
  end;
end;

class function TRepoCadastros.InserirCliente(ATx: TFDTransaction; ACodPortal: Integer;
  const ANome: string): Integer;
var
  Q: TFDQuery;
begin
  Q := NovaQuery(ATx, 'SELECT COALESCE(MAX(ID), 1000) + 1 FROM CLIENTE');
  try
    Q.Open;
    Result := Q.Fields[0].AsInteger;
  finally
    Q.Free;
  end;

  Q := NovaQuery(ATx, 'INSERT INTO CLIENTE (ID, COD_PORTAL, NOME) VALUES (:ID, :COD, :NOME)');
  try
    Q.ParamByName('ID').AsInteger := Result;
    Q.ParamByName('COD').AsInteger := ACodPortal;
    Q.ParamByName('NOME').AsString := ANome;
    Q.ExecSQL;
  finally
    Q.Free;
  end;
end;

class function TRepoCadastros.AtualizarCliente(ATx: TFDTransaction; AId, ACodPortal: Integer;
  const ANome: string): Boolean;
var
  Q: TFDQuery;
begin
  Q := NovaQuery(ATx, 'UPDATE CLIENTE SET COD_PORTAL = :COD, NOME = :NOME WHERE ID = :ID');
  try
    Q.ParamByName('COD').AsInteger := ACodPortal;
    Q.ParamByName('NOME').AsString := ANome;
    Q.ParamByName('ID').AsInteger := AId;
    Q.ExecSQL;
    Result := Q.RowsAffected = 1;
  finally
    Q.Free;
  end;
end;

class function TRepoCadastros.ClientePossuiPedidos(ATx: TFDTransaction;
  AClienteId: Integer): Boolean;
var
  Q: TFDQuery;
begin
  Q := NovaQuery(ATx, 'SELECT FIRST 1 1 FROM PEDIDO WHERE CLIENTE_ID = :ID');
  try
    Q.ParamByName('ID').AsInteger := AClienteId;
    Q.Open;
    Result := not Q.IsEmpty;
  finally
    Q.Free;
  end;
end;

class function TRepoCadastros.ExcluirCliente(ATx: TFDTransaction; AId: Integer): Boolean;
var
  Q: TFDQuery;
begin
  Q := NovaQuery(ATx, 'DELETE FROM CLIENTE WHERE ID = :ID');
  try
    Q.ParamByName('ID').AsInteger := AId;
    Q.ExecSQL;
    Result := Q.RowsAffected = 1;
  finally
    Q.Free;
  end;
end;

end.
