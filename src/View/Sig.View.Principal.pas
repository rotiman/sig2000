unit Sig.View.Principal;

interface

uses
  Winapi.Windows, Winapi.Messages,
  System.SysUtils, System.Variants, System.Classes, System.UITypes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls,
  Vcl.ComCtrls, Vcl.Grids, Vcl.DBGrids,
  Data.DB,
  FireDAC.Stan.Param, FireDAC.Comp.Client,
  Sig.Tipos, Sig.Config, Sig.Banco, Sig.Repo.Estoque,
  Sig.Servico.Importacao, Sig.Servico.Estoque, Sig.Servico.Clientes, Sig.Servico.Pedidos;

type
  TFrmPrincipal = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    lblModoPortal: TLabel;
    btnConfiguracao: TButton;
    btnSimulador: TButton;
    stbStatus: TStatusBar;
    pgcPrincipal: TPageControl;
    tsImportacao: TTabSheet;
    pnlImportar: TPanel;
    lblNumero: TLabel;
    edtNumero: TEdit;
    btnImportar: TButton;
    btnPedidosPortal: TButton;
    lblResultado: TLabel;
    pnlAcoesHistorico: TPanel;
    lblHistorico: TLabel;
    btnTentarNovamente: TButton;
    btnCadastrarCliente: TButton;
    btnVerPedido: TButton;
    btnAtualizarHistorico: TButton;
    grdTentativas: TDBGrid;
    memMensagem: TMemo;
    tsPedidos: TTabSheet;
    pnlPedidosTopo: TPanel;
    lblFiltroPedido: TLabel;
    edtFiltroPedido: TEdit;
    btnPesquisarPedidos: TButton;
    btnTodosPedidos: TButton;
    btnIncluirPedido: TButton;
    lblQtdPedidos: TLabel;
    grdPedidos: TDBGrid;
    splPedidos: TSplitter;
    pnlItensTopo: TPanel;
    lblItens: TLabel;
    lblTotalPedido: TLabel;
    grdItens: TDBGrid;
    tsClientes: TTabSheet;
    pnlClientesTopo: TPanel;
    lblFiltroCliente: TLabel;
    edtFiltroCliente: TEdit;
    btnPesquisarClientes: TButton;
    btnNovoCliente: TButton;
    btnAlterarCliente: TButton;
    btnExcluirCliente: TButton;
    grdClientes: TDBGrid;
    tsEstoque: TTabSheet;
    pnlEstoqueTopo: TPanel;
    lblFiltroProduto: TLabel;
    edtFiltroProduto: TEdit;
    btnPesquisarProdutos: TButton;
    btnEntrada: TButton;
    btnSaida: TButton;
    grdProdutos: TDBGrid;
    splEstoque: TSplitter;
    pnlMovimentosTopo: TPanel;
    lblMovimentos: TLabel;
    chkSomenteProduto: TCheckBox;
    grdMovimentos: TDBGrid;
    dsTentativas: TDataSource;
    dsPedidos: TDataSource;
    dsItens: TDataSource;
    dsClientes: TDataSource;
    dsProdutos: TDataSource;
    dsMovimentos: TDataSource;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure btnConfiguracaoClick(Sender: TObject);
    procedure btnSimuladorClick(Sender: TObject);
    procedure btnImportarClick(Sender: TObject);
    procedure edtNumeroKeyPress(Sender: TObject; var Key: Char);
    procedure btnTentarNovamenteClick(Sender: TObject);
    procedure btnCadastrarClienteClick(Sender: TObject);
    procedure btnVerPedidoClick(Sender: TObject);
    procedure btnAtualizarHistoricoClick(Sender: TObject);
    procedure dsTentativasDataChange(Sender: TObject; Field: TField);
    procedure btnPesquisarPedidosClick(Sender: TObject);
    procedure btnTodosPedidosClick(Sender: TObject);
    procedure btnIncluirPedidoClick(Sender: TObject);
    procedure btnPedidosPortalClick(Sender: TObject);
    procedure edtFiltroPedidoKeyPress(Sender: TObject; var Key: Char);
    procedure dsPedidosDataChange(Sender: TObject; Field: TField);
    procedure grdPedidosDrawColumnCell(Sender: TObject; const Rect: TRect; DataCol: Integer;
      Column: TColumn; State: TGridDrawState);
    procedure btnPesquisarClientesClick(Sender: TObject);
    procedure edtFiltroClienteKeyPress(Sender: TObject; var Key: Char);
    procedure btnNovoClienteClick(Sender: TObject);
    procedure btnAlterarClienteClick(Sender: TObject);
    procedure btnExcluirClienteClick(Sender: TObject);
    procedure dsClientesDataChange(Sender: TObject; Field: TField);
    procedure btnPesquisarProdutosClick(Sender: TObject);
    procedure edtFiltroProdutoKeyPress(Sender: TObject; var Key: Char);
    procedure btnEntradaClick(Sender: TObject);
    procedure btnSaidaClick(Sender: TObject);
    procedure chkSomenteProdutoClick(Sender: TObject);
    procedure dsProdutosDataChange(Sender: TObject; Field: TField);
    procedure pgcPrincipalChange(Sender: TObject);
  private
    FCaminhoConfig: string;
    FConfig: TConfiguracao;
    FBanco: TBanco;
    FServicoImportacao: TServicoImportacao;
    FServicoEstoque: TServicoEstoque;
    FServicoClientes: TServicoClientes;
    FServicoPedidos: TServicoPedidos;
    FQryTentativas: TFDQuery;
    FQryPedidos: TFDQuery;
    FQryItens: TFDQuery;
    FQryClientes: TFDQuery;
    FQryProdutos: TFDQuery;
    FQryMovimentos: TFDQuery;
    FOcupado: Boolean;
    FUltimoProdutoMovimentos: Integer;
    function NovaConsulta: TFDQuery;
    function TodasConsultas: TArray<TFDQuery>;
    procedure ConsultaAfterOpen(DataSet: TDataSet);
    procedure Inicializar;
    procedure Finalizar;
    function BancoPronto: Boolean;
    procedure AtualizarModoPortal;
    procedure IniciarOcupado(const ATexto: string);
    procedure TerminarOcupado;
    procedure Status(const ATexto: string);
    procedure ExecutarImportacao(const AAcao: TFunc<TResultadoImportacao>);
    function CarregarPedidosDoPortal: TListaPortal;
    procedure MostrarResultado(const AResultado: TResultadoImportacao);
    procedure AbrirCadastroCliente(ACodPortal: Integer);
    procedure AjustarEstoque(ATipo: TTipoMovimento);
    procedure AtualizarHistorico(ASelecionarId: Integer = 0);
    procedure AtualizarPedidos(ASelecionarId: Integer = 0);
    procedure AtualizarItens;
    procedure AtualizarClientes(ASelecionarId: Integer = 0);
    procedure AtualizarProdutos(ASelecionarId: Integer = 0);
    procedure AtualizarMovimentos;
    procedure AtualizarAbaAtual;
    function TentativaSelecionada: Integer;
    function ClienteSelecionado: Integer;
    function ProdutoSelecionado: Integer;
    procedure Reabrir(AQuery: TFDQuery; const ACampoChave: string; ASelecionarId: Integer);
  end;

