unit Sig.View.PedidoManual;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, System.UITypes,
  System.Generics.Collections,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.ComCtrls,
  Sig.Tipos, Sig.Repo.Cadastros, Sig.Servico.Pedidos;

type
  TFrmPedidoManual = class(TForm)
    grpDados: TGroupBox;
    lblNumero: TLabel;
    lblData: TLabel;
    lblCliente: TLabel;
    lblObservacao: TLabel;
    edtNumero: TEdit;
    dtpData: TDateTimePicker;
    cbxCliente: TComboBox;
    edtObservacao: TEdit;
    pnlAcoesItens: TPanel;
    lblItens: TLabel;
    btnAdicionarProduto: TButton;
    btnAlterarQuantidade: TButton;
    btnRemoverProduto: TButton;
    lvItens: TListView;
    pnlRodape: TPanel;
    lblTotal: TLabel;
    lblAviso: TLabel;
    btnGravar: TButton;
    btnCancelar: TButton;
    procedure FormDestroy(Sender: TObject);
    procedure btnAdicionarProdutoClick(Sender: TObject);
    procedure btnAlterarQuantidadeClick(Sender: TObject);
    procedure btnRemoverProdutoClick(Sender: TObject);
    procedure lvItensSelectItem(Sender: TObject; Item: TListItem; Selected: Boolean);
    procedure lvItensDblClick(Sender: TObject);
    procedure btnGravarClick(Sender: TObject);
  private
    FServico: TServicoPedidos;
    FClientes: TArray<TClienteErp>;
    FItens: TList<TItemPedidoManual>;
    FPedidoId: Integer;
    procedure Inicializar;
    procedure AtualizarListaItens(ASelecionarIndice: Integer = -1);
    procedure AtualizarBotoesItens;
    procedure AtualizarTotal;
    function IndiceProduto(AProdutoId: Integer): Integer;
    function IndiceSelecionado: Integer;
    procedure Avisar(const ATexto: string; AFoco: TWinControl);
  public
    class function Executar(AOwner: TComponent; AServico: TServicoPedidos;
      out APedidoId: Integer): Boolean;
  end;

implementation

uses
  Sig.Banco, Sig.Mensagens, Sig.Servico.Estoque, Sig.View.SelecionarProduto;

{$R *.dfm}

class function TFrmPedidoManual.Executar(AOwner: TComponent; AServico: TServicoPedidos;
  out APedidoId: Integer): Boolean;
var
  F: TFrmPedidoManual;
begin
  APedidoId := 0;
  F := TFrmPedidoManual.Create(AOwner);
  try
    F.FServico := AServico;
    F.FItens := TList<TItemPedidoManual>.Create;
    F.Inicializar;
    Result := F.ShowModal = mrOk;
    if Result then
      APedidoId := F.FPedidoId;
  finally
    F.Free;
  end;
end;

procedure TFrmPedidoManual.FormDestroy(Sender: TObject);
begin
  FItens.Free;
end;

procedure TFrmPedidoManual.Inicializar;
var
  C: TClienteErp;
begin
  lblAviso.Caption := '';
  dtpData.Date := Date;

  try
    edtNumero.Text := Format('%d (automático)', [FServico.ProximoNumeroPedido]);
    FClientes := FServico.ListarClientes;
  except
    on E: Exception do
    begin
      FClientes := nil;
      edtNumero.Text := '(automático)';
      Avisar('Não foi possível carregar os dados iniciais: ' + DescreverErroBanco(E), nil);
    end;
  end;

  cbxCliente.Items.BeginUpdate;
  try
    cbxCliente.Items.Clear;
    for C in FClientes do
      cbxCliente.Items.Add(Format('%d - %s (portal %d)', [C.Id, C.Nome, C.CodPortal]));
  finally
    cbxCliente.Items.EndUpdate;
  end;
  if cbxCliente.Items.Count > 0 then
    cbxCliente.ItemIndex := -1;

  AtualizarListaItens;
end;

procedure TFrmPedidoManual.Avisar(const ATexto: string; AFoco: TWinControl);
begin
  lblAviso.Caption := ATexto;
  if Assigned(AFoco) and AFoco.CanFocus then
    AFoco.SetFocus;
