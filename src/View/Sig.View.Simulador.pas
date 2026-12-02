unit Sig.View.Simulador;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, System.UITypes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls,
  Sig.Config;

type
  TFrmSimulador = class(TForm)
    chkAtivo: TCheckBox;
    lblCenario: TLabel;
    cbxCenario: TComboBox;
    btnAplicarCenario: TButton;
    lblDescricaoCenario: TLabel;
    grpRespostas: TGroupBox;
    lblLogin: TLabel;
    cbxLogin: TComboBox;
    lblConsulta: TLabel;
    cbxConsulta: TComboBox;
    lblRenovacao: TLabel;
    cbxRenovacao: TComboBox;
    lblConsultaRepetida: TLabel;
    cbxConsultaRepetida: TComboBox;
    lblAtraso: TLabel;
    edtAtraso: TEdit;
    lblPausa: TLabel;
    edtPausa: TEdit;
    grpCarrinho: TGroupBox;
    lblModelo: TLabel;
    cbxModelo: TComboBox;
    btnUsarModelo: TButton;
    memCarrinho: TMemo;
    lblCarrinhoAjuda: TLabel;
    pnlBotoes: TPanel;
    btnSalvar: TButton;
    btnCancelar: TButton;
    procedure FormCreate(Sender: TObject);
    procedure cbxCenarioChange(Sender: TObject);
    procedure btnAplicarCenarioClick(Sender: TObject);
    procedure btnUsarModeloClick(Sender: TObject);
    procedure btnSalvarClick(Sender: TObject);
  private
    FSimulacao: TConfigSimulacao;
    procedure Exibir(const ASimulacao: TConfigSimulacao);
    function LerTela(out ASimulacao: TConfigSimulacao): Boolean;
    procedure DefinirStatus(ACombo: TComboBox; AStatus: Integer);
    function LerStatus(ACombo: TComboBox): Integer;
  public
    class function Executar(AOwner: TComponent; var ASimulacao: TConfigSimulacao): Boolean;
  end;

implementation

uses
  System.JSON,
  Sig.Portal.Simulado;

{$R *.dfm}

type
  TCenario = record
    Nome: string;
    Descricao: string;
    Login, Consulta, Renovacao, ConsultaRepetida: Integer;
    PausaMs: Integer;
    Modelo: Integer;
  end;

const
  PAUSA_MAXIMA_MS = 60000;
  ATRASO_MAXIMO_MS = 60000;

  STATUS_HTTP: array[0..6] of Integer = (200, 400, 401, 404, 500, 503, 0);
  STATUS_TEXTO_HTTP: array[0..6] of string = (
    '200 - OK',
    '400 - requisição inválida',
    '401 - não autorizado',
    '404 - não encontrado',
    '500 - erro interno',
    '503 - serviço indisponível',
    '0 - sem resposta (tempo limite)');

function Cenario(const ANome, ADescricao: string; ALogin, AConsulta, ARenovacao,
  AConsultaRepetida, APausaMs, AModelo: Integer): TCenario;
begin
  Result.Nome := ANome;
  Result.Descricao := ADescricao;
  Result.Login := ALogin;
  Result.Consulta := AConsulta;
  Result.Renovacao := ARenovacao;
  Result.ConsultaRepetida := AConsultaRepetida;
  Result.PausaMs := APausaMs;
  Result.Modelo := AModelo;
end;