var
  FrmPrincipal: TFrmPrincipal;

implementation

{$R *.dfm}

uses
  System.StrUtils, Data.SqlTimSt,
  Sig.Mensagens, Sig.Repo.Cadastros,
  Sig.Portal.Http, Sig.Portal.DummyJson, Sig.Portal.Simulado,
  Sig.View.Cliente, Sig.View.AjusteEstoque, Sig.View.Configuracao, Sig.View.Simulador,
  Sig.View.PedidosPortal, Sig.View.PedidoManual;

const
  SQL_TENTATIVAS =
    'SELECT FIRST 1000 T.ID, T.COD_PEDIDO_PORTAL, T.INICIO, T.FIM, T.STATUS, ' +
    'T.TENTATIVA_ORIGEM_ID, ' +
    'CASE WHEN T.STATUS IN (''IMPORTADO'', ''JA_IMPORTADO'') THEN P.ID END AS PEDIDO_ID, ' +
    'T.MENSAGEM ' +
    'FROM IMPORTACAO_TENTATIVA T ' +
    'LEFT JOIN PEDIDO P ON P.COD_PORTAL = T.COD_PEDIDO_PORTAL ' +
    'ORDER BY T.ID DESC';

  SQL_PEDIDOS =
    'SELECT P.ID, P.ORIGEM, P.COD_PORTAL, P.DATA_IMPORTACAO, P.CLIENTE_ID, ' +
    'C.COD_PORTAL AS CLIENTE_PORTAL, C.NOME AS CLIENTE_NOME, ' +
    '(SELECT COUNT(*) FROM PEDIDO_ITEM I WHERE I.PEDIDO_ID = P.ID) AS QTD_ITENS, ' +
    '(SELECT SUM(I.TOTAL_LIQUIDO) FROM PEDIDO_ITEM I WHERE I.PEDIDO_ID = P.ID) AS SOMA_ITENS, ' +
    'P.TOTAL_LIQUIDO, P.OBSERVACAO ' +
    'FROM PEDIDO P JOIN CLIENTE C ON C.ID = P.CLIENTE_ID ';

  SQL_ITENS =
    'SELECT I.SEQUENCIA, I.PRODUTO_ID, PR.COD_PORTAL AS PRODUTO_PORTAL, PR.DESCRICAO, ' +
    'I.QUANTIDADE, I.PRECO_UNITARIO, I.TOTAL_LIQUIDO ' +
    'FROM PEDIDO_ITEM I JOIN PRODUTO PR ON PR.ID = I.PRODUTO_ID ' +
    'WHERE I.PEDIDO_ID = :PEDIDO ORDER BY I.SEQUENCIA';

  SQL_CLIENTES = 'SELECT ID, COD_PORTAL, NOME FROM CLIENTE ';

  SQL_PRODUTOS =
    'SELECT P.ID, P.COD_PORTAL, P.DESCRICAO, ' +
    'COALESCE(E.QTD_FISICA, 0) AS QTD_FISICA, ' +
    'COALESCE(E.QTD_RESERVADA, 0) AS QTD_RESERVADA, ' +
    'COALESCE(E.QTD_FISICA, 0) - COALESCE(E.QTD_RESERVADA, 0) AS DISPONIVEL, ' +
    'CASE WHEN E.PRODUTO_ID IS NULL THEN ''N'' ELSE ''S'' END AS TEM_ESTOQUE ' +
    'FROM PRODUTO P LEFT JOIN ESTOQUE E ON E.PRODUTO_ID = P.ID ';

  SQL_MOVIMENTOS =
    'SELECT FIRST 1000 M.ID, M.DATA_HORA, M.PRODUTO_ID, P.DESCRICAO, M.TIPO, M.QUANTIDADE, ' +
    'M.MOTIVO, M.FISICO_ANTERIOR, M.FISICO_POSTERIOR ' +
    'FROM MOVIMENTO_ESTOQUE M JOIN PRODUTO P ON P.ID = M.PRODUTO_ID ';

