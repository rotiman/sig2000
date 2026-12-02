unit Sig.View.PedidosPortal;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, System.UITypes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.ComCtrls,
  Sig.Tipos;

type
  TFrmPedidosPortal = class(TForm)
    pnlTopo: TPanel;
    lblInfo: TLabel;
    lblDica: TLabel;
    chkSoNaoImportados: TCheckBox;
    btnAtualizar: TButton;
    lvPedidos: TListView;
    pnlRodape: TPanel;
    btnImportarSelecionado: TButton;
    btnFechar: TButton;
    procedure btnAtualizarClick(Sender: TObject);
    procedure chkSoNaoImportadosClick(Sender: TObject);
    procedure btnImportarSelecionadoClick(Sender: TObject);
    procedure lvPedidosDblClick(Sender: TObject);
    procedure lvPedidosSelectItem(Sender: TObject; Item: TListItem; Selected: Boolean);
    procedure lvPedidosCustomDrawItem(Sender: TCustomListView; Item: TListItem; State: TCustomDrawState; var DefaultDraw: Boolean);
  private
    FCarregar: TFunc<TListaPortal>;
    FLista: TListaPortal;
    FNumero: Integer;
    procedure Carregar;
    procedure Preencher;
    procedure AtualizarBotao;
    function Selecionado(out APedido: TResumoPedidoPortal): Boolean;
  public
    class function Executar(AOwner: TComponent; const ACarregar: TFunc<TListaPortal>;
      out ANumero: Integer): Boolean;
  end;

function DescreverSituacaoNoErp(const APedido: TResumoPedidoPortal): string;

implementation

uses
  Sig.Mensagens;

{$R *.dfm}

function DescreverUltimoStatus(const AStatus: string): string;
var
  Status: TStatusTentativa;
begin
  if not TextoParaStatus(AStatus, Status) then
    Exit(LowerCase(AStatus));
  case Status of
    stEmAndamento: Result := 'importação em andamento';
    stImportado, stJaImportado: Result := 'importado';
    stNaoEncontrado: Result := 'não encontrado no portal';
    stFalhaAutenticacao: Result := 'falha de autenticação no portal';
    stFalhaApi: Result := 'falha de comunicação com o portal';
    stRejeitadoCadastro: Result := 'rejeitado por cadastro faltando';
    stEstoqueInsuficiente: Result := 'rejeitado por estoque insuficiente';
    stFalhaGravacao: Result := 'falha ao gravar no banco';
  else
    Result := LowerCase(AStatus);
  end;
end;

function DescreverSituacaoNoErp(const APedido: TResumoPedidoPortal): string;
begin
  if APedido.PedidoId > 0 then
    Result := Format('Importado - venda %d', [APedido.PedidoId])
  else if APedido.UltimoStatus <> '' then
    Result := 'Não importado (última tentativa: ' + DescreverUltimoStatus(APedido.UltimoStatus) + ')'
  else
    Result := 'Não importado';
end;

function DescreverFalha(const ALista: TListaPortal): string;
begin
  case ALista.Situacao of
    scFalhaAutenticacao: Result := 'Falha de autenticação no portal';
    scNaoEncontrado: Result := 'O portal não encontrou a lista de pedidos';
  else
    Result := 'Falha de comunicação com o portal';
  end;
  if ALista.Detalhe <> '' then
    Result := Result + ': ' + ALista.Detalhe;
  Result := Result + '.';
end;

class function TFrmPedidosPortal.Executar(AOwner: TComponent;
  const ACarregar: TFunc<TListaPortal>; out ANumero: Integer): Boolean;
var
  F: TFrmPedidosPortal;
begin
  ANumero := 0;
  F := TFrmPedidosPortal.Create(AOwner);
  try
    F.FCarregar := ACarregar;
    F.Carregar;
    Result := F.ShowModal = mrOk;
    if Result then
      ANumero := F.FNumero;
  finally
    F.Free;
  end;
end;

procedure TFrmPedidosPortal.Carregar;
begin
  try
    FLista := FCarregar();
  except
    on E: Exception do
    begin
      FLista := Default(TListaPortal);
      FLista.Situacao := scFalhaApi;
      FLista.Detalhe := E.Message;
    end;
  end;
  Preencher;
end;

procedure TFrmPedidosPortal.Preencher;
var
  I, Importados: Integer;
  Pedido: TResumoPedidoPortal;
  Item: TListItem;
