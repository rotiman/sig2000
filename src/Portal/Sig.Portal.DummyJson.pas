unit Sig.Portal.DummyJson;

interface

uses
  System.SysUtils, System.JSON, System.Generics.Collections,
  Sig.Tipos, Sig.Portal.Http;

type
  TPortalDummyJson = class(TInterfacedObject, IPortalPedidos)
  private
    FHttp: IPortalHttp;
    FUrlBase: string;
    FUsuario: string;
    FSenha: string;
    FTokenAcesso: string;
    FTokenRenovacao: string;
    function Url(const ARota: string): string;
    function LerTokens(const AResposta: TRespostaHttp; out ADetalhe: string): Boolean;
    function IniciarSessao(out ADetalhe: string): Boolean;
    function RenovarSessao(out ADetalhe: string): Boolean;
    procedure EncerrarSessao;
    function ObterComSessao(const ARota: string; out AResposta: TRespostaHttp;
      out ADetalhe: string): Boolean;
    function Interpretar(ANumero: Integer; const AResposta: TRespostaHttp): TConsultaPortal;
  public
    constructor Create(const AHttp: IPortalHttp; const AUrlBase, AUsuario, ASenha: string);
    function ConsultarPedido(ANumero: Integer): TConsultaPortal;
    function ListarPedidos: TListaPortal;
    function SessaoAberta: Boolean;
  end;

const
  ROTA_LISTA_PEDIDOS = '/auth/carts?limit=0';

function LerPedidoJson(const ACorpo: string; ANumeroEsperado: Integer;
  out APedido: TPedidoPortal; out AErro: string): Boolean;

function LerListaPedidosJson(const ACorpo: string; out APedidos: TArray<TResumoPedidoPortal>;
  out AErro: string): Boolean;

function ExtrairMensagemErro(const ACorpo: string): string;

implementation

uses
  System.Generics.Defaults;

const
  TAMANHO_MAXIMO_TRECHO = 150;