procedure TFrmPrincipal.FormCreate(Sender: TObject);
begin
  FCaminhoConfig := CaminhoConfiguracaoPadrao;
  FConfig := CarregarConfiguracao(FCaminhoConfig);

  FQryTentativas := NovaConsulta;
  FQryPedidos := NovaConsulta;
  FQryItens := NovaConsulta;
  FQryClientes := NovaConsulta;
  FQryProdutos := NovaConsulta;
  FQryMovimentos := NovaConsulta;

  dsTentativas.DataSet := FQryTentativas;
  dsPedidos.DataSet := FQryPedidos;
  dsItens.DataSet := FQryItens;
  dsClientes.DataSet := FQryClientes;
  dsProdutos.DataSet := FQryProdutos;
  dsMovimentos.DataSet := FQryMovimentos;

  pgcPrincipal.ActivePage := tsImportacao;
  lblResultado.Caption := '';
  lblTotalPedido.Caption := '';
  dsTentativasDataChange(nil, nil);
  dsClientesDataChange(nil, nil);
end;

procedure TFrmPrincipal.FormDestroy(Sender: TObject);
begin
  Finalizar;
end;

procedure TFrmPrincipal.FormShow(Sender: TObject);
begin
  Inicializar;
  if BancoPronto then
    AtualizarHistorico;
  if edtNumero.CanFocus then
    edtNumero.SetFocus;
end;

procedure TFrmPrincipal.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
  CanClose := not FOcupado;
end;

function TFrmPrincipal.NovaConsulta: TFDQuery;
begin
  Result := TFDQuery.Create(Self);
  Result.ResourceOptions.MacroCreate := False;
  Result.ResourceOptions.MacroExpand := False;
  Result.UpdateOptions.ReadOnly := True;
  Result.AfterOpen := ConsultaAfterOpen;
end;

function TFrmPrincipal.TodasConsultas: TArray<TFDQuery>;
begin
  Result := [FQryTentativas, FQryPedidos, FQryItens, FQryClientes, FQryProdutos, FQryMovimentos];
end;

procedure TFrmPrincipal.ConsultaAfterOpen(DataSet: TDataSet);
var
  Campo: TField;
begin
  for Campo in DataSet.Fields do
    case Campo.DataType of
      ftBCD, ftFMTBcd, ftCurrency, ftFloat:
        TNumericField(Campo).DisplayFormat := '#,##0.00';
      ftDateTime:
        TDateTimeField(Campo).DisplayFormat := 'dd/mm/yyyy hh:nn:ss';
      ftTimeStamp:
        if Campo is TSQLTimeStampField then
          TSQLTimeStampField(Campo).DisplayFormat := 'dd/mm/yyyy hh:nn:ss';
    end;
end;

procedure TFrmPrincipal.Inicializar;
var
  Http: IPortalHttp;
  Portal: IPortalPedidos;
  SenhaPortal: string;
  Pausa: Integer;
begin
  Finalizar;

  FBanco := TBanco.Create(FConfig.Banco, ExtractFilePath(ParamStr(0)));
  try
    FBanco.Conectar;
  except
    on E: Exception do
    begin
      FreeAndNil(FBanco);
      Status('Banco desconectado');
      AtualizarModoPortal;
      MessageDlg('Não foi possível conectar ao Firebird:' + sLineBreak + sLineBreak +
        DescreverErroBanco(E) + sLineBreak + sLineBreak +
        'Ajuste a conexão em Configuração.', mtWarning, [mbOK], 0);
      Exit;
    end;
  end;

  for var Q in TodasConsultas do
  begin
    Q.Connection := FBanco.Conexao;
    Q.Transaction := FBanco.TransacaoLeitura;
  end;

  if FConfig.Simulacao.Ativo then
    Http := TPortalHttpSimulado.Create(FConfig.Simulacao)
  else
    Http := TPortalHttpNativo.Create(FConfig.Portal.TempoLimiteMs);

  SenhaPortal := FConfig.Portal.Senha;
  if FConfig.Simulacao.Ativo and (SenhaPortal = '') then
    SenhaPortal := 'simulada';
  Portal := TPortalDummyJson.Create(Http, FConfig.Portal.UrlBase, FConfig.Portal.Usuario,
    SenhaPortal);

  FServicoImportacao := TServicoImportacao.Create(FBanco, Portal);
  FServicoEstoque := TServicoEstoque.Create(FBanco);
  FServicoClientes := TServicoClientes.Create(FBanco);
  FServicoPedidos := TServicoPedidos.Create(FBanco);

  Pausa := FConfig.Simulacao.PausaAntesConfirmarMs;
  if FConfig.Simulacao.Ativo and (Pausa > 0) then
    FServicoImportacao.GanchoAntesDeConfirmar :=
      procedure(ATentativaId: Integer)
      var
        Limite, Restante: Int64;
      begin
        Limite := Int64(GetTickCount64) + Pausa;
        repeat
          Restante := Limite - Int64(GetTickCount64);
          if Restante <= 0 then
            Break;
          Status(Format('Tentativa %d: transação da venda aberta, confirmando em %d s...',
            [ATentativaId, Restante div 1000 + 1]));
          Application.ProcessMessages;
          Sleep(100);
        until False;
      end;

  Status(Format('Banco conectado: %s', [FConfig.Banco.ArquivoCompleto(ExtractFilePath(ParamStr(0)))]));
  AtualizarModoPortal;
