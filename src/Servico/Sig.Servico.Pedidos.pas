unit Sig.Servico.Pedidos;

interface

uses
  System.SysUtils,
  Sig.Tipos, Sig.Banco, Sig.Repo.Cadastros;

const
  TAMANHO_MAXIMO_OBSERVACAO = 500;

type
  TServicoPedidos = class
  private
    FBanco: TBanco;
    FGanchoAntesDeConfirmar: TProc<Integer>;
  public
    constructor Create(ABanco: TBanco);

    function ProximoNumeroPedido: Integer;
    function ListarClientes: TArray<TClienteErp>;
    function ConsultarProdutosEstoque(const AFiltro: string = ''): TArray<TProdutoEstoque>;
    function ConsultarDisponivelProduto(AProdutoId: Integer; out ADisponivel: Integer): Boolean;

    function IncluirManual(const APedido: TPedidoManual): TResultadoPedidoManual;

    property GanchoAntesDeConfirmar: TProc<Integer> read FGanchoAntesDeConfirmar
      write FGanchoAntesDeConfirmar;
  end;

implementation

uses
  System.Generics.Collections, System.Generics.Defaults,
  FireDAC.Comp.Client,
  Sig.Mensagens, Sig.Repo.Estoque, Sig.Repo.Pedidos;

type
  TReservaManual = record
    Produto: TProdutoErp;
    Quantidade: Integer;
  end;

constructor TServicoPedidos.Create(ABanco: TBanco);
begin
  inherited Create;
  FBanco := ABanco;
end;

function TServicoPedidos.ProximoNumeroPedido: Integer;
var
  Proximo: Integer;
begin
  Proximo := 1;
  FBanco.Executar(
    function(ATx: TFDTransaction): Boolean
    begin
      Proximo := TRepoPedidos.ProximoNumero(ATx);
      Result := True;
    end);
  Result := Proximo;
end;

function TServicoPedidos.ListarClientes: TArray<TClienteErp>;
var
  Clientes: TArray<TClienteErp>;
begin
  Clientes := nil;
  FBanco.Executar(
    function(ATx: TFDTransaction): Boolean
    begin
      Clientes := TRepoCadastros.ListarClientes(ATx);
      Result := True;
    end);
  Result := Clientes;
end;

function TServicoPedidos.ConsultarProdutosEstoque(const AFiltro: string): TArray<TProdutoEstoque>;
var
  Produtos: TArray<TProdutoEstoque>;
  Filtro: string;
begin
  Produtos := nil;
  Filtro := AFiltro;
  FBanco.Executar(
    function(ATx: TFDTransaction): Boolean
    begin
      Produtos := TRepoCadastros.ConsultarProdutosEstoque(ATx, Filtro);
      Result := True;
    end);
  Result := Produtos;
end;

function TServicoPedidos.ConsultarDisponivelProduto(AProdutoId: Integer;
  out ADisponivel: Integer): Boolean;
var
  Existe: Boolean;
  Disponivel: Integer;
begin
  ADisponivel := 0;
  if AProdutoId <= 0 then
    Exit(False);

  Existe := False;
  Disponivel := 0;
  FBanco.Executar(
    function(ATx: TFDTransaction): Boolean
    var
      Saldo: TSaldo;
    begin
      Saldo := TRepoEstoque.LerSaldo(ATx, AProdutoId);
      Existe := Saldo.Existe;
      Disponivel := Saldo.Disponivel;
      Result := True;
    end);

  ADisponivel := Disponivel;
  Result := Existe;
end;

function FormatarFaltasManual(const AFaltas: TArray<TFaltaEstoque>): string;
var
  I: Integer;
  F: TFaltaEstoque;
begin
  Result := 'Estoque insuficiente para gravar o pedido.';
  for I := 0 to High(AFaltas) do
  begin
    F := AFaltas[I];
    if I > 0 then
      Result := Result + ';';
    Result := Result + Format(' Produto %d (%s): solicitado %d, disponível %d',
      [F.ProdutoId, F.Descricao, F.Solicitado, F.Disponivel]);
    if F.SemLinhaEstoque then
      Result := Result + ' (sem registro de estoque)';
  end;
  Result := Result + '. Nenhuma reserva foi realizada.';
end;

function TServicoPedidos.IncluirManual(const APedido: TPedidoManual): TResultadoPedidoManual;
var
  Pedido: TPedidoManual;
  Resultado: TResultadoPedidoManual;
  Gancho: TProc<Integer>;
  Vistos: TDictionary<Integer, Boolean>;
  Item: TItemPedidoManual;
  Obs: string;
