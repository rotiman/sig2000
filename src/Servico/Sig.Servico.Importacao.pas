unit Sig.Servico.Importacao;

interface

uses
  System.SysUtils,
  Sig.Tipos, Sig.Banco;

type
  TServicoImportacao = class
  private
    FBanco: TBanco;
    FPortal: IPortalPedidos;
    FGanchoAntesDeConfirmar: TProc<Integer>;
    function Processar(ANumero, AOrigemId: Integer): TResultadoImportacao;
    function GravarVenda(ATentativaId: Integer; const APedido: TPedidoPortal): TResultadoImportacao;
    procedure FinalizarIsolado(ATentativaId: Integer; AStatus: TStatusTentativa;
      const AMensagem: string);
  public
    constructor Create(ABanco: TBanco; const APortal: IPortalPedidos);

    function Importar(ANumero: Integer): TResultadoImportacao;
    function TentarNovamente(ATentativaOrigemId: Integer): TResultadoImportacao;
    function ListarPedidosDoPortal: TListaPortal;

    property GanchoAntesDeConfirmar: TProc<Integer> read FGanchoAntesDeConfirmar
      write FGanchoAntesDeConfirmar;
  end;

implementation

uses
  System.Generics.Collections, System.Generics.Defaults,
  FireDAC.Comp.Client,
  Sig.Mensagens, Sig.Repo.Tentativas, Sig.Repo.Pedidos, Sig.Repo.Cadastros, Sig.Repo.Estoque;

type
  TReservaProduto = record
    Produto: TProdutoErp;
    Quantidade: Integer;
  end;

constructor TServicoImportacao.Create(ABanco: TBanco; const APortal: IPortalPedidos);
begin
  inherited Create;
  FBanco := ABanco;
  FPortal := APortal;
end;

function TServicoImportacao.Importar(ANumero: Integer): TResultadoImportacao;
begin
  if ANumero <= 0 then
    raise EValidacao.Create('Informe o número do pedido: um inteiro positivo.');
  Result := Processar(ANumero, 0);
end;

function TServicoImportacao.TentarNovamente(ATentativaOrigemId: Integer): TResultadoImportacao;
var
  Origem: TTentativa;
  Achou: Boolean;
begin
  Achou := False;
  FBanco.Executar(
    function(ATx: TFDTransaction): Boolean
    begin
      Achou := TRepoTentativas.Buscar(ATx, ATentativaOrigemId, Origem);
      Result := True;
    end);

  if not Achou then
    raise EValidacao.CreateFmt('Tentativa %d não encontrada.', [ATentativaOrigemId]);
  if not StatusPermiteNovaTentativa(Origem.Status) then
    raise EValidacao.CreateFmt(
      'A tentativa %d está como %s. Só tentativas encerradas com falha ou rejeição ' +
      'podem ser reprocessadas.', [Origem.Id, StatusParaTexto(Origem.Status)]);

  Result := Processar(Origem.CodPedidoPortal, Origem.Id);
end;

function TServicoImportacao.ListarPedidosDoPortal: TListaPortal;
var
  Lista: TListaPortal;
begin
  Lista := FPortal.ListarPedidos;
  if Lista.Situacao = scSucesso then
    FBanco.Executar(
      function(ATx: TFDTransaction): Boolean
      begin
        TRepoPedidos.PreencherSituacaoNoErp(ATx, Lista.Pedidos);
        Result := True;
      end);
  Result := Lista;
end;

procedure TServicoImportacao.FinalizarIsolado(ATentativaId: Integer;
  AStatus: TStatusTentativa; const AMensagem: string);
begin
  FBanco.Executar(
    function(ATx: TFDTransaction): Boolean
    begin
      TRepoTentativas.Finalizar(ATx, ATentativaId, AStatus, AMensagem);
      Result := True;
    end);
end;

function TServicoImportacao.Processar(ANumero, AOrigemId: Integer): TResultadoImportacao;
var
  TentativaId, PedidoExistente: Integer;
  Consulta: TConsultaPortal;
  Status: TStatusTentativa;
  Mensagem: string;