end;

procedure TFrmPrincipal.Finalizar;
begin
  for var Q in TodasConsultas do
    if Assigned(Q) then
    begin
      Q.Close;
      Q.Transaction := nil;
      Q.Connection := nil;
    end;
  FreeAndNil(FServicoImportacao);
  FreeAndNil(FServicoEstoque);
  FreeAndNil(FServicoClientes);
  FreeAndNil(FServicoPedidos);
  FreeAndNil(FBanco);
end;

function TFrmPrincipal.BancoPronto: Boolean;
begin
  Result := Assigned(FBanco) and FBanco.Conectado;
  if not Result then
    MessageDlg('Sem conexão com o banco. Ajuste a conexão em Configuração.',
      mtWarning, [mbOK], 0);
end;

procedure TFrmPrincipal.AtualizarModoPortal;
var
  S: TConfigSimulacao;
begin
  S := FConfig.Simulacao;
  if S.Ativo then
  begin
    lblModoPortal.Font.Color := clRed;
    lblModoPortal.Caption := Format('Portal SIMULADO - login %d, busca %d, renovação %d, ' +
      'busca repetida %d', [S.StatusLogin, S.StatusConsulta, S.StatusRenovacao,
      S.StatusConsultaRepetida]);
    if S.PausaAntesConfirmarMs > 0 then
      lblModoPortal.Caption := lblModoPortal.Caption +
        Format(', pausa antes de confirmar %d ms', [S.PausaAntesConfirmarMs]);
  end
  else
  begin
    lblModoPortal.Font.Color := clGreen;
    lblModoPortal.Caption := 'Portal: ' + FConfig.Portal.UrlBase + ' (usuário ' +
      FConfig.Portal.Usuario + ')';
  end;
end;

procedure TFrmPrincipal.btnConfiguracaoClick(Sender: TObject);
begin
  Finalizar;
  try
    if TFrmConfiguracao.Executar(Self, FConfig) then
      SalvarConfiguracao(FCaminhoConfig, FConfig);
  finally
    Inicializar;
  end;
  if Assigned(FBanco) then
    AtualizarAbaAtual;
end;

procedure TFrmPrincipal.btnSimuladorClick(Sender: TObject);
begin
  if TFrmSimulador.Executar(Self, FConfig.Simulacao) then
  begin
    SalvarConfiguracao(FCaminhoConfig, FConfig);
    Inicializar;
  end;
end;

procedure TFrmPrincipal.Status(const ATexto: string);
begin
  stbStatus.SimpleText := ATexto;
  stbStatus.Update;
end;

procedure TFrmPrincipal.IniciarOcupado(const ATexto: string);
begin
  FOcupado := True;
  pnlTopo.Enabled := False;
  pgcPrincipal.Enabled := False;
  Screen.Cursor := crHourGlass;
  Status(ATexto);
end;

procedure TFrmPrincipal.TerminarOcupado;
begin
  Screen.Cursor := crDefault;
  pgcPrincipal.Enabled := True;
  pnlTopo.Enabled := True;
  FOcupado := False;
end;

procedure TFrmPrincipal.Reabrir(AQuery: TFDQuery; const ACampoChave: string;
  ASelecionarId: Integer);
var
  Atual: Variant;
begin
  Atual := Null;
  if ASelecionarId > 0 then
    Atual := ASelecionarId
  else if AQuery.Active and not AQuery.IsEmpty then
    Atual := AQuery.FieldByName(ACampoChave).Value;

  AQuery.DisableControls;
  try
    AQuery.Close;
    AQuery.Open;
    if not VarIsNull(Atual) then
      AQuery.Locate(ACampoChave, Atual, []);
  finally
    AQuery.EnableControls;
  end;
end;

procedure TFrmPrincipal.AtualizarAbaAtual;
begin
  if pgcPrincipal.ActivePage = tsImportacao then
    AtualizarHistorico
  else if pgcPrincipal.ActivePage = tsPedidos then
    AtualizarPedidos
  else if pgcPrincipal.ActivePage = tsClientes then
    AtualizarClientes
  else if pgcPrincipal.ActivePage = tsEstoque then
    AtualizarProdutos;
end;

procedure TFrmPrincipal.pgcPrincipalChange(Sender: TObject);
begin
  if Assigned(FBanco) and FBanco.Conectado then
    AtualizarAbaAtual;
end;

procedure TFrmPrincipal.edtNumeroKeyPress(Sender: TObject; var Key: Char);
begin
  if Key = #13 then
  begin
    Key := #0;
    btnImportar.Click;
  end;
end;

procedure TFrmPrincipal.btnImportarClick(Sender: TObject);
var
  Numero: Integer;
begin
  if not TryStrToInt(Trim(edtNumero.Text), Numero) or (Numero <= 0) then
  begin
    MessageDlg('Informe o número do pedido: um inteiro positivo.', mtWarning, [mbOK], 0);
    edtNumero.SetFocus;
    Exit;
  end;
  ExecutarImportacao(
    function: TResultadoImportacao
    begin
      Result := FServicoImportacao.Importar(Numero);
    end);
end;

procedure TFrmPrincipal.btnTentarNovamenteClick(Sender: TObject);
var
  Origem: Integer;
begin
  Origem := TentativaSelecionada;
  if Origem = 0 then
    Exit;
  ExecutarImportacao(
    function: TResultadoImportacao
    begin
      Result := FServicoImportacao.TentarNovamente(Origem);
    end);
end;

