unit Sig.Servico.Estoque;

interface

uses
  System.SysUtils,
  Sig.Tipos, Sig.Banco, Sig.Repo.Estoque;

const
  TAMANHO_MAXIMO_MOTIVO = 200;

type
  TResultadoAjuste = record
    Efetivado: Boolean;
    Mensagem: string;
    Saldo: TSaldo;
    MovimentoId: Integer;
  end;

  TServicoEstoque = class
  private
    FBanco: TBanco;
  public
    constructor Create(ABanco: TBanco);
    function ConsultarSaldo(AProdutoId: Integer): TSaldo;
    function Registrar(AProdutoId: Integer; ATipo: TTipoMovimento; AQuantidade: Integer;
      const AMotivo: string): TResultadoAjuste;
  end;

function ValidarQuantidade(const ATexto: string): Integer;

implementation

uses
  FireDAC.Comp.Client,
  Sig.Repo.Cadastros;

function ValidarQuantidade(const ATexto: string): Integer;
begin
  if not TryStrToInt(Trim(ATexto), Result) or (Result <= 0) then
    raise EValidacao.Create('Informe uma quantidade inteira positiva.');
end;

constructor TServicoEstoque.Create(ABanco: TBanco);
begin
  inherited Create;
  FBanco := ABanco;
end;

function TServicoEstoque.ConsultarSaldo(AProdutoId: Integer): TSaldo;
var
  Saldo: TSaldo;
begin
  FBanco.Executar(
    function(ATx: TFDTransaction): Boolean
    begin
      Saldo := TRepoEstoque.LerSaldo(ATx, AProdutoId);
      Result := True;
    end);
  Result := Saldo;
end;

function TServicoEstoque.Registrar(AProdutoId: Integer; ATipo: TTipoMovimento;
  AQuantidade: Integer; const AMotivo: string): TResultadoAjuste;
var
  Motivo: string;
  Resultado: TResultadoAjuste;
begin
  Motivo := Trim(AMotivo);
  if AQuantidade <= 0 then
    raise EValidacao.Create('Informe uma quantidade inteira positiva.');
  if Motivo = '' then
    raise EValidacao.Create('Informe o motivo do ajuste.');
  if Length(Motivo) > TAMANHO_MAXIMO_MOTIVO then
    raise EValidacao.CreateFmt('O motivo pode ter no máximo %d caracteres.',
      [TAMANHO_MAXIMO_MOTIVO]);

  FBanco.Executar(
    function(ATx: TFDTransaction): Boolean
    var
      Produto: TProdutoErp;
      Saldo: TSaldo;
      NovoFisico: Integer;
    begin
      Resultado := Default(TResultadoAjuste);
      if not TRepoCadastros.ProdutoPorId(ATx, AProdutoId, Produto) then
        raise EValidacao.CreateFmt('Produto %d não encontrado.', [AProdutoId]);

      Saldo := TRepoEstoque.TravarSaldo(ATx, AProdutoId);

      if ATipo = tmSaida then
      begin
        if Saldo.Disponivel < AQuantidade then
        begin
          Resultado.Efetivado := False;
          Resultado.Saldo := Saldo;
          Resultado.Mensagem := Format(
            'Saída recusada para o produto %d: solicitado %d, disponível %d ' +
            '(físico %d, reservado %d). Reservas preservadas.',
            [AProdutoId, AQuantidade, Saldo.Disponivel, Saldo.Fisico, Saldo.Reservado]);
          Exit(False);
        end;
        NovoFisico := Saldo.Fisico - AQuantidade;
      end
      else
      begin
        if not Saldo.Existe then
        begin
          TRepoEstoque.InserirLinhaEstoque(ATx, AProdutoId);
          Saldo := TRepoEstoque.TravarSaldo(ATx, AProdutoId);
        end;
        NovoFisico := Saldo.Fisico + AQuantidade;
      end;

      TRepoEstoque.GravarFisico(ATx, AProdutoId, NovoFisico);
      Resultado.MovimentoId := TRepoEstoque.InserirMovimento(ATx, AProdutoId, ATipo,
        AQuantidade, Motivo, Saldo.Fisico, NovoFisico);

      Resultado.Efetivado := True;
      Resultado.Saldo := Saldo;
      Resultado.Saldo.Existe := True;
      Resultado.Saldo.Fisico := NovoFisico;
      if ATipo = tmEntrada then
        Resultado.Mensagem := Format(
          'Entrada de %d unidade(s) registrada no produto %d. Físico %d -> %d, disponível %d.',
          [AQuantidade, AProdutoId, Saldo.Fisico, NovoFisico, Resultado.Saldo.Disponivel])
      else
        Resultado.Mensagem := Format(
          'Saída de %d unidade(s) registrada no produto %d. Físico %d -> %d, disponível %d.',
          [AQuantidade, AProdutoId, Saldo.Fisico, NovoFisico, Resultado.Saldo.Disponivel]);
      Result := True;
    end);

  Result := Resultado;
end;

end.