function Cenarios: TArray<TCenario>;
begin
  Result := [
    Cenario('Normal - todas as respostas 200 (pedido 1 da DummyJSON)',
      'O portal responde normalmente com o carrinho do pedido 1 (cliente 1, quatro produtos).',
      200, 200, 200, 200, 0, 0),
    Cenario('CA08a - token expirado na busca, renovação aceita',
      'A busca devolve 401; o sistema renova a sessão, repete a busca uma vez e conclui ' +
      'a MESMA tentativa. O carrinho é o do pedido 1 (4 unidades do produto 501): ' +
      'registre antes uma entrada de 2 unidades e importe um número ainda não importado.',
      200, 401, 200, 200, 0, 0),
    Cenario('CA08b - token expirado na busca, renovação recusada',
      'A busca devolve 401 e a renovação também é recusada. Resultado esperado: ' +
      'FALHA_AUTENTICACAO indicando a etapa de renovação.',
      200, 401, 401, 200, 0, 0),
    Cenario('CA09a - pedido inexistente (404)',
      'Resultado esperado: NAO_ENCONTRADO.',
      200, 404, 200, 200, 0, 0),
    Cenario('CA09b - portal indisponível (503)',
      'Resultado esperado: FALHA_API indicando a causa.',
      200, 503, 200, 200, 0, 0),
    Cenario('Extra - login recusado (401)',
      'Resultado esperado: FALHA_AUTENTICACAO indicando a etapa de login.',
      401, 200, 200, 200, 0, 0),
    Cenario('Extra - busca recusada mesmo após renovar (401)',
      'A renovação é aceita, mas a busca repetida também devolve 401. O sistema não ' +
      'repete de novo. Resultado esperado: FALHA_AUTENTICACAO.',
      200, 401, 200, 401, 0, 0),
    Cenario('Extra - tempo limite esgotado na busca',
      'A busca fica sem resposta. Resultado esperado: FALHA_API (tempo limite).',
      200, 0, 200, 200, 0, 0),
    Cenario('CA10a/b - produto 9999 sem cadastro',
      'Cliente 2 com os produtos 113 e 9999. Resultado esperado: REJEITADO_CADASTRO. ' +
      'Para o CA10b, execute sql\testes\CA10b_cadastrar_produto_9999.sql e use ' +
      'Tentar novamente.',
      200, 200, 200, 200, 0, 1),
    Cenario('CA10c a f - cliente 9999 sem cadastro',
      'Uma unidade do produto 113 para o cliente 9999. Resultado esperado: ' +
      'REJEITADO_CADASTRO com a opção Cadastrar cliente (código 9999 já preenchido).',
      200, 200, 200, 200, 0, 2),
    Cenario('CA11 - falha de gravação no item 2',
      'Dois itens. Antes de importar, execute sql\testes\CA11_ativar_falha_item2.sql. ' +
      'Resultado esperado: FALHA_GRAVACAO e nada gravado da venda.',
      200, 200, 200, 200, 0, 3),
    Cenario('CA12 a CA14 - concorrência (pausa de 8 s antes de confirmar)',
      'Quatro unidades do produto 162 (interno 501). A transação da venda fica aberta ' +
      'por 8 s antes do commit. Abra uma segunda instância e importe em seguida ' +
      '(veja o README).',
      200, 200, 200, 200, 8000, 4)];
end;

class function TFrmSimulador.Executar(AOwner: TComponent;
  var ASimulacao: TConfigSimulacao): Boolean;
var
  F: TFrmSimulador;
begin
  F := TFrmSimulador.Create(AOwner);
  try
    F.FSimulacao := ASimulacao;
    F.Exibir(ASimulacao);
    Result := F.ShowModal = mrOk;
    if Result then
      ASimulacao := F.FSimulacao;
  finally
    F.Free;
  end;
end;

procedure TFrmSimulador.FormCreate(Sender: TObject);
var
  Combos: TArray<TComboBox>;
  Combo: TComboBox;
  I: Integer;
begin
  Combos := [cbxLogin, cbxConsulta, cbxRenovacao, cbxConsultaRepetida];
  for Combo in Combos do
  begin
    Combo.Items.Clear;
    for I := Low(STATUS_TEXTO_HTTP) to High(STATUS_TEXTO_HTTP) do
      Combo.Items.Add(STATUS_TEXTO_HTTP[I]);
  end;

  cbxCenario.Items.Clear;
  for var C in Cenarios do
    cbxCenario.Items.Add(C.Nome);
  cbxCenario.ItemIndex := 0;
  cbxCenarioChange(nil);

  cbxModelo.Items.Clear;
  for var M in ModelosDeCarrinho do
    cbxModelo.Items.Add(M.Nome);
  cbxModelo.ItemIndex := 0;
end;

procedure TFrmSimulador.DefinirStatus(ACombo: TComboBox; AStatus: Integer);
var
  I: Integer;
begin
  for I := Low(STATUS_HTTP) to High(STATUS_HTTP) do
    if STATUS_HTTP[I] = AStatus then
    begin
      ACombo.ItemIndex := I;
      Exit;
    end;
  ACombo.ItemIndex := ACombo.Items.Add(IntToStr(AStatus));
end;

function TFrmSimulador.LerStatus(ACombo: TComboBox): Integer;
var
  Texto: string;
  P: Integer;
begin
  if ACombo.ItemIndex < 0 then
    Exit(200);
  Texto := ACombo.Items[ACombo.ItemIndex];
  P := Pos(' ', Texto);
  if P > 0 then
    Texto := Copy(Texto, 1, P - 1);
  Result := StrToIntDef(Texto, 200);
end;

procedure TFrmSimulador.Exibir(const ASimulacao: TConfigSimulacao);
begin
  chkAtivo.Checked := ASimulacao.Ativo;
  DefinirStatus(cbxLogin, ASimulacao.StatusLogin);
  DefinirStatus(cbxConsulta, ASimulacao.StatusConsulta);
  DefinirStatus(cbxRenovacao, ASimulacao.StatusRenovacao);
  DefinirStatus(cbxConsultaRepetida, ASimulacao.StatusConsultaRepetida);
  edtAtraso.Text := IntToStr(ASimulacao.AtrasoMs);
  edtPausa.Text := IntToStr(ASimulacao.PausaAntesConfirmarMs);
  memCarrinho.Text := ASimulacao.CarrinhoJson;
