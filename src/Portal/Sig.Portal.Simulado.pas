unit Sig.Portal.Simulado;

interface

uses
  System.SysUtils, System.Classes,
  Sig.Config, Sig.Portal.Http;

const
  TOKEN_SIMULADO_INICIAL = 'SIM-ACESSO-INICIAL';
  TOKEN_SIMULADO_RENOVADO = 'SIM-ACESSO-RENOVADO';
  TOKEN_SIMULADO_REFRESH = 'SIM-REFRESH';

  QTD_CARRINHOS_SIMULADOS = 30;

  CARRINHO_PEDIDO_1 =
    '{"id":{ID},"products":[' +
    '{"id":162,"title":"Blue Frock","price":29.99,"quantity":4,"total":119.96,' +
    '"discountPercentage":12.13,"discountedTotal":105.41},' +
    '{"id":113,"title":"Generic Motorcycle","price":3999.99,"quantity":3,"total":11999.97,' +
    '"discountPercentage":12.1,"discountedTotal":10547.97},' +
    '{"id":122,"title":"iPhone 6","price":299.99,"quantity":3,"total":899.97,' +
    '"discountPercentage":6.69,"discountedTotal":839.76},' +
    '{"id":138,"title":"Baseball Ball","price":8.99,"quantity":2,"total":17.98,' +
    '"discountPercentage":1.71,"discountedTotal":17.67}],' +
    '"total":13037.88,"discountedTotal":11510.81,"userId":1,"totalProducts":4,"totalQuantity":12}';

  CARRINHO_CA10A =
    '{"id":{ID},"products":[' +
    '{"id":113,"title":"Generic Motorcycle","price":3999.99,"quantity":1,"total":3999.99,' +
    '"discountPercentage":10,"discountedTotal":3599.99},' +
    '{"id":9999,"title":"Produto sem cadastro","price":50,"quantity":1,"total":50,' +
    '"discountPercentage":0,"discountedTotal":50}],' +
    '"total":4049.99,"discountedTotal":3649.99,"userId":2,"totalProducts":2,"totalQuantity":2}';

  CARRINHO_CA10C =
    '{"id":{ID},"products":[' +
    '{"id":113,"title":"Generic Motorcycle","price":3999.99,"quantity":1,"total":3999.99,' +
    '"discountPercentage":10,"discountedTotal":3599.99}],' +
    '"total":3999.99,"discountedTotal":3599.99,"userId":9999,"totalProducts":1,"totalQuantity":1}';

  CARRINHO_CA11 =
    '{"id":{ID},"products":[' +
    '{"id":113,"title":"Generic Motorcycle","price":3999.99,"quantity":1,"total":3999.99,' +
    '"discountPercentage":0,"discountedTotal":3999.99},' +
    '{"id":122,"title":"iPhone 6","price":299.99,"quantity":1,"total":299.99,' +
    '"discountPercentage":0,"discountedTotal":299.99}],' +
    '"total":4299.98,"discountedTotal":4299.98,"userId":1,"totalProducts":2,"totalQuantity":2}';

  CARRINHO_CA12 =
    '{"id":{ID},"products":[' +
    '{"id":162,"title":"Blue Frock","price":29.99,"quantity":4,"total":119.96,' +
    '"discountPercentage":12.13,"discountedTotal":105.41}],' +
    '"total":119.96,"discountedTotal":105.41,"userId":1,"totalProducts":1,"totalQuantity":4}';

type
  TModeloCarrinho = record
    Nome: string;
    Json: string;
  end;

  TPortalHttpSimulado = class(TInterfacedObject, IPortalHttp)
  private
    FConfig: TConfigSimulacao;
    FChamadas: TStringList;
    FTrava: TObject;
    function StatusDaConsulta(const ABearer: string): Integer;
    function ModeloAtual: string;
    function RespostaCarrinho(const AUrl, ABearer: string): TRespostaHttp;
    function RespostaListaCarrinhos(const ABearer: string): TRespostaHttp;
  public
    constructor Create(const AConfig: TConfigSimulacao);
    destructor Destroy; override;
    function Enviar(const AMetodo, AUrl, ACorpoJson, ABearer: string): TRespostaHttp;
    function Chamadas: TArray<string>;
    property Config: TConfigSimulacao read FConfig write FConfig;
  end;

function ModelosDeCarrinho: TArray<TModeloCarrinho>;

implementation

function ModelosDeCarrinho: TArray<TModeloCarrinho>;

  function Modelo(const ANome, AJson: string): TModeloCarrinho;
  begin
    Result.Nome := ANome;
    Result.Json := AJson;
  end;

begin
  Result := [
    Modelo('Pedido 1 da DummyJSON (cliente 1, quatro produtos)', CARRINHO_PEDIDO_1),
    Modelo('CA10a/b - cliente 2, produto 113 e produto 9999 sem cadastro', CARRINHO_CA10A),
    Modelo('CA10c a f - cliente 9999 sem cadastro, uma unidade do produto 113', CARRINHO_CA10C),
    Modelo('CA11 - dois itens (produtos 113 e 122)', CARRINHO_CA11),
    Modelo('CA12 a CA14 - quatro unidades do produto 162 (interno 501)', CARRINHO_CA12)];
end;