procedure TFrmPrincipal.ExecutarImportacao(const AAcao: TFunc<TResultadoImportacao>);
var
  Resultado: TResultadoImportacao;
  Erro: string;
begin
  if not BancoPronto then
    Exit;

  Resultado := Default(TResultadoImportacao);
  Erro := '';
  IniciarOcupado('Importando...');
  try
    try
      Resultado := AAcao();
    except
      on E: EValidacao do
        Erro := E.Message;
      on E: Exception do
        Erro := 'Não foi possível registrar a tentativa no banco: ' + DescreverErroBanco(E);
    end;
  finally
    TerminarOcupado;
  end;

  if Erro <> '' then
  begin
    Status('');
    MessageDlg(Erro, mtWarning, [mbOK], 0);
    Exit;
  end;

  MostrarResultado(Resultado);
  AtualizarHistorico(Resultado.TentativaId);

  if (Resultado.Status = stRejeitadoCadastro) and (Resultado.ClientePortalAusente > 0) and
     (MessageDlg(Format('O cliente do portal %d não tem cadastro no ERP.' + sLineBreak +
       'Deseja cadastrá-lo agora?', [Resultado.ClientePortalAusente]),
       mtConfirmation, [mbYes, mbNo], 0) = mrYes) then
    AbrirCadastroCliente(Resultado.ClientePortalAusente);
end;

procedure TFrmPrincipal.MostrarResultado(const AResultado: TResultadoImportacao);
begin
  lblResultado.Caption := Format('Tentativa %d: %s', [AResultado.TentativaId,
    StatusParaTexto(AResultado.Status)]);
  case AResultado.Status of
    stImportado:
      lblResultado.Font.Color := clGreen;
    stJaImportado:
      lblResultado.Font.Color := clNavy;
  else
    lblResultado.Font.Color := clMaroon;
  end;
  Status(AResultado.Mensagem);
end;

procedure TFrmPrincipal.AtualizarHistorico(ASelecionarId: Integer);
begin
  if not Assigned(FBanco) then
    Exit;
  FQryTentativas.SQL.Text := SQL_TENTATIVAS;
  Reabrir(FQryTentativas, 'ID', ASelecionarId);
  dsTentativasDataChange(nil, nil);
end;

procedure TFrmPrincipal.btnAtualizarHistoricoClick(Sender: TObject);
begin
  if BancoPronto then
    AtualizarHistorico;
end;

function TFrmPrincipal.TentativaSelecionada: Integer;
begin
  if FQryTentativas.Active and not FQryTentativas.IsEmpty then
    Result := FQryTentativas.FieldByName('ID').AsInteger
  else
    Result := 0;
end;

procedure TFrmPrincipal.dsTentativasDataChange(Sender: TObject; Field: TField);
var
  Tem: Boolean;
  Situacao: TStatusTentativa;
  Mensagem: string;
begin
  Tem := Assigned(FQryTentativas) and FQryTentativas.Active and not FQryTentativas.IsEmpty;
  Situacao := stEmAndamento;
  Mensagem := '';
  if Tem then
  begin
    TextoParaStatus(FQryTentativas.FieldByName('STATUS').AsString, Situacao);
    Mensagem := FQryTentativas.FieldByName('MENSAGEM').AsString;
  end;

  btnTentarNovamente.Enabled := Tem and StatusPermiteNovaTentativa(Situacao);
  btnCadastrarCliente.Enabled := Tem and (Situacao = stRejeitadoCadastro) and
    (ExtrairClientePortalAusente(Mensagem) > 0);
  btnVerPedido.Enabled := Tem and not FQryTentativas.FieldByName('PEDIDO_ID').IsNull;

  if Tem then
    memMensagem.Text := Format('Tentativa %d (pedido %d)%s: %s',
      [FQryTentativas.FieldByName('ID').AsInteger,
       FQryTentativas.FieldByName('COD_PEDIDO_PORTAL').AsInteger,
       IfThen(FQryTentativas.FieldByName('TENTATIVA_ORIGEM_ID').IsNull, '',
         ', reprocessa a tentativa ' + FQryTentativas.FieldByName('TENTATIVA_ORIGEM_ID').AsString),
       IfThen(Mensagem = '', '(em andamento)', Mensagem)])
  else
    memMensagem.Clear;
end;

procedure TFrmPrincipal.btnCadastrarClienteClick(Sender: TObject);
var
  CodPortal: Integer;
begin
  if not FQryTentativas.Active or FQryTentativas.IsEmpty then
    Exit;
  CodPortal := ExtrairClientePortalAusente(FQryTentativas.FieldByName('MENSAGEM').AsString);
  if CodPortal > 0 then
    AbrirCadastroCliente(CodPortal);
end;

procedure TFrmPrincipal.AbrirCadastroCliente(ACodPortal: Integer);
var
  ClienteId: Integer;
begin
  if not BancoPronto then
    Exit;
  if TFrmCliente.Executar(Self, FServicoClientes, ACodPortal, ClienteId) then
  begin
    if FQryClientes.Active then
      AtualizarClientes(ClienteId);
    if ACodPortal > 0 then
      MessageDlg(Format('Cliente %d cadastrado.' + sLineBreak +
        'Selecione a tentativa rejeitada no histórico e use Tentar novamente.', [ClienteId]),
        mtInformation, [mbOK], 0);
  end;
end;

procedure TFrmPrincipal.btnVerPedidoClick(Sender: TObject);
var
  PedidoId: Integer;
