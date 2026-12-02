unit Sig.View.SelecionarProduto;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, System.UITypes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.ComCtrls,
  Sig.Tipos, Sig.Repo.Cadastros, Sig.Servico.Pedidos;

type
  TFrmSelecionarProduto = class(TForm)
    pnlTopo: TPanel;
    lblFiltro: TLabel;
    lblInfo: TLabel;
    edtFiltro: TEdit;
    btnPesquisar: TButton;
    lvProdutos: TListView;
    pnlSelecao: TPanel;
    lblQuantidade: TLabel;
    lblPreco: TLabel;
    lblSubtotal: TLabel;
    lblAviso: TLabel;
    edtQuantidade: TEdit;
    edtPreco: TEdit;
    btnConfirmar: TButton;
    btnCancelar: TButton;
    procedure btnPesquisarClick(Sender: TObject);
    procedure edtFiltroKeyPress(Sender: TObject; var Key: Char);
    procedure lvProdutosSelectItem(Sender: TObject; Item: TListItem; Selected: Boolean);
    procedure lvProdutosDblClick(Sender: TObject);
    procedure lvProdutosCustomDrawItem(Sender: TCustomListView; Item: TListItem;
      State: TCustomDrawState; var DefaultDraw: Boolean);
    procedure ValoresChange(Sender: TObject);
    procedure btnConfirmarClick(Sender: TObject);
  private
    FServico: TServicoPedidos;
    FProdutos: TArray<TProdutoEstoque>;
    FItemSelecionado: TItemPedidoManual;
    procedure CarregarProdutos(ASelecionarId: Integer = 0);
    function ProdutoAtual(out AProduto: TProdutoEstoque): Boolean;
    procedure AtualizarSubtotal;
    procedure Avisar(const ATexto: string; AFoco: TWinControl);
  public
    class function Executar(AOwner: TComponent; AServico: TServicoPedidos;
      out AItem: TItemPedidoManual): Boolean;
  end;

implementation

uses
  Sig.Banco, Sig.Mensagens, Sig.Servico.Estoque;

{$R *.dfm}

function FormatarNumeroMoeda(AValor: Currency): string;
var
  Formato: TFormatSettings;
begin
  Formato := TFormatSettings.Invariant;
  Formato.DecimalSeparator := ',';
  Formato.ThousandSeparator := '.';
  Result := FormatFloat('0.00', AValor, Formato);
end;

class function TFrmSelecionarProduto.Executar(AOwner: TComponent; AServico: TServicoPedidos;
  out AItem: TItemPedidoManual): Boolean;
var
  F: TFrmSelecionarProduto;
begin
  AItem := Default(TItemPedidoManual);
  F := TFrmSelecionarProduto.Create(AOwner);
  try
    F.FServico := AServico;
    F.lblAviso.Caption := '';
    F.CarregarProdutos;
    Result := F.ShowModal = mrOk;
    if Result then
      AItem := F.FItemSelecionado;
  finally
    F.Free;
  end;
end;

procedure TFrmSelecionarProduto.CarregarProdutos(ASelecionarId: Integer);
var
  I, IndiceSelecionar: Integer;
  P: TProdutoEstoque;
  Item: TListItem;
begin
  try
    FProdutos := FServico.ConsultarProdutosEstoque(edtFiltro.Text);
  except
    on E: Exception do
    begin
      FProdutos := nil;
      Avisar('Não foi possível consultar o estoque: ' + DescreverErroBanco(E), nil);
    end;
  end;

  IndiceSelecionar := 0;
  lvProdutos.Items.BeginUpdate;
  try
    lvProdutos.Items.Clear;
    for I := 0 to High(FProdutos) do
    begin
      P := FProdutos[I];
      Item := lvProdutos.Items.Add;
      Item.Caption := P.Id.ToString;
      Item.SubItems.Add(P.Descricao);
      Item.SubItems.Add(P.QtdFisica.ToString);
      Item.SubItems.Add(P.QtdReservada.ToString);
      Item.SubItems.Add(P.Disponivel.ToString);
      Item.SubItems.Add(FormatarMoeda(P.PrecoUnitario));
      Item.Data := Pointer(NativeInt(I));
      if (ASelecionarId > 0) and (P.Id = ASelecionarId) then
        IndiceSelecionar := I;
    end;
  finally
    lvProdutos.Items.EndUpdate;
  end;

  lblInfo.Caption := Format('%d produto(s) no estoque', [Length(FProdutos)]);
  if lvProdutos.Items.Count > 0 then
  begin
    if (IndiceSelecionar < 0) or (IndiceSelecionar >= lvProdutos.Items.Count) then
      IndiceSelecionar := 0;
    lvProdutos.Items[IndiceSelecionar].Selected := True;
    lvProdutos.Items[IndiceSelecionar].Focused := True;
  end
  else
  begin
    btnConfirmar.Enabled := False;
    AtualizarSubtotal;
  end;
end;

function TFrmSelecionarProduto.ProdutoAtual(out AProduto: TProdutoEstoque): Boolean;
var
  Indice: NativeInt;
