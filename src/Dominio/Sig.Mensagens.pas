unit Sig.Mensagens;

interface

uses
  System.SysUtils;

const
  TAMANHO_MAXIMO_MENSAGEM = 500;

type
  TFaltaEstoque = record
    ProdutoId: Integer;
    ProdutoPortal: Integer;
    Descricao: string;
    Solicitado: Integer;
    Disponivel: Integer;
    SemLinhaEstoque: Boolean;
  end;

function FormatarMoeda(AValor: Currency): string;
function LimitarMensagem(const ATexto: string): string;

function MsgImportado(ANumero, APedidoId, AQtdItens: Integer; ATotal: Currency): string;
function MsgJaImportado(ANumero, APedidoId: Integer): string;
function MsgNaoEncontrado(ANumero: Integer; const ADetalhe: string): string;
function MsgFalhaAutenticacao(ANumero: Integer; const ADetalhe: string): string;
function MsgFalhaApi(ANumero: Integer; const ACausa: string): string;
function MsgRejeitadoCadastro(ANumero, AClientePortalAusente: Integer;
  const AProdutosPortalAusentes: TArray<Integer>): string;
function MsgEstoqueInsuficiente(ANumero: Integer; const AFaltas: TArray<TFaltaEstoque>): string;
function MsgFalhaGravacao(ANumero: Integer; const AOperacao, ADetalhe: string): string;

function ExtrairClientePortalAusente(const AMensagem: string): Integer;

implementation

uses
  System.RegularExpressions;

function FormatoBrasil: TFormatSettings;
begin
  Result := TFormatSettings.Invariant;
  Result.DecimalSeparator := ',';
  Result.ThousandSeparator := '.';
end;

function FormatarMoeda(AValor: Currency): string;
begin
  Result := 'R$ ' + FormatFloat('#,##0.00', AValor, FormatoBrasil);
end;