begin
  TentativaId := 0;
  FBanco.Executar(
    function(ATx: TFDTransaction): Boolean
    begin
      TentativaId := TRepoTentativas.Inserir(ATx, ANumero, AOrigemId);
      Result := True;
    end);

  Result := Default(TResultadoImportacao);
  Result.TentativaId := TentativaId;

  PedidoExistente := 0;
  Mensagem := '';
  FBanco.Executar(
    function(ATx: TFDTransaction): Boolean
    begin
      PedidoExistente := TRepoPedidos.BuscarIdPorCodPortal(ATx, ANumero);
      if PedidoExistente > 0 then
      begin
        Mensagem := MsgJaImportado(ANumero, PedidoExistente);
        TRepoTentativas.Finalizar(ATx, TentativaId, stJaImportado, Mensagem);
      end;
      Result := True;
    end);
  if PedidoExistente > 0 then
  begin
    Result.Status := stJaImportado;
    Result.Mensagem := Mensagem;
    Result.PedidoId := PedidoExistente;
    Exit;
  end;

  try
    Consulta := FPortal.ConsultarPedido(ANumero);
  except
    on E: Exception do
    begin
      Consulta := Default(TConsultaPortal);
      Consulta.Situacao := scFalhaApi;
      Consulta.Detalhe := 'erro inesperado na comunicação (' + E.Message + ')';
    end;
  end;

  case Consulta.Situacao of
    scSucesso:
      Exit(GravarVenda(TentativaId, Consulta.Pedido));
    scNaoEncontrado:
      begin
        Status := stNaoEncontrado;
        Mensagem := MsgNaoEncontrado(ANumero, Consulta.Detalhe);
      end;
    scFalhaAutenticacao:
      begin
        Status := stFalhaAutenticacao;
        Mensagem := MsgFalhaAutenticacao(ANumero, Consulta.Detalhe);
      end;
  else
    Status := stFalhaApi;
    Mensagem := MsgFalhaApi(ANumero, Consulta.Detalhe);
  end;

  FinalizarIsolado(TentativaId, Status, Mensagem);
  Result.Status := Status;
  Result.Mensagem := Mensagem;
end;

function TServicoImportacao.GravarVenda(ATentativaId: Integer;
  const APedido: TPedidoPortal): TResultadoImportacao;
var
  Pedido: TPedidoPortal;
  Resultado: TResultadoImportacao;
  Operacao: string;
  Gancho: TProc<Integer>;