end;

function TFrmPedidoManual.IndiceProduto(AProdutoId: Integer): Integer;
var
  I: Integer;
begin
  for I := 0 to FItens.Count - 1 do
    if FItens[I].ProdutoId = AProdutoId then
      Exit(I);
  Result := -1;
end;

function TFrmPedidoManual.IndiceSelecionado: Integer;
begin
  if lvItens.Selected <> nil then
    Result := lvItens.Selected.Index
  else
    Result := -1;
end;

procedure TFrmPedidoManual.AtualizarBotoesItens;
var
  TemSelecao: Boolean;
begin
  TemSelecao := IndiceSelecionado >= 0;
  btnAlterarQuantidade.Enabled := TemSelecao;
  btnRemoverProduto.Enabled := TemSelecao;
end;

procedure TFrmPedidoManual.AtualizarTotal;
var
  Total: Currency;
  Item: TItemPedidoManual;
begin
  Total := 0;
  for Item in FItens do
    Total := Total + Item.TotalLiquido;
  Total := ArredondarMoeda(Total);
  lblTotal.Caption := 'Total do pedido: ' + FormatarMoeda(Total);
end;

procedure TFrmPedidoManual.AtualizarListaItens(ASelecionarIndice: Integer);
var
  I: Integer;
  It: TItemPedidoManual;
  Li: TListItem;
begin
  lvItens.Items.BeginUpdate;
  try
    lvItens.Items.Clear;
    for I := 0 to FItens.Count - 1 do
    begin
      It := FItens[I];
      Li := lvItens.Items.Add;
      Li.Caption := It.ProdutoId.ToString;
      Li.SubItems.Add(It.Descricao);
      Li.SubItems.Add(It.Quantidade.ToString);
      Li.SubItems.Add(FormatarMoeda(It.PrecoUnitario));
      Li.SubItems.Add(FormatarMoeda(It.TotalLiquido));
    end;
  finally
    lvItens.Items.EndUpdate;
  end;

  if (ASelecionarIndice >= 0) and (ASelecionarIndice < lvItens.Items.Count) then
  begin
    lvItens.Items[ASelecionarIndice].Selected := True;
    lvItens.Items[ASelecionarIndice].Focused := True;
  end
  else if lvItens.Items.Count > 0 then
  begin
    lvItens.Items[lvItens.Items.Count - 1].Selected := True;
    lvItens.Items[lvItens.Items.Count - 1].Focused := True;
  end;

  AtualizarBotoesItens;
  AtualizarTotal;
end;

procedure TFrmPedidoManual.lvItensSelectItem(Sender: TObject; Item: TListItem; Selected: Boolean);
begin
  AtualizarBotoesItens;
end;

procedure TFrmPedidoManual.lvItensDblClick(Sender: TObject);
begin
  if btnAlterarQuantidade.Enabled then
    btnAlterarQuantidade.Click;
end;

procedure TFrmPedidoManual.btnAdicionarProdutoClick(Sender: TObject);
var
  NovoItem, Existente: TItemPedidoManual;
  Idx: Integer;
begin
  lblAviso.Caption := '';
  if not TFrmSelecionarProduto.Executar(Self, FServico, NovoItem) then
    Exit;

  Idx := IndiceProduto(NovoItem.ProdutoId);
  if Idx >= 0 then
  begin
    Existente := FItens[Idx];
    if MessageDlg(Format(
      'O produto %d (%s) já está no pedido com quantidade %d.' + sLineBreak +
      'Deseja atualizar a quantidade para %d e o preço unitário para %s?',
      [Existente.ProdutoId, Existente.Descricao, Existente.Quantidade,
       NovoItem.Quantidade, FormatarMoeda(NovoItem.PrecoUnitario)]),
      mtConfirmation, [mbYes, mbNo], 0) = mrYes then
    begin
      FItens[Idx] := NovoItem;
      AtualizarListaItens(Idx);
    end;
    Exit;
  end;

  FItens.Add(NovoItem);
  AtualizarListaItens(FItens.Count - 1);
end;

procedure TFrmPedidoManual.btnAlterarQuantidadeClick(Sender: TObject);
var
  Idx, NovaQtd, DisponivelAtual: Integer;
  Item: TItemPedidoManual;
  TextoQtd: string;
  Existe: Boolean;