function UmaLinha(const ATexto: string): string;
begin
  Result := Trim(ATexto.Replace(#13#10, ' ').Replace(#13, ' ').Replace(#10, ' '));
  while Result.Contains('  ') do
    Result := Result.Replace('  ', ' ');
end;

function LimitarMensagem(const ATexto: string): string;
begin
  Result := UmaLinha(ATexto);
  if Length(Result) > TAMANHO_MAXIMO_MENSAGEM then
    Result := Copy(Result, 1, TAMANHO_MAXIMO_MENSAGEM - 3) + '...';
end;

function Plural(AQtd: Integer; const ASingular, APlural: string): string;
begin
  if AQtd = 1 then
    Result := ASingular
  else
    Result := APlural;
end;

function JuntarCodigos(const ACodigos: TArray<Integer>): string;
var
  I: Integer;
begin
  Result := '';
  for I := 0 to High(ACodigos) do
  begin
    if I > 0 then
      Result := Result + ', ';
    Result := Result + ACodigos[I].ToString;
  end;
end;

function MsgImportado(ANumero, APedidoId, AQtdItens: Integer; ATotal: Currency): string;
begin
  Result := LimitarMensagem(Format(
    'Pedido %d importado como venda %d (%d %s, total %s). Reservas confirmadas.',
    [ANumero, APedidoId, AQtdItens, Plural(AQtdItens, 'item', 'itens'), FormatarMoeda(ATotal)]));
end;

function MsgJaImportado(ANumero, APedidoId: Integer): string;
begin
  Result := LimitarMensagem(Format(
    'Pedido %d já importado como venda %d. A venda e as reservas existentes foram preservadas.',
    [ANumero, APedidoId]));
end;

function MsgNaoEncontrado(ANumero: Integer; const ADetalhe: string): string;
begin
  Result := Format('Pedido %d não encontrado no portal (HTTP 404).', [ANumero]);
  if ADetalhe <> '' then
    Result := Result + ' Resposta: ' + ADetalhe + '.';
  Result := LimitarMensagem(Result + ' Confira o número informado.');
end;

function MsgFalhaAutenticacao(ANumero: Integer; const ADetalhe: string): string;
begin
  Result := LimitarMensagem(Format(
    'Pedido %d: falha de autenticação no portal na etapa de %s. Nada foi gravado. ' +
    'Confira usuário e senha em Configuração e use Tentar novamente.',
    [ANumero, ADetalhe]));
end;

function MsgFalhaApi(ANumero: Integer; const ACausa: string): string;
begin
  Result := LimitarMensagem(Format(
    'Pedido %d: falha na comunicação com o portal. Causa: %s. Nada foi gravado. ' +
    'Use Tentar novamente.', [ANumero, ACausa]));
end;

function MsgRejeitadoCadastro(ANumero, AClientePortalAusente: Integer;
  const AProdutosPortalAusentes: TArray<Integer>): string;
var
  TemCliente, TemProduto: Boolean;
begin
  TemCliente := AClientePortalAusente > 0;
  TemProduto := Length(AProdutosPortalAusentes) > 0;

  Result := Format('Pedido %d rejeitado.', [ANumero]);
  if TemCliente then
    Result := Result + Format(' Cliente do portal %d sem cadastro.', [AClientePortalAusente]);
  if Length(AProdutosPortalAusentes) = 1 then
    Result := Result + Format(' Produto do portal %d sem cadastro.', [AProdutosPortalAusentes[0]])
  else if TemProduto then
    Result := Result + Format(' Produtos do portal %s sem cadastro.', [JuntarCodigos(AProdutosPortalAusentes)]);

  if TemCliente and TemProduto then
    Result := Result + ' Cadastre o cliente (Cadastrar cliente), vincule os produtos no ERP com ' +
      'seus estoques e use Tentar novamente.'
  else if TemCliente then
    Result := Result + ' Use Cadastrar cliente e depois Tentar novamente.'
  else if Length(AProdutosPortalAusentes) = 1 then
    Result := Result + ' Após vincular esse código a um produto no ERP e preparar seu estoque, ' +
      'use Tentar novamente.'
  else
    Result := Result + ' Após vincular esses códigos a produtos no ERP e preparar seus estoques, ' +
      'use Tentar novamente.';

  Result := LimitarMensagem(Result);
end;

function MsgEstoqueInsuficiente(ANumero: Integer; const AFaltas: TArray<TFaltaEstoque>): string;
var
  I: Integer;
  F: TFaltaEstoque;
begin
  Result := Format('Pedido %d: estoque insuficiente.', [ANumero]);
  for I := 0 to High(AFaltas) do
  begin
    F := AFaltas[I];
    if I > 0 then
      Result := Result + ';';
    Result := Result + Format(' Produto %d (portal %d, %s): solicitado %d, disponível %d',
      [F.ProdutoId, F.ProdutoPortal, F.Descricao, F.Solicitado, F.Disponivel]);
    if F.SemLinhaEstoque then
      Result := Result + ' (sem registro de estoque)';
  end;
  Result := LimitarMensagem(Result +
    '. Nenhuma reserva foi feita. Registre a entrada e use Tentar novamente.');
end;

function MsgFalhaGravacao(ANumero: Integer; const AOperacao, ADetalhe: string): string;
begin
  Result := LimitarMensagem(Format(
    'Pedido %d: falha de gravação no banco ao %s. A transação da venda foi revertida ' +
    '(nenhum cabeçalho, item ou reserva gravado). Detalhe: %s',
    [ANumero, AOperacao, UmaLinha(ADetalhe)]));
end;

function ExtrairClientePortalAusente(const AMensagem: string): Integer;
var
  Achado: TMatch;
begin
  Achado := TRegEx.Match(AMensagem, 'Cliente do portal (\d+) sem cadastro');
  if Achado.Success then
    Result := StrToIntDef(Achado.Groups[1].Value, 0)
  else
    Result := 0;
end;

end.