begin
  if not FQryTentativas.Active or FQryTentativas.FieldByName('PEDIDO_ID').IsNull then
    Exit;
  PedidoId := FQryTentativas.FieldByName('PEDIDO_ID').AsInteger;
  edtFiltroPedido.Clear;
  pgcPrincipal.ActivePage := tsPedidos;
  AtualizarPedidos(PedidoId);
end;

procedure TFrmPrincipal.AtualizarPedidos(ASelecionarId: Integer);
var
  Filtro: string;
  Numero: Integer;
begin
  if not Assigned(FBanco) then
    Exit;
  Filtro := Trim(edtFiltroPedido.Text);
  if Filtro = '' then
    FQryPedidos.SQL.Text := SQL_PEDIDOS + 'ORDER BY P.ID DESC'
  else if TryStrToInt(Filtro, Numero) then
  begin
    FQryPedidos.SQL.Text := SQL_PEDIDOS +
      'WHERE P.COD_PORTAL = :N OR P.ID = :N OR C.COD_PORTAL = :N OR C.ID = :N ORDER BY P.ID DESC';
    FQryPedidos.ParamByName('N').AsInteger := Numero;
  end
  else
  begin
    FQryPedidos.SQL.Text := SQL_PEDIDOS +
      'WHERE C.NOME CONTAINING :T OR P.ORIGEM CONTAINING :T OR P.OBSERVACAO CONTAINING :T ' +
      'ORDER BY P.ID DESC';
    FQryPedidos.ParamByName('T').AsString := Filtro;
  end;
  Reabrir(FQryPedidos, 'ID', ASelecionarId);
  FQryPedidos.FetchAll;
  if FQryPedidos.RecordCount = 0 then
  begin
    if Filtro = '' then
      lblQtdPedidos.Caption := 'Nenhuma venda registrada ainda. Use "Incluir pedido..." ' +
        'ou importe pelo portal.'
    else
      lblQtdPedidos.Caption := Format('Nenhuma venda encontrada para "%s".', [Filtro]);
  end
  else if Filtro = '' then
    lblQtdPedidos.Caption := Format('Todas as vendas: %d', [FQryPedidos.RecordCount])
  else
    lblQtdPedidos.Caption := Format('%d venda(s) encontrada(s) para "%s"',
      [FQryPedidos.RecordCount, Filtro]);
  AtualizarItens;
end;

procedure TFrmPrincipal.btnPesquisarPedidosClick(Sender: TObject);
begin
  if BancoPronto then
    AtualizarPedidos;
end;

procedure TFrmPrincipal.btnTodosPedidosClick(Sender: TObject);
begin
  if not BancoPronto then
    Exit;
  edtFiltroPedido.Clear;
  AtualizarPedidos;
end;

procedure TFrmPrincipal.btnIncluirPedidoClick(Sender: TObject);
var
  PedidoId: Integer;
begin
  if not BancoPronto then
    Exit;
  if TFrmPedidoManual.Executar(Self, FServicoPedidos, PedidoId) then
  begin
    Status(Format('Pedido manual %d gravado.', [PedidoId]));
    edtFiltroPedido.Clear;
    AtualizarPedidos(PedidoId);
  end;
end;

procedure TFrmPrincipal.grdPedidosDrawColumnCell(Sender: TObject; const Rect: TRect;
  DataCol: Integer; Column: TColumn; State: TGridDrawState);
begin
  if (not (gdSelected in State)) and Assigned(Column) and SameText(Column.FieldName, 'ORIGEM') and
     FQryPedidos.Active and not FQryPedidos.IsEmpty and
     SameText(Trim(FQryPedidos.FieldByName('ORIGEM').AsString), ORIGEM_PEDIDO_TEXTO[opManual]) then
  begin
    grdPedidos.Canvas.Font.Color := clNavy;
    grdPedidos.Canvas.Font.Style := [fsBold];
    grdPedidos.DefaultDrawColumnCell(Rect, DataCol, Column, State);
  end;
end;

function TFrmPrincipal.CarregarPedidosDoPortal: TListaPortal;
begin
  IniciarOcupado('Consultando os pedidos do portal...');
  try
    try
      Result := FServicoImportacao.ListarPedidosDoPortal;
      if Result.Situacao = scSucesso then
        Status(Format('%d pedido(s) no portal.', [Length(Result.Pedidos)]))
      else
        Status('Não foi possível consultar os pedidos do portal.');
    except
      on E: Exception do
      begin
        Result := Default(TListaPortal);
        Result.Situacao := scFalhaApi;
        Result.Detalhe := 'Não foi possível consultar o banco: ' + DescreverErroBanco(E);
        Status('Não foi possível consultar os pedidos do portal.');
      end;
    end;
  finally
    TerminarOcupado;
  end;
end;

procedure TFrmPrincipal.btnPedidosPortalClick(Sender: TObject);
var
  Numero: Integer;
begin
  if not BancoPronto then
    Exit;
  if TFrmPedidosPortal.Executar(Self, CarregarPedidosDoPortal, Numero) then
  begin
    edtNumero.Text := Numero.ToString;
    btnImportar.Click;
  end;
end;

procedure TFrmPrincipal.edtFiltroPedidoKeyPress(Sender: TObject; var Key: Char);
begin
  if Key = #13 then
  begin
    Key := #0;
    btnPesquisarPedidos.Click;
  end;
end;

procedure TFrmPrincipal.dsPedidosDataChange(Sender: TObject; Field: TField);
begin
  if Field = nil then
    AtualizarItens;
end;

procedure TFrmPrincipal.AtualizarItens;
var
  PedidoId: Integer;
  Origem, Prefixo, Obs: string;