begin
  if APedido.ClienteId <= 0 then
    raise EValidacao.Create('Selecione um cliente para o pedido.');
  if Length(APedido.Itens) = 0 then
    raise EValidacao.Create('Adicione pelo menos um produto ao pedido.');

  Obs := Trim(APedido.Observacao);
  if Length(Obs) > TAMANHO_MAXIMO_OBSERVACAO then
    raise EValidacao.CreateFmt('A observação pode ter no máximo %d caracteres.',
      [TAMANHO_MAXIMO_OBSERVACAO]);

  Vistos := TDictionary<Integer, Boolean>.Create;
  try
    for Item in APedido.Itens do
    begin
      if Item.ProdutoId <= 0 then
        raise EValidacao.Create('Informe um produto válido.');
      if Item.Quantidade <= 0 then
        raise EValidacao.Create('A quantidade de cada produto deve ser um inteiro positivo.');
      if Item.PrecoUnitario < 0 then
        raise EValidacao.Create('O preço unitário não pode ser negativo.');
      if Vistos.ContainsKey(Item.ProdutoId) then
        raise EValidacao.CreateFmt(
          'O produto %d foi informado mais de uma vez. Atualize a quantidade na mesma linha.',
          [Item.ProdutoId]);
      Vistos.Add(Item.ProdutoId, True);
    end;
  finally
    Vistos.Free;
  end;

  Pedido := APedido;
  Pedido.Observacao := Obs;
  Gancho := FGanchoAntesDeConfirmar;
  Resultado := Default(TResultadoPedidoManual);

  FBanco.Executar(
    function(ATx: TFDTransaction): Boolean
    var
      Cliente: TClienteErp;
      Produtos: TDictionary<Integer, TProdutoErp>;
      Reservas: TList<TReservaManual>;
      Ordem: TArray<TReservaManual>;
      Faltas: TList<TFaltaEstoque>;
      Prod: TProdutoErp;
      Res: TReservaManual;
      Saldo: TSaldo;
      Falta: TFaltaEstoque;
      It: TItemPedidoManual;
      I, PedidoId: Integer;
      PrecoUnit, TotalItem, TotalPedido: Currency;
    begin
      Resultado := Default(TResultadoPedidoManual);

      if not TRepoCadastros.ClientePorId(ATx, Pedido.ClienteId, Cliente) then
      begin
        Resultado.Gravado := False;
        Resultado.Mensagem := Format('Cliente %d não encontrado no cadastro.', [Pedido.ClienteId]);
        Exit(False);
      end;

      Produtos := TDictionary<Integer, TProdutoErp>.Create;
      Reservas := TList<TReservaManual>.Create;
      Faltas := TList<TFaltaEstoque>.Create;
      try
        for It in Pedido.Itens do
        begin
          if not TRepoCadastros.ProdutoPorId(ATx, It.ProdutoId, Prod) then
          begin
            Resultado.Gravado := False;
            Resultado.Mensagem := Format('Produto %d não encontrado no cadastro.', [It.ProdutoId]);
            Exit(False);
          end;
          Produtos.Add(Prod.Id, Prod);
          Res.Produto := Prod;
          Res.Quantidade := It.Quantidade;
          Reservas.Add(Res);
        end;

        // Trava o estoque em ordem crescente de ID de produto para evitar deadlock.
        Ordem := Reservas.ToArray;
        TArray.Sort<TReservaManual>(Ordem, TComparer<TReservaManual>.Construct(
          function(const A, B: TReservaManual): Integer
          begin
            Result := A.Produto.Id - B.Produto.Id;
          end));

        for Res in Ordem do
        begin
          Saldo := TRepoEstoque.TravarSaldo(ATx, Res.Produto.Id);
          if (not Saldo.Existe) or (Saldo.Disponivel < Res.Quantidade) then
          begin
            Falta := Default(TFaltaEstoque);
            Falta.ProdutoId := Res.Produto.Id;
            Falta.ProdutoPortal := Res.Produto.CodPortal;
            Falta.Descricao := Res.Produto.Descricao;
            Falta.Solicitado := Res.Quantidade;
            Falta.Disponivel := Saldo.Disponivel;
            Falta.SemLinhaEstoque := not Saldo.Existe;
            Faltas.Add(Falta);
          end;
        end;

        if Faltas.Count > 0 then
        begin
          Resultado.Gravado := False;
          Resultado.Mensagem := FormatarFaltasManual(Faltas.ToArray);
          Exit(False);
        end;

        TotalPedido := 0;
        for It in Pedido.Itens do
        begin
          PrecoUnit := ArredondarMoeda(It.PrecoUnitario);
          TotalItem := ArredondarMoeda(It.Quantidade * PrecoUnit);
          TotalPedido := TotalPedido + TotalItem;
        end;
        TotalPedido := ArredondarMoeda(TotalPedido);

        PedidoId := TRepoPedidos.InserirManual(ATx, Cliente.Id, Pedido.DataPedido,
          TotalPedido, Pedido.Observacao);

        for I := 0 to High(Pedido.Itens) do
        begin
          It := Pedido.Itens[I];
          PrecoUnit := ArredondarMoeda(It.PrecoUnitario);
          TotalItem := ArredondarMoeda(It.Quantidade * PrecoUnit);
          TRepoPedidos.InserirItem(ATx, PedidoId, I + 1, It.ProdutoId,
            It.Quantidade, PrecoUnit, TotalItem);
        end;

        for Res in Ordem do
          TRepoEstoque.Reservar(ATx, Res.Produto.Id, Res.Quantidade);

        if Assigned(Gancho) then
          Gancho(PedidoId);

        Resultado.Gravado := True;
        Resultado.PedidoId := PedidoId;
        Resultado.TotalLiquido := TotalPedido;
        if Length(Pedido.Itens) = 1 then
          Resultado.Mensagem := Format(
            'Pedido manual %d gravado com sucesso (1 item, total %s). Reservas de estoque confirmadas.',
            [PedidoId, FormatarMoeda(TotalPedido)])
        else
          Resultado.Mensagem := Format(
            'Pedido manual %d gravado com sucesso (%d itens, total %s). Reservas de estoque confirmadas.',
            [PedidoId, Length(Pedido.Itens), FormatarMoeda(TotalPedido)]);
        Result := True;
      finally
        Faltas.Free;
        Reservas.Free;
        Produtos.Free;
      end;
    end);

  Result := Resultado;
end;

end.