end;

procedure TFrmSimulador.cbxCenarioChange(Sender: TObject);
var
  Lista: TArray<TCenario>;
begin
  Lista := Cenarios;
  if (cbxCenario.ItemIndex >= 0) and (cbxCenario.ItemIndex <= High(Lista)) then
    lblDescricaoCenario.Caption := Lista[cbxCenario.ItemIndex].Descricao
  else
    lblDescricaoCenario.Caption := '';
end;

procedure TFrmSimulador.btnAplicarCenarioClick(Sender: TObject);
var
  Lista: TArray<TCenario>;
  Modelos: TArray<TModeloCarrinho>;
  C: TCenario;
begin
  Lista := Cenarios;
  if (cbxCenario.ItemIndex < 0) or (cbxCenario.ItemIndex > High(Lista)) then
    Exit;
  C := Lista[cbxCenario.ItemIndex];
  Modelos := ModelosDeCarrinho;

  chkAtivo.Checked := True;
  DefinirStatus(cbxLogin, C.Login);
  DefinirStatus(cbxConsulta, C.Consulta);
  DefinirStatus(cbxRenovacao, C.Renovacao);
  DefinirStatus(cbxConsultaRepetida, C.ConsultaRepetida);
  edtAtraso.Text := '0';
  edtPausa.Text := IntToStr(C.PausaMs);
  if (C.Modelo >= 0) and (C.Modelo <= High(Modelos)) then
  begin
    cbxModelo.ItemIndex := C.Modelo;
    memCarrinho.Text := Modelos[C.Modelo].Json;
  end;
end;

procedure TFrmSimulador.btnUsarModeloClick(Sender: TObject);
var
  Modelos: TArray<TModeloCarrinho>;
begin
  Modelos := ModelosDeCarrinho;
  if (cbxModelo.ItemIndex >= 0) and (cbxModelo.ItemIndex <= High(Modelos)) then
    memCarrinho.Text := Modelos[cbxModelo.ItemIndex].Json;
end;

function TFrmSimulador.LerTela(out ASimulacao: TConfigSimulacao): Boolean;
var
  Atraso, Pausa: Integer;
  Json: string;
  Valor: TJSONValue;
begin
  Result := False;
  ASimulacao := FSimulacao;

  if not TryStrToInt(Trim(edtAtraso.Text), Atraso) or (Atraso < 0) or
    (Atraso > ATRASO_MAXIMO_MS) then
  begin
    MessageDlg(Format('Atraso inválido. Use de 0 a %d ms.', [ATRASO_MAXIMO_MS]),
      mtWarning, [mbOK], 0);
    edtAtraso.SetFocus;
    Exit;
  end;
  if not TryStrToInt(Trim(edtPausa.Text), Pausa) or (Pausa < 0) or
    (Pausa > PAUSA_MAXIMA_MS) then
  begin
    MessageDlg(Format('Pausa inválida. Use de 0 a %d ms.', [PAUSA_MAXIMA_MS]),
      mtWarning, [mbOK], 0);
    edtPausa.SetFocus;
    Exit;
  end;

  Json := memCarrinho.Lines.Text;
  Json := Trim(Json.Replace(#13#10, ' ').Replace(#13, ' ').Replace(#10, ' '));
  if Json <> '' then
  begin
    Valor := TJSONObject.ParseJSONValue(Json.Replace('{ID}', '1'));
    try
      if not (Valor is TJSONObject) then
      begin
        MessageDlg('O carrinho simulado não é um objeto JSON válido. ' +
          'Deixe vazio para usar o pedido 1 da DummyJSON.', mtWarning, [mbOK], 0);
        memCarrinho.SetFocus;
        Exit;
      end;
    finally
      Valor.Free;
    end;
  end;

  ASimulacao.Ativo := chkAtivo.Checked;
  ASimulacao.StatusLogin := LerStatus(cbxLogin);
  ASimulacao.StatusConsulta := LerStatus(cbxConsulta);
  ASimulacao.StatusRenovacao := LerStatus(cbxRenovacao);
  ASimulacao.StatusConsultaRepetida := LerStatus(cbxConsultaRepetida);
  ASimulacao.AtrasoMs := Atraso;
  ASimulacao.PausaAntesConfirmarMs := Pausa;
  ASimulacao.CarrinhoJson := Json;
  Result := True;
end;

procedure TFrmSimulador.btnSalvarClick(Sender: TObject);
var
  Simulacao: TConfigSimulacao;
begin
  if not LerTela(Simulacao) then
    Exit;
  FSimulacao := Simulacao;
  ModalResult := mrOk;
end;

end.