begin
  if not Assigned(FBanco) or not Assigned(FQryItens) then
    Exit;
  if FQryPedidos.Active and not FQryPedidos.IsEmpty then
    PedidoId := FQryPedidos.FieldByName('ID').AsInteger
  else
    PedidoId := 0;

  if FQryItens.Active and (FQryItens.Tag = PedidoId) then
    Exit;
  FQryItens.Close;
  FQryItens.Tag := PedidoId;
  lblTotalPedido.Caption := '';
  if PedidoId = 0 then
    Exit;

  FQryItens.SQL.Text := SQL_ITENS;
  FQryItens.ParamByName('PEDIDO').AsInteger := PedidoId;
  FQryItens.Open;

  Origem := Trim(FQryPedidos.FieldByName('ORIGEM').AsString);
  if SameText(Origem, ORIGEM_PEDIDO_TEXTO[opManual]) then
    Prefixo := Format('Pedido MANUAL - venda %d', [PedidoId])
  else
    Prefixo := Format('Pedido do portal %d - venda %d',
      [FQryPedidos.FieldByName('COD_PORTAL').AsInteger, PedidoId]);

  lblTotalPedido.Caption := Format(
    '%s - cliente %d (portal %d) %s - %d %s - soma dos valores líquidos %s - total do pedido %s',
    [Prefixo,
     FQryPedidos.FieldByName('CLIENTE_ID').AsInteger,
     FQryPedidos.FieldByName('CLIENTE_PORTAL').AsInteger,
     FQryPedidos.FieldByName('CLIENTE_NOME').AsString,
     FQryPedidos.FieldByName('QTD_ITENS').AsInteger,
     IfThen(FQryPedidos.FieldByName('QTD_ITENS').AsInteger = 1, 'item', 'itens'),
     FormatarMoeda(FQryPedidos.FieldByName('SOMA_ITENS').AsCurrency),
     FormatarMoeda(FQryPedidos.FieldByName('TOTAL_LIQUIDO').AsCurrency)]);

  Obs := Trim(FQryPedidos.FieldByName('OBSERVACAO').AsString);
  if Obs <> '' then
    lblTotalPedido.Caption := lblTotalPedido.Caption + ' - Obs.: ' + Obs;
end;

procedure TFrmPrincipal.AtualizarClientes(ASelecionarId: Integer);
var
  Filtro: string;
  Numero: Integer;
begin
  if not Assigned(FBanco) then
    Exit;
  Filtro := Trim(edtFiltroCliente.Text);
  if Filtro = '' then
    FQryClientes.SQL.Text := SQL_CLIENTES + 'ORDER BY ID'
  else if TryStrToInt(Filtro, Numero) then
  begin
    FQryClientes.SQL.Text := SQL_CLIENTES +
      'WHERE ID = :N OR COD_PORTAL = :N OR NOME CONTAINING :T ORDER BY ID';
    FQryClientes.ParamByName('N').AsInteger := Numero;
    FQryClientes.ParamByName('T').AsString := Filtro;
  end
  else
  begin
    FQryClientes.SQL.Text := SQL_CLIENTES + 'WHERE NOME CONTAINING :T ORDER BY ID';
    FQryClientes.ParamByName('T').AsString := Filtro;
  end;
  Reabrir(FQryClientes, 'ID', ASelecionarId);
  dsClientesDataChange(nil, nil);
end;

procedure TFrmPrincipal.btnPesquisarClientesClick(Sender: TObject);
begin
  if BancoPronto then
    AtualizarClientes;
end;

procedure TFrmPrincipal.edtFiltroClienteKeyPress(Sender: TObject; var Key: Char);
begin
  if Key = #13 then
  begin
    Key := #0;
    btnPesquisarClientes.Click;
  end;
end;

function TFrmPrincipal.ClienteSelecionado: Integer;
begin
  if FQryClientes.Active and not FQryClientes.IsEmpty then
    Result := FQryClientes.FieldByName('ID').AsInteger
  else
    Result := 0;
end;

procedure TFrmPrincipal.dsClientesDataChange(Sender: TObject; Field: TField);
begin
  btnAlterarCliente.Enabled := ClienteSelecionado > 0;
  btnExcluirCliente.Enabled := ClienteSelecionado > 0;
end;

procedure TFrmPrincipal.btnNovoClienteClick(Sender: TObject);
begin
  AbrirCadastroCliente(0);
end;

procedure TFrmPrincipal.btnAlterarClienteClick(Sender: TObject);
var
  ClienteId: Integer;
  Cliente: TClienteErp;
  Achou: Boolean;
begin
  ClienteId := ClienteSelecionado;
  if (ClienteId = 0) or not BancoPronto then
    Exit;

  try
    Achou := FServicoClientes.ConsultarPorId(ClienteId, Cliente);
  except
    on E: Exception do
    begin
      MessageDlg('Não foi possível consultar o cliente: ' + DescreverErroBanco(E),
        mtWarning, [mbOK], 0);
      Exit;
    end;
  end;

  if not Achou then
  begin
    MessageDlg(Format('Cliente %d não encontrado. Ele pode ter sido excluído por outra operação.',
      [ClienteId]), mtWarning, [mbOK], 0);
    AtualizarClientes;
    Exit;
  end;

  if TFrmCliente.ExecutarAlteracao(Self, FServicoClientes, Cliente) then
  begin
    Status(Format('Cliente %d atualizado.', [ClienteId]));
    AtualizarClientes(ClienteId);
  end;
end;

procedure TFrmPrincipal.btnExcluirClienteClick(Sender: TObject);
var
  ClienteId: Integer;
  Resultado: TResultadoExclusao;