function CorpoErro(const AMensagem: string): string;
begin
  Result := '{"message":"' + AMensagem.Replace('"', '''') + '"}';
end;

function Rota(const AUrl: string): string;
var
  P: Integer;
begin
  Result := AUrl;
  P := Pos('://', Result);
  if P > 0 then
    Delete(Result, 1, P + 2);
  P := Pos('/', Result);
  if P > 0 then
    Result := Copy(Result, P, MaxInt)
  else
    Result := '/';
end;

constructor TPortalHttpSimulado.Create(const AConfig: TConfigSimulacao);
begin
  inherited Create;
  FConfig := AConfig;
  FChamadas := TStringList.Create;
  FTrava := TObject.Create;
end;

destructor TPortalHttpSimulado.Destroy;
begin
  FChamadas.Free;
  FTrava.Free;
  inherited;
end;

function TPortalHttpSimulado.Chamadas: TArray<string>;
begin
  TMonitor.Enter(FTrava);
  try
    Result := FChamadas.ToStringArray;
  finally
    TMonitor.Exit(FTrava);
  end;
end;

function TPortalHttpSimulado.StatusDaConsulta(const ABearer: string): Integer;
begin
  if ABearer = TOKEN_SIMULADO_RENOVADO then
    Result := FConfig.StatusConsultaRepetida
  else
    Result := FConfig.StatusConsulta;
end;

function TPortalHttpSimulado.ModeloAtual: string;
begin
  Result := FConfig.CarrinhoJson;
  if Trim(Result) = '' then
    Result := CARRINHO_PEDIDO_1;
end;

function TPortalHttpSimulado.RespostaCarrinho(const AUrl, ABearer: string): TRespostaHttp;
var
  Numero: string;
begin
  Result := Default(TRespostaHttp);
  Numero := Copy(Rota(AUrl), Length('/auth/carts/') + 1, MaxInt);

  Result.StatusCode := StatusDaConsulta(ABearer);
  case Result.StatusCode of
    0:
      Result.Erro := 'tempo limite de resposta esgotado (simulado)';
    200:
      Result.Corpo := ModeloAtual.Replace('{ID}', Numero);
    401:
      Result.Corpo := CorpoErro('Token Expired!');
    404:
      Result.Corpo := CorpoErro(Format('Cart with id ''%s'' not found', [Numero]));
  else
    Result.Corpo := CorpoErro('Service Unavailable');
  end;
end;

function TPortalHttpSimulado.RespostaListaCarrinhos(const ABearer: string): TRespostaHttp;
var
  Corpo: TStringBuilder;
  Modelo: string;
  I: Integer;
begin
  Result := Default(TRespostaHttp);
  Result.StatusCode := StatusDaConsulta(ABearer);
  case Result.StatusCode of
    0:
      Result.Erro := 'tempo limite de resposta esgotado (simulado)';
    200:
      begin
        Modelo := ModeloAtual;
        Corpo := TStringBuilder.Create;
        try
          Corpo.Append('{"carts":[');
          for I := 1 to QTD_CARRINHOS_SIMULADOS do
          begin
            if I > 1 then
              Corpo.Append(',');
            Corpo.Append(Modelo.Replace('{ID}', I.ToString));
          end;
          Corpo.Append(Format('],"total":%d,"skip":0,"limit":%d}',
            [QTD_CARRINHOS_SIMULADOS, QTD_CARRINHOS_SIMULADOS]));
          Result.Corpo := Corpo.ToString;
        finally
          Corpo.Free;
        end;
      end;
    401:
      Result.Corpo := CorpoErro('Token Expired!');
  else
    Result.Corpo := CorpoErro('Service Unavailable');
  end;
end;

function TPortalHttpSimulado.Enviar(const AMetodo, AUrl, ACorpoJson, ABearer: string): TRespostaHttp;
var
  Caminho, Registro: string;
begin
  if FConfig.AtrasoMs > 0 then
    Sleep(Cardinal(FConfig.AtrasoMs));

  Caminho := Rota(AUrl);
  Registro := UpperCase(AMetodo) + ' ' + Caminho;
  if ABearer <> '' then
    Registro := Registro + ' [' + ABearer + ']';
  TMonitor.Enter(FTrava);
  try
    FChamadas.Add(Registro);
  finally
    TMonitor.Exit(FTrava);
  end;

  Result := Default(TRespostaHttp);
  if SameText(Caminho, '/auth/login') then
  begin
    Result.StatusCode := FConfig.StatusLogin;
    if Result.StatusCode = 200 then
      Result.Corpo := Format('{"accessToken":"%s","refreshToken":"%s"}',
        [TOKEN_SIMULADO_INICIAL, TOKEN_SIMULADO_REFRESH])
    else if Result.StatusCode = 0 then
      Result.Erro := 'tempo limite de resposta esgotado (simulado)'
    else
      Result.Corpo := CorpoErro('Invalid credentials');
  end
  else if SameText(Caminho, '/auth/refresh') then
  begin
    Result.StatusCode := FConfig.StatusRenovacao;
    if Result.StatusCode = 200 then
      Result.Corpo := Format('{"accessToken":"%s","refreshToken":"%s"}',
        [TOKEN_SIMULADO_RENOVADO, TOKEN_SIMULADO_REFRESH])
    else if Result.StatusCode = 0 then
      Result.Erro := 'tempo limite de resposta esgotado (simulado)'
    else
      Result.Corpo := CorpoErro('Invalid refresh token');
  end
  else if Caminho.StartsWith('/auth/carts?') or SameText(Caminho, '/auth/carts') then
    Result := RespostaListaCarrinhos(ABearer)
  else if Caminho.StartsWith('/auth/carts/') then
    Result := RespostaCarrinho(AUrl, ABearer)
  else
  begin
    Result.StatusCode := 404;
    Result.Corpo := CorpoErro('Rota não simulada: ' + Caminho);
  end;
end;

end.
