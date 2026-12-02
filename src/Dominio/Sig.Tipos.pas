unit Sig.Tipos;

interface

uses
  System.SysUtils;

type
  TStatusTentativa = (
    stEmAndamento,
    stImportado,
    stJaImportado,
    stNaoEncontrado,
    stFalhaAutenticacao,
    stFalhaApi,
    stRejeitadoCadastro,
    stEstoqueInsuficiente,
    stFalhaGravacao);

  TItemPortal = record
    Sequencia: Integer;
    ProdutoPortal: Integer;
    Titulo: string;
    Quantidade: Integer;
    PrecoUnitario: Currency;
    TotalLiquido: Currency;
  end;

  TPedidoPortal = record
    Numero: Integer;
    ClientePortal: Integer;
    Itens: TArray<TItemPortal>;
    function TotalLiquido: Currency;
  end;

  TSituacaoConsulta = (scSucesso, scNaoEncontrado, scFalhaAutenticacao, scFalhaApi);

  TConsultaPortal = record
    Situacao: TSituacaoConsulta;
    Pedido: TPedidoPortal;
    Detalhe: string;
  end;

  TResumoPedidoPortal = record
    Numero: Integer;
    ClientePortal: Integer;
    QtdItens: Integer;
    QtdUnidades: Integer;
    TotalLiquido: Currency;
    PedidoId: Integer;
    UltimoStatus: string;
  end;

  TListaPortal = record
    Situacao: TSituacaoConsulta;
    Pedidos: TArray<TResumoPedidoPortal>;
    Detalhe: string;
  end;

  IPortalPedidos = interface
    ['{6C0B7E2A-5D0B-4D7B-9F3E-0A9B1C2D3E41}']
    function ConsultarPedido(ANumero: Integer): TConsultaPortal;
    function ListarPedidos: TListaPortal;
  end;

  TResultadoImportacao = record
    TentativaId: Integer;
    Status: TStatusTentativa;
    Mensagem: string;
    PedidoId: Integer;
    ClientePortalAusente: Integer;
  end;

  TOrigemPedido = (opPortal, opManual);

  TItemPedidoManual = record
    ProdutoId: Integer;
    Descricao: string;
    Quantidade: Integer;
    PrecoUnitario: Currency;
    function TotalLiquido: Currency;
  end;

  TPedidoManual = record
    ClienteId: Integer;
    DataPedido: TDateTime;
    Observacao: string;
    Itens: TArray<TItemPedidoManual>;
    function TotalLiquido: Currency;
  end;

  TResultadoPedidoManual = record
    Gravado: Boolean;
    PedidoId: Integer;
    TotalLiquido: Currency;
    Mensagem: string;
  end;

  EValidacao = class(Exception);

const
  STATUS_TEXTO: array[TStatusTentativa] of string = (
    'EM_ANDAMENTO',
    'IMPORTADO',
    'JA_IMPORTADO',
    'NAO_ENCONTRADO',
    'FALHA_AUTENTICACAO',
    'FALHA_API',
    'REJEITADO_CADASTRO',
    'ESTOQUE_INSUFICIENTE',
    'FALHA_GRAVACAO');

  ORIGEM_PEDIDO_TEXTO: array[TOrigemPedido] of string = (
    'PORTAL',
    'MANUAL');

function StatusParaTexto(AStatus: TStatusTentativa): string;
function TextoParaStatus(const ATexto: string; out AStatus: TStatusTentativa): Boolean;

function StatusPermiteNovaTentativa(AStatus: TStatusTentativa): Boolean;

function ArredondarMoeda(AValor: Currency): Currency;
function TextoParaMoeda(const ATexto: string; out AValor: Currency): Boolean;
function TextoEntradaParaMoeda(const ATexto: string; out AValor: Currency): Boolean;

implementation

uses
  System.Math;

function StatusParaTexto(AStatus: TStatusTentativa): string;
begin
  Result := STATUS_TEXTO[AStatus];
end;

function TextoParaStatus(const ATexto: string; out AStatus: TStatusTentativa): Boolean;
var
  S: TStatusTentativa;
begin
  for S := Low(TStatusTentativa) to High(TStatusTentativa) do
    if SameText(STATUS_TEXTO[S], Trim(ATexto)) then
    begin
      AStatus := S;
      Exit(True);
    end;
  AStatus := stEmAndamento;
  Result := False;
end;