begin
  ClienteId := ClienteSelecionado;
  if (ClienteId = 0) or not BancoPronto then
    Exit;

  try
    Resultado := FServicoClientes.Excluir(ClienteId,
      function(ACliente: TClienteErp): Boolean
      begin
        Result := MessageDlg(Format(
          'Deseja realmente excluir o cliente %s? Esta operação não poderá ser desfeita.',
          [ACliente.Nome]), mtConfirmation, [mbYes, mbNo], 0) = mrYes;
      end);
  except
    on E: EValidacao do
    begin
      MessageDlg(E.Message, mtWarning, [mbOK], 0);
      Exit;
    end;
    on E: Exception do
    begin
      MessageDlg('Não foi possível excluir o cliente: ' + DescreverErroBanco(E),
        mtWarning, [mbOK], 0);
      Exit;
    end;
  end;

  if Resultado.Cancelado then
    Exit;

  if Resultado.Excluido then
  begin
    Status(Resultado.Mensagem);
    MessageDlg(Resultado.Mensagem, mtInformation, [mbOK], 0);
    AtualizarClientes;
  end
  else
  begin
    MessageDlg(Resultado.Mensagem, mtWarning, [mbOK], 0);
    AtualizarClientes(ClienteId);
  end;
end;

procedure TFrmPrincipal.AtualizarProdutos(ASelecionarId: Integer);
var
  Filtro: string;
  Numero: Integer;
begin
  if not Assigned(FBanco) then
    Exit;
  Filtro := Trim(edtFiltroProduto.Text);
  if Filtro = '' then
    FQryProdutos.SQL.Text := SQL_PRODUTOS + 'ORDER BY P.ID'
  else if TryStrToInt(Filtro, Numero) then
  begin
    FQryProdutos.SQL.Text := SQL_PRODUTOS +
      'WHERE P.ID = :N OR P.COD_PORTAL = :N OR P.DESCRICAO CONTAINING :T ORDER BY P.ID';
    FQryProdutos.ParamByName('N').AsInteger := Numero;
    FQryProdutos.ParamByName('T').AsString := Filtro;
  end
  else
  begin
    FQryProdutos.SQL.Text := SQL_PRODUTOS + 'WHERE P.DESCRICAO CONTAINING :T ORDER BY P.ID';
    FQryProdutos.ParamByName('T').AsString := Filtro;
  end;
  Reabrir(FQryProdutos, 'ID', ASelecionarId);
  AtualizarMovimentos;
end;

procedure TFrmPrincipal.btnPesquisarProdutosClick(Sender: TObject);
begin
  if BancoPronto then
    AtualizarProdutos;
end;

procedure TFrmPrincipal.edtFiltroProdutoKeyPress(Sender: TObject; var Key: Char);
begin
  if Key = #13 then
  begin
    Key := #0;
    btnPesquisarProdutos.Click;
  end;
end;

function TFrmPrincipal.ProdutoSelecionado: Integer;
begin
  if FQryProdutos.Active and not FQryProdutos.IsEmpty then
    Result := FQryProdutos.FieldByName('ID').AsInteger
  else
    Result := 0;
end;

procedure TFrmPrincipal.dsProdutosDataChange(Sender: TObject; Field: TField);
begin
  btnEntrada.Enabled := ProdutoSelecionado > 0;
  btnSaida.Enabled := ProdutoSelecionado > 0;
  if (Field = nil) and chkSomenteProduto.Checked and
     (FUltimoProdutoMovimentos <> ProdutoSelecionado) then
    AtualizarMovimentos;
end;

procedure TFrmPrincipal.chkSomenteProdutoClick(Sender: TObject);
begin
  if Assigned(FBanco) then
    AtualizarMovimentos;
end;

procedure TFrmPrincipal.AtualizarMovimentos;
var
  Produto: Integer;
begin
  if not Assigned(FBanco) or not Assigned(FQryMovimentos) then
    Exit;
  Produto := 0;
  if chkSomenteProduto.Checked then
    Produto := ProdutoSelecionado;
  FUltimoProdutoMovimentos := Produto;

  if Produto > 0 then
  begin
    FQryMovimentos.SQL.Text := SQL_MOVIMENTOS + 'WHERE M.PRODUTO_ID = :PRODUTO ORDER BY M.ID DESC';
    FQryMovimentos.ParamByName('PRODUTO').AsInteger := Produto;
    lblMovimentos.Caption := Format('Movimentos do produto %d', [Produto]);
  end
  else
  begin
    FQryMovimentos.SQL.Text := SQL_MOVIMENTOS + 'ORDER BY M.ID DESC';
    lblMovimentos.Caption := 'Movimentos de estoque (todos os produtos)';
  end;
  Reabrir(FQryMovimentos, 'ID', 0);
end;

procedure TFrmPrincipal.btnEntradaClick(Sender: TObject);
begin
  AjustarEstoque(tmEntrada);
end;

procedure TFrmPrincipal.btnSaidaClick(Sender: TObject);
begin
  AjustarEstoque(tmSaida);
end;

procedure TFrmPrincipal.AjustarEstoque(ATipo: TTipoMovimento);
var
  Produto: Integer;
begin
  Produto := ProdutoSelecionado;
  if (Produto = 0) or not BancoPronto then
    Exit;
  TFrmAjusteEstoque.Executar(Self, FServicoEstoque, Produto,
    FQryProdutos.FieldByName('DESCRICAO').AsString, ATipo);
  AtualizarProdutos(Produto);
end;

end.