begin
  lblAviso.Caption := '';
  Idx := IndiceSelecionado;
  if Idx < 0 then
    Exit;
  Item := FItens[Idx];

  try
    Existe := FServico.ConsultarDisponivelProduto(Item.ProdutoId, DisponivelAtual);
  except
    on E: Exception do
    begin
      Avisar('Não foi possível consultar o estoque: ' + DescreverErroBanco(E), nil);
      Exit;
    end;
  end;

  if not Existe then
  begin
    Avisar(Format('O produto %d (%s) não possui registro de estoque.',
      [Item.ProdutoId, Item.Descricao]), nil);
    Exit;
  end;

  TextoQtd := Item.Quantidade.ToString;
  if not InputQuery('Alterar quantidade',
    Format('Produto %d - %s' + sLineBreak + 'Estoque disponível atual: %d' + sLineBreak +
      'Nova quantidade:', [Item.ProdutoId, Item.Descricao, DisponivelAtual]),
    TextoQtd) then
    Exit;

  try
    NovaQtd := ValidarQuantidade(TextoQtd);
  except
    on E: EValidacao do
    begin
      Avisar(E.Message, nil);
      Exit;
    end;
  end;

  if NovaQtd > DisponivelAtual then
  begin
    Avisar(Format(
      'Estoque insuficiente para o produto %d (%s): solicitado %d, disponível %d.',
      [Item.ProdutoId, Item.Descricao, NovaQtd, DisponivelAtual]), nil);
    Exit;
  end;

  Item.Quantidade := NovaQtd;
  FItens[Idx] := Item;
  AtualizarListaItens(Idx);
end;

procedure TFrmPedidoManual.btnRemoverProdutoClick(Sender: TObject);
var
  Idx: Integer;
begin
  lblAviso.Caption := '';
  Idx := IndiceSelecionado;
  if Idx < 0 then
    Exit;
  FItens.Delete(Idx);
  if Idx >= FItens.Count then
    Idx := FItens.Count - 1;
  AtualizarListaItens(Idx);
end;

procedure TFrmPedidoManual.btnGravarClick(Sender: TObject);
var
  Pedido: TPedidoManual;
  Resultado: TResultadoPedidoManual;
begin
  lblAviso.Caption := '';
  if (cbxCliente.ItemIndex < 0) or (cbxCliente.ItemIndex > High(FClientes)) then
  begin
    Avisar('Selecione um cliente para o pedido.', cbxCliente);
    Exit;
  end;
  if FItens.Count = 0 then
  begin
    Avisar('Adicione pelo menos um produto ao pedido.', btnAdicionarProduto);
    Exit;
  end;

  Pedido := Default(TPedidoManual);
  Pedido.ClienteId := FClientes[cbxCliente.ItemIndex].Id;
  if Trunc(dtpData.Date) = Date then
    Pedido.DataPedido := 0 // usa CURRENT_TIMESTAMP do Firebird
  else
    Pedido.DataPedido := Trunc(dtpData.Date) + Frac(Now);
  Pedido.Observacao := Trim(edtObservacao.Text);
  Pedido.Itens := FItens.ToArray;

  try
    Screen.Cursor := crHourGlass;
    try
      Resultado := FServico.IncluirManual(Pedido);
    finally
      Screen.Cursor := crDefault;
    end;
  except
    on E: EValidacao do
    begin
      Avisar(E.Message, nil);
      Exit;
    end;
    on E: Exception do
    begin
      Avisar('Não foi possível gravar o pedido: ' + DescreverErroBanco(E), nil);
      MessageDlg('Não foi possível gravar o pedido: ' + DescreverErroBanco(E),
        mtWarning, [mbOK], 0);
      Exit;
    end;
  end;

  if not Resultado.Gravado then
  begin
    Avisar(Resultado.Mensagem, nil);
    MessageDlg(Resultado.Mensagem, mtWarning, [mbOK], 0);
    Exit;
  end;

  MessageDlg(Resultado.Mensagem, mtInformation, [mbOK], 0);
  FPedidoId := Resultado.PedidoId;
  ModalResult := mrOk;
end;

end.
