unit Sig.Servico.Clientes;

interface

uses
  System.SysUtils,
  Sig.Tipos, Sig.Banco, Sig.Repo.Cadastros;

const
  TAMANHO_MAXIMO_NOME = 100;

type
  TResultadoCadastro = record
    Gravado: Boolean;
    ClienteId: Integer;
    Mensagem: string;
  end;

  TResultadoExclusao = record
    Excluido: Boolean;
    Cancelado: Boolean;
    ClienteId: Integer;
    Mensagem: string;
  end;

  TServicoClientes = class
  private
    FBanco: TBanco;
  public
    constructor Create(ABanco: TBanco);
    function ConsultarPorId(AClienteId: Integer; out ACliente: TClienteErp): Boolean;
    function Cadastrar(ACodPortal: Integer; const ANome: string): TResultadoCadastro;
    function Alterar(AClienteId, ACodPortal: Integer; const ANome: string): TResultadoCadastro;
    function Excluir(AClienteId: Integer): TResultadoExclusao; overload;
    function Excluir(AClienteId: Integer;
      const AConfirmar: TFunc<TClienteErp, Boolean>): TResultadoExclusao; overload;
  end;

function ValidarCodigoPortal(const ATexto: string): Integer;

implementation

uses
  FireDAC.Comp.Client;

const
  MSG_CLIENTE_ATUALIZADO = 'Cliente atualizado com sucesso!';
  MSG_CLIENTE_EXCLUIDO = 'Cliente excluído com sucesso!';
  MSG_CLIENTE_COM_PEDIDOS =
    'Não é possível excluir este cliente, pois existem pedidos vinculados ao seu cadastro.';

function ValidarCodigoPortal(const ATexto: string): Integer;
begin
  if not TryStrToInt(Trim(ATexto), Result) or (Result <= 0) then
    raise EValidacao.Create('O código do portal deve ser um número inteiro positivo.');
end;

function ValidarDadosCliente(ACodPortal: Integer; const ANome: string): string;
begin
  if ACodPortal <= 0 then
    raise EValidacao.Create('O código do portal deve ser um número inteiro positivo.');
  Result := Trim(ANome);
  if Result = '' then
    raise EValidacao.Create('Informe o nome do cliente.');
  if Length(Result) > TAMANHO_MAXIMO_NOME then
    raise EValidacao.CreateFmt('O nome pode ter no máximo %d caracteres.', [TAMANHO_MAXIMO_NOME]);
end;

constructor TServicoClientes.Create(ABanco: TBanco);
begin
  inherited Create;
  FBanco := ABanco;
end;

function TServicoClientes.ConsultarPorId(AClienteId: Integer;
  out ACliente: TClienteErp): Boolean;
var
  Achou: Boolean;
  Lido: TClienteErp;
begin
  ACliente := Default(TClienteErp);
  if AClienteId <= 0 then
    Exit(False);

  Achou := False;
  Lido := Default(TClienteErp);
  FBanco.Executar(
    function(ATx: TFDTransaction): Boolean
    begin
      Achou := TRepoCadastros.ClientePorId(ATx, AClienteId, Lido);
      Result := True;
    end);

  ACliente := Lido;
  Result := Achou;
end;

function TServicoClientes.Cadastrar(ACodPortal: Integer; const ANome: string): TResultadoCadastro;
var
  Nome: string;
  Resultado: TResultadoCadastro;
begin
  Nome := ValidarDadosCliente(ACodPortal, ANome);

  FBanco.Executar(
    function(ATx: TFDTransaction): Boolean
    var
      Existente: TClienteErp;
    begin
      Resultado := Default(TResultadoCadastro);
      if TRepoCadastros.ClientePorCodPortal(ATx, ACodPortal, Existente) then
      begin
        Resultado.Gravado := False;
        Resultado.ClienteId := Existente.Id;
        Resultado.Mensagem := Format(
          'O código do portal %d já está em uso pelo cliente %d (%s). ' +
          'O cadastro existente foi preservado.', [ACodPortal, Existente.Id, Existente.Nome]);
        Exit(False);
      end;

      Resultado.ClienteId := TRepoCadastros.InserirCliente(ATx, ACodPortal, Nome);
      Resultado.Gravado := True;
      Resultado.Mensagem := Format('Cliente %d cadastrado com o código do portal %d.',
        [Resultado.ClienteId, ACodPortal]);
      Result := True;
    end);

  Result := Resultado;
end;