function Trecho(const ATexto: string): string;
begin
  Result := Trim(ATexto.Replace(#13#10, ' ').Replace(#10, ' ').Replace(#13, ' '));
  if Length(Result) > TAMANHO_MAXIMO_TRECHO then
    Result := Copy(Result, 1, TAMANHO_MAXIMO_TRECHO) + '...';
end;

function ExtrairMensagemErro(const ACorpo: string): string;
var
  Valor: TJSONValue;
  Mensagem: TJSONValue;
begin
  Result := '';
  Valor := TJSONObject.ParseJSONValue(ACorpo);
  try
    if Valor is TJSONObject then
    begin
      Mensagem := TJSONObject(Valor).GetValue('message');
      if Mensagem is TJSONString then
        Result := Trecho(TJSONString(Mensagem).Value);
    end;
  finally
    Valor.Free;
  end;
  if Result = '' then
    Result := Trecho(ACorpo);
end;

function DescreverHttp(const AResposta: TRespostaHttp): string;
var
  Mensagem: string;
begin
  if AResposta.StatusCode = 0 then
    Exit('sem resposta do portal: ' + Trecho(AResposta.Erro));
  Result := 'HTTP ' + AResposta.StatusCode.ToString;
  Mensagem := ExtrairMensagemErro(AResposta.Corpo);
  if Mensagem <> '' then
    Result := Result + ' - ' + Mensagem;
end;

function LerInteiro(AObjeto: TJSONObject; const ANome: string; out AValor: Integer): Boolean;
var
  Valor: TJSONValue;
begin
  Valor := AObjeto.GetValue(ANome);
  Result := (Valor is TJSONNumber) and TryStrToInt(TJSONNumber(Valor).Value, AValor);
end;

function LerMoeda(AObjeto: TJSONObject; const ANome: string; out AValor: Currency): Boolean;
var
  Valor: TJSONValue;
begin
  Valor := AObjeto.GetValue(ANome);
  Result := (Valor is TJSONNumber) and TextoParaMoeda(TJSONNumber(Valor).Value, AValor)
    and (AValor >= 0);
end;

function LerPedidoJson(const ACorpo: string; ANumeroEsperado: Integer;
  out APedido: TPedidoPortal; out AErro: string): Boolean;
var
  Raiz: TJSONValue;
  Objeto, Produto: TJSONObject;
  Produtos: TJSONArray;
  Titulo: TJSONValue;
  I, Numero, Cliente: Integer;
  Item: TItemPortal;
  Campo: string;
begin
  APedido := Default(TPedidoPortal);
  AErro := '';
  Result := False;

  Raiz := TJSONObject.ParseJSONValue(ACorpo);
  try
    if not (Raiz is TJSONObject) then
    begin
      AErro := 'o corpo não é um objeto JSON válido';
      Exit;
    end;
    Objeto := TJSONObject(Raiz);

    if not LerInteiro(Objeto, 'id', Numero) then
    begin
      AErro := 'campo "id" ausente ou inválido';
      Exit;
    end;
    if Numero <> ANumeroEsperado then
    begin
      AErro := Format('o portal devolveu o pedido %d no lugar do %d', [Numero, ANumeroEsperado]);
      Exit;
    end;

    if not LerInteiro(Objeto, 'userId', Cliente) or (Cliente <= 0) then
    begin
      AErro := 'campo "userId" ausente ou inválido';
      Exit;
    end;

    if not (Objeto.GetValue('products') is TJSONArray) then
    begin
      AErro := 'lista "products" ausente';
      Exit;
    end;
    Produtos := TJSONArray(Objeto.GetValue('products'));
    if Produtos.Count = 0 then
    begin
      AErro := 'o pedido não tem produtos';
      Exit;
    end;

    APedido.Numero := Numero;
    APedido.ClientePortal := Cliente;
    SetLength(APedido.Itens, Produtos.Count);

    for I := 0 to Produtos.Count - 1 do
    begin
      if not (Produtos.Items[I] is TJSONObject) then
      begin
        AErro := Format('products[%d] não é um objeto', [I]);
        Exit;
      end;
      Produto := TJSONObject(Produtos.Items[I]);
      Item := Default(TItemPortal);
      Item.Sequencia := I + 1;

      Campo := '';
      if not LerInteiro(Produto, 'id', Item.ProdutoPortal) or (Item.ProdutoPortal <= 0) then
        Campo := 'id'
      else if not LerInteiro(Produto, 'quantity', Item.Quantidade) or (Item.Quantidade <= 0) then
        Campo := 'quantity'
      else if not LerMoeda(Produto, 'price', Item.PrecoUnitario) then
        Campo := 'price'
      else if not LerMoeda(Produto, 'discountedTotal', Item.TotalLiquido) then
        Campo := 'discountedTotal';
      if Campo <> '' then
      begin
        AErro := Format('campo "products[%d].%s" ausente ou inválido', [I, Campo]);
        Exit;
      end;

      Titulo := Produto.GetValue('title');
      if Titulo is TJSONString then
        Item.Titulo := TJSONString(Titulo).Value;

      APedido.Itens[I] := Item;
    end;

    Result := True;
  finally
    Raiz.Free;
  end;
end;

function LerListaPedidosJson(const ACorpo: string; out APedidos: TArray<TResumoPedidoPortal>;
  out AErro: string): Boolean;
var
  Raiz: TJSONValue;
  Carrinhos, Produtos: TJSONArray;
  Carrinho, Produto: TJSONObject;
  Lista: TList<TResumoPedidoPortal>;
  Resumo: TResumoPedidoPortal;
  I, J, Inteiro: Integer;
  Valor: Currency;
begin
  APedidos := nil;
  AErro := '';
  Result := False;

  Raiz := TJSONObject.ParseJSONValue(ACorpo);
  Lista := TList<TResumoPedidoPortal>.Create;
  try
    if not (Raiz is TJSONObject) then
    begin
      AErro := 'o corpo não é um objeto JSON válido';
      Exit;
    end;
    if not (TJSONObject(Raiz).GetValue('carts') is TJSONArray) then
    begin
      AErro := 'lista "carts" ausente';
      Exit;
    end;
    Carrinhos := TJSONArray(TJSONObject(Raiz).GetValue('carts'));

    for I := 0 to Carrinhos.Count - 1 do
    begin
      if not (Carrinhos.Items[I] is TJSONObject) then
      begin
        AErro := Format('carts[%d] não é um objeto', [I]);
        Exit;
      end;
      Carrinho := TJSONObject(Carrinhos.Items[I]);
      Resumo := Default(TResumoPedidoPortal);

      if not LerInteiro(Carrinho, 'id', Inteiro) or (Inteiro <= 0) then
      begin
        AErro := Format('campo "carts[%d].id" ausente ou inválido', [I]);
        Exit;
      end;
      Resumo.Numero := Inteiro;
      if LerInteiro(Carrinho, 'userId', Inteiro) then
        Resumo.ClientePortal := Inteiro;

      if Carrinho.GetValue('products') is TJSONArray then
      begin
        Produtos := TJSONArray(Carrinho.GetValue('products'));
        Resumo.QtdItens := Produtos.Count;
        for J := 0 to Produtos.Count - 1 do
          if Produtos.Items[J] is TJSONObject then
          begin
            Produto := TJSONObject(Produtos.Items[J]);
            if LerInteiro(Produto, 'quantity', Inteiro) then
              Inc(Resumo.QtdUnidades, Inteiro);
            if LerMoeda(Produto, 'discountedTotal', Valor) then
              Resumo.TotalLiquido := Resumo.TotalLiquido + Valor;
          end;
      end
      else
      begin
        if LerInteiro(Carrinho, 'totalProducts', Inteiro) then
          Resumo.QtdItens := Inteiro;
        if LerInteiro(Carrinho, 'totalQuantity', Inteiro) then
          Resumo.QtdUnidades := Inteiro;
        if LerMoeda(Carrinho, 'discountedTotal', Valor) then
          Resumo.TotalLiquido := Valor;
      end;

      Lista.Add(Resumo);
    end;

    Lista.Sort(TComparer<TResumoPedidoPortal>.Construct(
      function(const A, B: TResumoPedidoPortal): Integer
      begin
        Result := A.Numero - B.Numero;
      end));
    APedidos := Lista.ToArray;
    Result := True;
  finally
    Lista.Free;
    Raiz.Free;
  end;
end;

constructor TPortalDummyJson.Create(const AHttp: IPortalHttp;
  const AUrlBase, AUsuario, ASenha: string);
begin
  inherited Create;
  FHttp := AHttp;
  FUrlBase := Trim(AUrlBase);
  while FUrlBase.EndsWith('/') do
    FUrlBase := Copy(FUrlBase, 1, Length(FUrlBase) - 1);
  FUsuario := AUsuario;
  FSenha := ASenha;
end;

function TPortalDummyJson.Url(const ARota: string): string;
begin
  Result := FUrlBase + ARota;
end;

function TPortalDummyJson.SessaoAberta: Boolean;
begin
  Result := FTokenAcesso <> '';
end;

procedure TPortalDummyJson.EncerrarSessao;
begin
  FTokenAcesso := '';
  FTokenRenovacao := '';
end;

function TPortalDummyJson.LerTokens(const AResposta: TRespostaHttp; out ADetalhe: string): Boolean;
var
  Raiz: TJSONValue;
  Acesso, Renovacao: TJSONValue;
begin
  Result := False;
  ADetalhe := '';
  if AResposta.StatusCode <> 200 then
  begin
    ADetalhe := DescreverHttp(AResposta);
    Exit;
  end;

  Raiz := TJSONObject.ParseJSONValue(AResposta.Corpo);
  try
    if not (Raiz is TJSONObject) then
    begin
      ADetalhe := 'resposta sem JSON válido';
      Exit;
    end;
    Acesso := TJSONObject(Raiz).GetValue('accessToken');
    Renovacao := TJSONObject(Raiz).GetValue('refreshToken');
    if not (Acesso is TJSONString) or (TJSONString(Acesso).Value = '') then
    begin
      ADetalhe := 'resposta sem accessToken';
      Exit;
    end;
    FTokenAcesso := TJSONString(Acesso).Value;
    if (Renovacao is TJSONString) and (TJSONString(Renovacao).Value <> '') then
      FTokenRenovacao := TJSONString(Renovacao).Value;
    Result := True;
  finally
    Raiz.Free;
  end;
end;

function TPortalDummyJson.IniciarSessao(out ADetalhe: string): Boolean;
var
  Corpo: TJSONObject;
  Json: string;
begin
  EncerrarSessao;
  if FSenha = '' then
  begin
    ADetalhe := 'login (senha do portal não configurada)';
    Exit(False);
  end;

  Corpo := TJSONObject.Create;
  try
    Corpo.AddPair('username', FUsuario);
    Corpo.AddPair('password', FSenha);
    Json := Corpo.ToJSON;
  finally
    Corpo.Free;
  end;

  Result := LerTokens(FHttp.Enviar('POST', Url('/auth/login'), Json, ''), ADetalhe);
  if not Result then
  begin
    EncerrarSessao;
    ADetalhe := 'login (' + ADetalhe + ')';
  end;
end;

function TPortalDummyJson.RenovarSessao(out ADetalhe: string): Boolean;
var
  Corpo: TJSONObject;
  Json: string;
begin
  if FTokenRenovacao = '' then
  begin
    EncerrarSessao;
    ADetalhe := 'renovação da sessão (sem refreshToken)';
    Exit(False);
  end;

  Corpo := TJSONObject.Create;
  try
    Corpo.AddPair('refreshToken', FTokenRenovacao);
    Json := Corpo.ToJSON;
  finally
    Corpo.Free;
  end;

  Result := LerTokens(FHttp.Enviar('POST', Url('/auth/refresh'), Json, ''), ADetalhe);
  if not Result then
  begin
    EncerrarSessao;
    ADetalhe := 'renovação da sessão (' + ADetalhe + ')';
  end;
end;

function TPortalDummyJson.Interpretar(ANumero: Integer; const AResposta: TRespostaHttp): TConsultaPortal;
var
  Erro: string;
begin
  Result := Default(TConsultaPortal);
  case AResposta.StatusCode of
    200:
      if LerPedidoJson(AResposta.Corpo, ANumero, Result.Pedido, Erro) then
        Result.Situacao := scSucesso
      else
      begin
        Result.Situacao := scFalhaApi;
        Result.Detalhe := 'resposta inválida do portal (' + Erro + ')';
      end;
    404:
      begin
        Result.Situacao := scNaoEncontrado;
        Result.Detalhe := ExtrairMensagemErro(AResposta.Corpo);
      end;
  else
    Result.Situacao := scFalhaApi;
    Result.Detalhe := DescreverHttp(AResposta);
  end;
end;

function TPortalDummyJson.ObterComSessao(const ARota: string; out AResposta: TRespostaHttp;
  out ADetalhe: string): Boolean;
begin
  AResposta := Default(TRespostaHttp);
  ADetalhe := '';

  if (FTokenAcesso = '') and not IniciarSessao(ADetalhe) then
    Exit(False);

  AResposta := FHttp.Enviar('GET', Url(ARota), '', FTokenAcesso);

  if AResposta.StatusCode = 401 then
  begin
    if not RenovarSessao(ADetalhe) then
      Exit(False);

    AResposta := FHttp.Enviar('GET', Url(ARota), '', FTokenAcesso);
    if AResposta.StatusCode = 401 then
    begin
      EncerrarSessao;
      ADetalhe := 'consulta repetida após renovar a sessão (' + DescreverHttp(AResposta) + ')';
      Exit(False);
    end;
  end;

  Result := True;
end;

function TPortalDummyJson.ConsultarPedido(ANumero: Integer): TConsultaPortal;
var
  Detalhe: string;
  Resposta: TRespostaHttp;
begin
  if not ObterComSessao('/auth/carts/' + ANumero.ToString, Resposta, Detalhe) then
  begin
    Result := Default(TConsultaPortal);
    Result.Situacao := scFalhaAutenticacao;
    Result.Detalhe := Detalhe;
    Exit;
  end;

  Result := Interpretar(ANumero, Resposta);
end;

function TPortalDummyJson.ListarPedidos: TListaPortal;
var
  Detalhe, Erro: string;
  Resposta: TRespostaHttp;
begin
  Result := Default(TListaPortal);
  if not ObterComSessao(ROTA_LISTA_PEDIDOS, Resposta, Detalhe) then
  begin
    Result.Situacao := scFalhaAutenticacao;
    Result.Detalhe := Detalhe;
    Exit;
  end;

  case Resposta.StatusCode of
    200:
      if LerListaPedidosJson(Resposta.Corpo, Result.Pedidos, Erro) then
        Result.Situacao := scSucesso
      else
      begin
        Result.Situacao := scFalhaApi;
        Result.Detalhe := 'resposta inválida do portal (' + Erro + ')';
      end;
    404:
      begin
        Result.Situacao := scNaoEncontrado;
        Result.Detalhe := ExtrairMensagemErro(Resposta.Corpo);
      end;
  else
    Result.Situacao := scFalhaApi;
    Result.Detalhe := DescreverHttp(Resposta);
  end;
end;

end.