begin
  lvPedidos.Items.BeginUpdate;
  try
    lvPedidos.Items.Clear;
    if FLista.Situacao <> scSucesso then
    begin
      lblInfo.Font.Color := clRed;
      lblInfo.Caption := 'Não foi possível consultar os pedidos do portal.';
      lblDica.Caption := DescreverFalha(FLista);
      Exit;
    end;

    Importados := 0;
    for I := 0 to High(FLista.Pedidos) do
    begin
      Pedido := FLista.Pedidos[I];
      if Pedido.PedidoId > 0 then
        Inc(Importados);
      if chkSoNaoImportados.Checked and (Pedido.PedidoId > 0) then
        Continue;
      Item := lvPedidos.Items.Add;
      Item.Caption := Pedido.Numero.ToString;
      Item.SubItems.Add(Pedido.ClientePortal.ToString);
      Item.SubItems.Add(Pedido.QtdItens.ToString);
      Item.SubItems.Add(Pedido.QtdUnidades.ToString);
      Item.SubItems.Add(FormatarMoeda(Pedido.TotalLiquido));
      Item.SubItems.Add(DescreverSituacaoNoErp(Pedido));
      Item.Data := Pointer(NativeInt(I));
    end;

    lblInfo.Font.Color := clWindowText;
    lblInfo.Caption := Format('%d pedido(s) no portal: %d já importado(s), %d ainda não.',
      [Length(FLista.Pedidos), Importados, Length(FLista.Pedidos) - Importados]);
    if lvPedidos.Items.Count = 0 then
      lblDica.Caption := 'Nenhum pedido para mostrar com o filtro atual.'
    else
      lblDica.Caption := 'Selecione um pedido e clique em "Importar selecionado" ' +
        '(ou dê dois cliques nele).';
  finally
    lvPedidos.Items.EndUpdate;
    if lvPedidos.Items.Count > 0 then
    begin
      lvPedidos.Items[0].Selected := True;
      lvPedidos.Items[0].Focused := True;
    end;
    AtualizarBotao;
  end;
end;

procedure TFrmPedidosPortal.AtualizarBotao;
begin
  btnImportarSelecionado.Enabled := lvPedidos.Selected <> nil;
end;

function TFrmPedidosPortal.Selecionado(out APedido: TResumoPedidoPortal): Boolean;
var
  Indice: NativeInt;
begin
  APedido := Default(TResumoPedidoPortal);
  Result := lvPedidos.Selected <> nil;
  if Result then
  begin
    Indice := NativeInt(lvPedidos.Selected.Data);
    Result := (Indice >= 0) and (Indice <= High(FLista.Pedidos));
    if Result then
      APedido := FLista.Pedidos[Indice];
  end;
end;

procedure TFrmPedidosPortal.btnAtualizarClick(Sender: TObject);
begin
  Carregar;
end;

procedure TFrmPedidosPortal.chkSoNaoImportadosClick(Sender: TObject);
begin
  Preencher;
end;

procedure TFrmPedidosPortal.btnImportarSelecionadoClick(Sender: TObject);
var
  Pedido: TResumoPedidoPortal;
begin
  if not Selecionado(Pedido) then
    Exit;
  if (Pedido.PedidoId > 0) and (MessageDlg(Format(
    'O pedido %d já está no SIG como a venda %d.' + sLineBreak +
    'Importar de novo apenas registra a tentativa como JA_IMPORTADO. Continuar?',
    [Pedido.Numero, Pedido.PedidoId]), mtConfirmation, [mbYes, mbNo], 0) <> mrYes) then
    Exit;
  FNumero := Pedido.Numero;
  ModalResult := mrOk;
end;

procedure TFrmPedidosPortal.lvPedidosDblClick(Sender: TObject);
begin
  if btnImportarSelecionado.Enabled then
    btnImportarSelecionado.Click;
end;

procedure TFrmPedidosPortal.lvPedidosSelectItem(Sender: TObject; Item: TListItem;
  Selected: Boolean);
begin
  AtualizarBotao;
end;

procedure TFrmPedidosPortal.lvPedidosCustomDrawItem(Sender: TCustomListView; Item: TListItem;
  State: TCustomDrawState; var DefaultDraw: Boolean);
var
  Indice: NativeInt;
begin
  DefaultDraw := True;
  if Item.Selected then
    Exit;
  Indice := NativeInt(Item.Data);
  if (Indice < 0) or (Indice > High(FLista.Pedidos)) then
    Exit;
  if FLista.Pedidos[Indice].PedidoId > 0 then
    Sender.Canvas.Font.Color := clGreen
  else if FLista.Pedidos[Indice].UltimoStatus <> '' then
    Sender.Canvas.Font.Color := clMaroon
  else
    Sender.Canvas.Font.Color := clWindowText;
end;

end.