begin
  AProduto := Default(TProdutoEstoque);
  Result := lvProdutos.Selected <> nil;
  if Result then
  begin
    Indice := NativeInt(lvProdutos.Selected.Data);
    Result := (Indice >= 0) and (Indice <= High(FProdutos));
    if Result then
      AProduto := FProdutos[Indice];
  end;
end;

procedure TFrmSelecionarProduto.Avisar(const ATexto: string; AFoco: TWinControl);
begin
  lblAviso.Caption := ATexto;
  if Assigned(AFoco) and AFoco.CanFocus then
  begin
    AFoco.SetFocus;
    if AFoco is TCustomEdit then
      TCustomEdit(AFoco).SelectAll;
  end;
end;

procedure TFrmSelecionarProduto.AtualizarSubtotal;
var
  Qtd: Integer;
  Preco, Total: Currency;
begin
  if TryStrToInt(Trim(edtQuantidade.Text), Qtd) and (Qtd > 0) and
     TextoEntradaParaMoeda(edtPreco.Text, Preco) and (Preco >= 0) then
  begin
    Total := ArredondarMoeda(Qtd * ArredondarMoeda(Preco));
    lblSubtotal.Caption := 'Total do item: ' + FormatarMoeda(Total);
  end
  else
    lblSubtotal.Caption := 'Total do item: R$ 0,00';
end;

procedure TFrmSelecionarProduto.btnPesquisarClick(Sender: TObject);
begin
  lblAviso.Caption := '';
  CarregarProdutos;
end;

procedure TFrmSelecionarProduto.edtFiltroKeyPress(Sender: TObject; var Key: Char);
begin
  if Key = #13 then
  begin
    Key := #0;
    btnPesquisar.Click;
  end;
end;

procedure TFrmSelecionarProduto.lvProdutosSelectItem(Sender: TObject; Item: TListItem;
  Selected: Boolean);
var
  P: TProdutoEstoque;
begin
  if not Selected then
  begin
    btnConfirmar.Enabled := lvProdutos.Selected <> nil;
    Exit;
  end;
  if ProdutoAtual(P) then
  begin
    lblAviso.Caption := '';
    edtPreco.Text := FormatarNumeroMoeda(P.PrecoUnitario);
    btnConfirmar.Enabled := True;
    AtualizarSubtotal;
  end;
end;

procedure TFrmSelecionarProduto.lvProdutosDblClick(Sender: TObject);
begin
  if (lvProdutos.Selected <> nil) and edtQuantidade.CanFocus then
  begin
    edtQuantidade.SetFocus;
    edtQuantidade.SelectAll;
  end;
end;

procedure TFrmSelecionarProduto.lvProdutosCustomDrawItem(Sender: TCustomListView; Item: TListItem;
  State: TCustomDrawState; var DefaultDraw: Boolean);
var
  Indice: NativeInt;
begin
  DefaultDraw := True;
  if Item.Selected then
    Exit;
  Indice := NativeInt(Item.Data);
  if (Indice >= 0) and (Indice <= High(FProdutos)) and (FProdutos[Indice].Disponivel <= 0) then
    Sender.Canvas.Font.Color := clGrayText
  else
    Sender.Canvas.Font.Color := clWindowText;
end;

procedure TFrmSelecionarProduto.ValoresChange(Sender: TObject);
begin
  AtualizarSubtotal;
end;

procedure TFrmSelecionarProduto.btnConfirmarClick(Sender: TObject);
var
  P: TProdutoEstoque;
  Quantidade, DisponivelAtual: Integer;
  Preco: Currency;
  Existe: Boolean;
begin
  lblAviso.Caption := '';
  if not ProdutoAtual(P) then
  begin
    Avisar('Selecione um produto na lista.', lvProdutos);
    Exit;
  end;

  try
    Quantidade := ValidarQuantidade(edtQuantidade.Text);
  except
    on E: EValidacao do
    begin
      Avisar(E.Message, edtQuantidade);
      Exit;
    end;
  end;

  if not TextoEntradaParaMoeda(edtPreco.Text, Preco) or (Preco < 0) then
  begin
    Avisar('Informe um preço unitário válido (maior ou igual a zero).', edtPreco);
    Exit;
  end;

  try
    Existe := FServico.ConsultarDisponivelProduto(P.Id, DisponivelAtual);
  except
    on E: Exception do
    begin
      Avisar('Não foi possível conferir o saldo no banco: ' + DescreverErroBanco(E), nil);
      Exit;
    end;
  end;

  if not Existe then
  begin
    Avisar(Format('O produto %d (%s) não possui registro de estoque.', [P.Id, P.Descricao]), nil);
    CarregarProdutos;
    Exit;
  end;

  if Quantidade > DisponivelAtual then
  begin
    Avisar(Format(
      'Estoque insuficiente para o produto %d (%s): solicitado %d, disponível %d.',
      [P.Id, P.Descricao, Quantidade, DisponivelAtual]), edtQuantidade);
    CarregarProdutos(P.Id);
    Exit;
  end;

  FItemSelecionado := Default(TItemPedidoManual);
  FItemSelecionado.ProdutoId := P.Id;
  FItemSelecionado.Descricao := P.Descricao;
  FItemSelecionado.Quantidade := Quantidade;
  FItemSelecionado.PrecoUnitario := ArredondarMoeda(Preco);
  ModalResult := mrOk;
end;

end.