function TServicoClientes.Alterar(AClienteId, ACodPortal: Integer;
  const ANome: string): TResultadoCadastro;
var
  Nome: string;
  Resultado: TResultadoCadastro;
begin
  if AClienteId <= 0 then
    raise EValidacao.Create('Selecione um cliente válido para alteração.');
  Nome := ValidarDadosCliente(ACodPortal, ANome);

  FBanco.Executar(
    function(ATx: TFDTransaction): Boolean
    var
      Atual, Existente: TClienteErp;
    begin
      Resultado := Default(TResultadoCadastro);
      if not TRepoCadastros.TravarClientePorId(ATx, AClienteId, Atual) then
      begin
        Resultado.Gravado := False;
        Resultado.Mensagem := Format(
          'Cliente %d não encontrado. Ele pode ter sido excluído por outra operação.',
          [AClienteId]);
        Exit(False);
      end;

      if TRepoCadastros.ClientePorCodPortal(ATx, ACodPortal, Existente) and
         (Existente.Id <> AClienteId) then
      begin
        Resultado.Gravado := False;
        Resultado.ClienteId := Existente.Id;
        Resultado.Mensagem := Format(
          'O código do portal %d já está em uso pelo cliente %d (%s). ' +
          'O cadastro existente foi preservado.', [ACodPortal, Existente.Id, Existente.Nome]);
        Exit(False);
      end;

      if not TRepoCadastros.AtualizarCliente(ATx, AClienteId, ACodPortal, Nome) then
      begin
        Resultado.Gravado := False;
        Resultado.Mensagem := Format(
          'Cliente %d não encontrado. Ele pode ter sido excluído por outra operação.',
          [AClienteId]);
        Exit(False);
      end;

      Resultado.Gravado := True;
      Resultado.ClienteId := AClienteId;
      Resultado.Mensagem := MSG_CLIENTE_ATUALIZADO;
      Result := True;
    end);

  Result := Resultado;
end;

function TServicoClientes.Excluir(AClienteId: Integer): TResultadoExclusao;
begin
  Result := Excluir(AClienteId, nil);
end;

function TServicoClientes.Excluir(AClienteId: Integer;
  const AConfirmar: TFunc<TClienteErp, Boolean>): TResultadoExclusao;
var
  Cliente: TClienteErp;
  Resultado: TResultadoExclusao;
begin
  if AClienteId <= 0 then
    raise EValidacao.Create('Selecione um cliente válido para exclusão.');

  Resultado := Default(TResultadoExclusao);
  Resultado.ClienteId := AClienteId;

  // A confirmação ocorre antes da transação de escrita para não manter travas abertas.
  if Assigned(AConfirmar) then
  begin
    if not ConsultarPorId(AClienteId, Cliente) then
    begin
      Resultado.Mensagem := Format(
        'Cliente %d não encontrado. Ele pode já ter sido excluído.', [AClienteId]);
      Exit(Resultado);
    end;
    if not AConfirmar(Cliente) then
    begin
      Resultado.Cancelado := True;
      Resultado.Mensagem := 'Exclusão cancelada.';
      Exit(Resultado);
    end;
  end;

  FBanco.Executar(
    function(ATx: TFDTransaction): Boolean
    var
      Atual: TClienteErp;
    begin
      Resultado := Default(TResultadoExclusao);
      Resultado.ClienteId := AClienteId;

      if not TRepoCadastros.TravarClientePorId(ATx, AClienteId, Atual) then
      begin
        Resultado.Mensagem := Format(
          'Cliente %d não encontrado. Ele pode já ter sido excluído.', [AClienteId]);
        Exit(False);
      end;

      if TRepoCadastros.ClientePossuiPedidos(ATx, AClienteId) then
      begin
        Resultado.Mensagem := MSG_CLIENTE_COM_PEDIDOS;
        Exit(False);
      end;

      try
        if not TRepoCadastros.ExcluirCliente(ATx, AClienteId) then
        begin
          Resultado.Mensagem := Format(
            'Cliente %d não encontrado. Ele pode já ter sido excluído.', [AClienteId]);
          Exit(False);
        end;
      except
        on E: Exception do
        begin
          if ErroDeChaveEstrangeira(E) then
          begin
            Resultado.Mensagem := MSG_CLIENTE_COM_PEDIDOS;
            Exit(False);
          end;
          raise;
        end;
      end;

      Resultado.Excluido := True;
      Resultado.Mensagem := MSG_CLIENTE_EXCLUIDO;
      Result := True;
    end);

  Result := Resultado;
end;

end.