function StatusPermiteNovaTentativa(AStatus: TStatusTentativa): Boolean;
begin
  Result := AStatus in [stNaoEncontrado, stFalhaAutenticacao, stFalhaApi,
    stRejeitadoCadastro, stEstoqueInsuficiente, stFalhaGravacao];
end;

function TPedidoPortal.TotalLiquido: Currency;
var
  Item: TItemPortal;
begin
  Result := 0;
  for Item in Itens do
    Result := Result + Item.TotalLiquido;
end;

function ArredondarMoeda(AValor: Currency): Currency;
var
  Bruto, Centavos, Resto: Int64;
begin
  // Currency usa escala fixa de 4 casas decimais (10000); arredonda para 2 casas (100).
  Bruto := PInt64(@AValor)^;
  Resto := Bruto mod 100;
  Centavos := Bruto - Resto;
  if Abs(Resto) >= 50 then
  begin
    if Bruto >= 0 then
      Inc(Centavos, 100)
    else
      Dec(Centavos, 100);
  end;
  PInt64(@Result)^ := Centavos;
end;

function TItemPedidoManual.TotalLiquido: Currency;
begin
  Result := ArredondarMoeda(Quantidade * ArredondarMoeda(PrecoUnitario));
end;

function TPedidoManual.TotalLiquido: Currency;
var
  Item: TItemPedidoManual;
begin
  Result := 0;
  for Item in Itens do
    Result := Result + Item.TotalLiquido;
  Result := ArredondarMoeda(Result);
end;

function SomenteDigitos(const S: string): Boolean;
var
  C: Char;
begin
  Result := S <> '';
  for C in S do
    if not CharInSet(C, ['0'..'9']) then
      Exit(False);
end;

function TextoComExpoenteParaMoeda(const ATexto: string; out AValor: Currency): Boolean;
var
  Formato: TFormatSettings;
  Valor: Double;
begin
  Formato := TFormatSettings.Invariant;
  Result := TryStrToFloat(ATexto, Valor, Formato) and (Abs(Valor) < 1E13);
  if Result then
    AValor := Sign(Valor) * Int(Abs(Valor) * 100 + 0.5) / 100;
end;

function TextoParaMoeda(const ATexto: string; out AValor: Currency): Boolean;
const
  MAX_DIGITOS_INTEIROS = 13;
var
  Texto, ParteInteira, ParteDecimal: string;
  Negativo: Boolean;
  PosPonto: Integer;
  Centavos: Int64;
begin
  AValor := 0;
  Texto := Trim(ATexto);
  if Texto = '' then
    Exit(False);

  if (Pos('e', Texto) > 0) or (Pos('E', Texto) > 0) then
    Exit(TextoComExpoenteParaMoeda(Texto, AValor));

  Negativo := Texto[1] = '-';
  if Negativo then
    Delete(Texto, 1, 1);

  PosPonto := Pos('.', Texto);
  if PosPonto > 0 then
  begin
    ParteInteira := Copy(Texto, 1, PosPonto - 1);
    ParteDecimal := Copy(Texto, PosPonto + 1, MaxInt);
    if not SomenteDigitos(ParteDecimal) then
      Exit(False);
  end
  else
  begin
    ParteInteira := Texto;
    ParteDecimal := '';
  end;

  if not SomenteDigitos(ParteInteira) or (Length(ParteInteira) > MAX_DIGITOS_INTEIROS) then
    Exit(False);

  Centavos := StrToInt64(ParteInteira) * 100;
  if Length(ParteDecimal) >= 1 then
    Centavos := Centavos + (Ord(ParteDecimal[1]) - Ord('0')) * 10;
  if Length(ParteDecimal) >= 2 then
    Centavos := Centavos + (Ord(ParteDecimal[2]) - Ord('0'));
  if (Length(ParteDecimal) >= 3) and (ParteDecimal[3] >= '5') then
    Inc(Centavos);

  if Negativo then
    Centavos := -Centavos;

  AValor := Centavos / 100;
  Result := True;
end;

function TextoEntradaParaMoeda(const ATexto: string; out AValor: Currency): Boolean;
var
  Texto: string;
begin
  AValor := 0;
  Texto := Trim(ATexto);
  if Texto.StartsWith('R$', True) then
    Texto := Trim(Copy(Texto, 3, MaxInt));
  if Texto = '' then
    Exit(False);

  if Pos(',', Texto) > 0 then
    Texto := Texto.Replace('.', '').Replace(',', '.');

  Result := TextoParaMoeda(Texto, AValor);
end;

end.