begin
  Pedido := APedido;
  Gancho := FGanchoAntesDeConfirmar;
  Operacao := 'iniciar a transação da venda';
  Resultado := Default(TResultadoImportacao);
  Resultado.TentativaId := ATentativaId;

  try
    FBanco.Executar(
      function(ATx: TFDTransaction): Boolean
      var
        Cliente: TClienteErp;
        ClienteOk: Boolean;
        Produtos: TDictionary<Integer, TProdutoErp>;
        Ausentes: TList<Integer>;
        Reservas: TDictionary<Integer, TReservaProduto>;
        Ordem: TArray<TReservaProduto>;
        Faltas: TList<TFaltaEstoque>;
        Item: TItemPortal;
        Produto: TProdutoErp;
        Reserva: TReservaProduto;
        Saldo: TSaldo;
        Falta: TFaltaEstoque;
        PedidoExistente, PedidoId: Integer;
      begin
        Result := True;
        Resultado := Default(TResultadoImportacao);
        Resultado.TentativaId := ATentativaId;

        Operacao := 'verificar se o pedido já foi importado';
        PedidoExistente := TRepoPedidos.BuscarIdPorCodPortal(ATx, Pedido.Numero);
        if PedidoExistente > 0 then
        begin
          Resultado.Status := stJaImportado;
          Resultado.PedidoId := PedidoExistente;
          Resultado.Mensagem := MsgJaImportado(Pedido.Numero, PedidoExistente);
          Operacao := 'registrar o resultado da tentativa';
          TRepoTentativas.Finalizar(ATx, ATentativaId, stJaImportado, Resultado.Mensagem);
          Exit;
        end;

        Produtos := TDictionary<Integer, TProdutoErp>.Create;
        Ausentes := TList<Integer>.Create;
        Reservas := TDictionary<Integer, TReservaProduto>.Create;
        Faltas := TList<TFaltaEstoque>.Create;
        try
          Operacao := 'localizar o cliente e os produtos';
          ClienteOk := TRepoCadastros.ClientePorCodPortal(ATx, Pedido.ClientePortal, Cliente);
          for Item in Pedido.Itens do
            if not Produtos.ContainsKey(Item.ProdutoPortal) and
               not Ausentes.Contains(Item.ProdutoPortal) then
            begin
              if TRepoCadastros.ProdutoPorCodPortal(ATx, Item.ProdutoPortal, Produto) then
                Produtos.Add(Item.ProdutoPortal, Produto)
              else
                Ausentes.Add(Item.ProdutoPortal);
            end;

          if not ClienteOk or (Ausentes.Count > 0) then
          begin
            Resultado.Status := stRejeitadoCadastro;
            if not ClienteOk then
              Resultado.ClientePortalAusente := Pedido.ClientePortal;
            Resultado.Mensagem := MsgRejeitadoCadastro(Pedido.Numero,
              Resultado.ClientePortalAusente, Ausentes.ToArray);
            Operacao := 'registrar o resultado da tentativa';
            TRepoTentativas.Finalizar(ATx, ATentativaId, stRejeitadoCadastro, Resultado.Mensagem);
            Exit;
          end;

          for Item in Pedido.Itens do
          begin
            Produto := Produtos[Item.ProdutoPortal];
            if Reservas.TryGetValue(Produto.Id, Reserva) then
              Inc(Reserva.Quantidade, Item.Quantidade)
            else
            begin
              Reserva.Produto := Produto;
              Reserva.Quantidade := Item.Quantidade;
            end;
            Reservas.AddOrSetValue(Produto.Id, Reserva);
          end;

          Ordem := Reservas.Values.ToArray;
          TArray.Sort<TReservaProduto>(Ordem, TComparer<TReservaProduto>.Construct(
            function(const A, B: TReservaProduto): Integer
            begin
              Result := A.Produto.Id - B.Produto.Id;
            end));

          Operacao := 'travar e conferir o estoque';
          for Reserva in Ordem do
          begin
            Saldo := TRepoEstoque.TravarSaldo(ATx, Reserva.Produto.Id);
            if Saldo.Disponivel < Reserva.Quantidade then
            begin
              Falta := Default(TFaltaEstoque);
              Falta.ProdutoId := Reserva.Produto.Id;
              Falta.ProdutoPortal := Reserva.Produto.CodPortal;
              Falta.Descricao := Reserva.Produto.Descricao;
              Falta.Solicitado := Reserva.Quantidade;
              Falta.Disponivel := Saldo.Disponivel;
              Falta.SemLinhaEstoque := not Saldo.Existe;
              Faltas.Add(Falta);
            end;
          end;

          if Faltas.Count > 0 then
          begin
            Resultado.Status := stEstoqueInsuficiente;
            Resultado.Mensagem := MsgEstoqueInsuficiente(Pedido.Numero, Faltas.ToArray);
            Operacao := 'registrar o resultado da tentativa';
            TRepoTentativas.Finalizar(ATx, ATentativaId, stEstoqueInsuficiente, Resultado.Mensagem);
            Exit;
          end;

          Operacao := 'gravar o cabeçalho da venda';
          PedidoId := TRepoPedidos.Inserir(ATx, Pedido.Numero, Cliente.Id, Pedido.TotalLiquido);

          for Item in Pedido.Itens do
          begin
            Produto := Produtos[Item.ProdutoPortal];
            Operacao := Format('gravar o item %d (produto %d)', [Item.Sequencia, Produto.Id]);
            TRepoPedidos.InserirItem(ATx, PedidoId, Item.Sequencia, Produto.Id,
              Item.Quantidade, Item.PrecoUnitario, Item.TotalLiquido);
          end;

          for Reserva in Ordem do
          begin
            Operacao := Format('reservar %d unidade(s) do produto %d',
              [Reserva.Quantidade, Reserva.Produto.Id]);
            TRepoEstoque.Reservar(ATx, Reserva.Produto.Id, Reserva.Quantidade);
          end;

          if Assigned(Gancho) then
          begin
            Operacao := 'confirmar a venda';
            Gancho(ATentativaId);
          end;

          Resultado.Status := stImportado;
          Resultado.PedidoId := PedidoId;
          Resultado.Mensagem := MsgImportado(Pedido.Numero, PedidoId, Length(Pedido.Itens),
            Pedido.TotalLiquido);
          Operacao := 'registrar o resultado da tentativa';
          if not TRepoTentativas.Finalizar(ATx, ATentativaId, stImportado, Resultado.Mensagem) then
            raise Exception.CreateFmt('a tentativa %d já estava encerrada', [ATentativaId]);
          Operacao := 'confirmar a transação da venda';
        finally
          Faltas.Free;
          Reservas.Free;
          Ausentes.Free;
          Produtos.Free;
        end;
      end);
  except
    on E: Exception do
    begin
      Resultado := Default(TResultadoImportacao);
      Resultado.TentativaId := ATentativaId;
      Resultado.Status := stFalhaGravacao;
      Resultado.Mensagem := MsgFalhaGravacao(Pedido.Numero, Operacao, DescreverErroBanco(E));
      FinalizarIsolado(ATentativaId, stFalhaGravacao, Resultado.Mensagem);
    end;
  end;

  Result := Resultado;
end;

end.
