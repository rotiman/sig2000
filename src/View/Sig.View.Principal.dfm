object FrmPrincipal: TFrmPrincipal
  Left = 0
  Top = 0
  Caption = 'SIG-2000 - Importa'#231#227'o de pedidos B2B'
  ClientHeight = 680
  ClientWidth = 1100
  Color = clBtnFace
  Constraints.MinHeight = 560
  Constraints.MinWidth = 900
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  OnCloseQuery = FormCloseQuery
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  OnShow = FormShow
  TextHeight = 15
  object pnlTopo: TPanel
    Left = 0
    Top = 0
    Width = 1100
    Height = 48
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 0
    DesignSize = (
      1100
      48)
    object lblTitulo: TLabel
      Left = 12
      Top = 5
      Width = 264
      Height = 21
      Caption = 'Importa'#231#227'o de pedidos do portal B2B'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -16
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object lblModoPortal: TLabel
      Left = 12
      Top = 28
      Width = 37
      Height = 15
      Caption = 'Portal:'
    end
    object btnConfiguracao: TButton
      Left = 868
      Top = 10
      Width = 110
      Height = 27
      Anchors = [akTop, akRight]
      Caption = 'Configura'#231#227'o...'
      TabOrder = 0
      OnClick = btnConfiguracaoClick
    end
    object btnSimulador: TButton
      Left = 984
      Top = 10
      Width = 104
      Height = 27
      Anchors = [akTop, akRight]
      Caption = 'Simulador...'
      TabOrder = 1
      OnClick = btnSimuladorClick
    end
  end
  object stbStatus: TStatusBar
    Left = 0
    Top = 661
    Width = 1100
    Height = 19
    Panels = <>
    SimplePanel = True
  end
  object pgcPrincipal: TPageControl
    Left = 0
    Top = 48
    Width = 1100
    Height = 613
    ActivePage = tsImportacao
    Align = alClient
    TabOrder = 1
    OnChange = pgcPrincipalChange
    object tsImportacao: TTabSheet
      Caption = 'Importa'#231#227'o e hist'#243'rico'
      object pnlImportar: TPanel
        Left = 0
        Top = 0
        Width = 1092
        Height = 64
        Align = alTop
        BevelOuter = bvNone
        TabOrder = 0
        object lblNumero: TLabel
          Left = 12
          Top = 10
          Width = 158
          Height = 15
          Caption = 'N'#250'mero do pedido no portal'
        end
        object lblResultado: TLabel
          Left = 412
          Top = 33
          Width = 70
          Height = 15
          Caption = 'lblResultado'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
        end
        object edtNumero: TEdit
          Left = 12
          Top = 29
          Width = 140
          Height = 23
          MaxLength = 9
          NumbersOnly = True
          TabOrder = 0
          OnKeyPress = edtNumeroKeyPress
        end
        object btnImportar: TButton
          Left = 160
          Top = 28
          Width = 104
          Height = 25
          Caption = 'Importar pedido'
          TabOrder = 1
          OnClick = btnImportarClick
        end
        object btnPedidosPortal: TButton
          Left = 270
          Top = 28
          Width = 130
          Height = 25
          Caption = 'Pedidos do portal...'
          TabOrder = 2
          OnClick = btnPedidosPortalClick
        end
      end
      object pnlAcoesHistorico: TPanel
        Left = 0
        Top = 64
        Width = 1092
        Height = 38
        Align = alTop
        BevelOuter = bvNone
        TabOrder = 1
        object lblHistorico: TLabel
          Left = 12
          Top = 11
          Width = 137
          Height = 15
          Caption = 'Hist'#243'rico de tentativas'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
        end
        object btnTentarNovamente: TButton
          Left = 180
          Top = 6
          Width = 130
          Height = 25
          Caption = 'Tentar novamente'
          TabOrder = 0
          OnClick = btnTentarNovamenteClick
        end
        object btnCadastrarCliente: TButton
          Left = 316
          Top = 6
          Width = 130
          Height = 25
          Caption = 'Cadastrar cliente...'
          TabOrder = 1
          OnClick = btnCadastrarClienteClick
        end
        object btnVerPedido: TButton
          Left = 452
          Top = 6
          Width = 100
          Height = 25
          Caption = 'Ver pedido'
          TabOrder = 2
          OnClick = btnVerPedidoClick
        end
        object btnAtualizarHistorico: TButton
          Left = 558
          Top = 6
          Width = 90
          Height = 25
          Caption = 'Atualizar'
          TabOrder = 3
          OnClick = btnAtualizarHistoricoClick
        end
      end
      object memMensagem: TMemo
        Left = 0
        Top = 509
        Width = 1092
        Height = 74
        Align = alBottom
        ReadOnly = True
        ScrollBars = ssVertical
        TabOrder = 3
      end
      object grdTentativas: TDBGrid
        Left = 0
        Top = 102
        Width = 1092
        Height = 407
        Align = alClient
        DataSource = dsTentativas
        Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgAlwaysShowSelection, dgCancelOnExit]
        ReadOnly = True
        TabOrder = 2
        TitleFont.Charset = DEFAULT_CHARSET
        TitleFont.Color = clWindowText
        TitleFont.Height = -12
        TitleFont.Name = 'Segoe UI'
        TitleFont.Style = []
        Columns = <
          item
            Expanded = False
            FieldName = 'ID'
            Title.Caption = 'Tentativa'
            Width = 64
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'COD_PEDIDO_PORTAL'
            Title.Caption = 'Pedido'
            Width = 56
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'INICIO'
            Title.Caption = 'In'#237'cio'
            Width = 124
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'FIM'
            Title.Caption = 'T'#233'rmino'
            Width = 124
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'STATUS'
            Title.Caption = 'Resultado'
            Width = 150
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'TENTATIVA_ORIGEM_ID'
            Title.Caption = 'Origem'
            Width = 52
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'PEDIDO_ID'
            Title.Caption = 'Venda'
            Width = 52
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'MENSAGEM'
            Title.Caption = 'Mensagem'
            Width = 900
            Visible = True
          end>
      end
    end
    object tsPedidos: TTabSheet
      Caption = 'Pedidos'
      ImageIndex = 1
      object splPedidos: TSplitter
        Left = 0
        Top = 296
        Width = 1092
        Height = 5
        Cursor = crVSplit
        Align = alTop
      end
      object pnlPedidosTopo: TPanel
        Left = 0
        Top = 0
        Width = 1092
        Height = 56
        Align = alTop
        BevelOuter = bvNone
        TabOrder = 0
        object lblFiltroPedido: TLabel
          Left = 12
          Top = 6
          Width = 323
          Height = 15
          Caption = 'Pesquisar (pedido do portal, venda, cliente ou nome do cliente)'
        end
        object edtFiltroPedido: TEdit
          Left = 12
          Top = 24
          Width = 260
          Height = 23
          TabOrder = 0
          OnKeyPress = edtFiltroPedidoKeyPress
        end
        object btnPesquisarPedidos: TButton
          Left = 280
          Top = 23
          Width = 90
          Height = 25
          Caption = 'Pesquisar'
          TabOrder = 1
          OnClick = btnPesquisarPedidosClick
        end
        object btnTodosPedidos: TButton
          Left = 376
          Top = 23
          Width = 90
          Height = 25
          Caption = 'Ver todos'
          TabOrder = 2
          OnClick = btnTodosPedidosClick
        end
        object btnIncluirPedido: TButton
          Left = 472
          Top = 23
          Width = 115
          Height = 25
          Caption = 'Incluir pedido...'
          TabOrder = 3
          OnClick = btnIncluirPedidoClick
        end
        object lblQtdPedidos: TLabel
          Left = 598
          Top = 28
          Width = 3
          Height = 15
        end
      end
      object grdPedidos: TDBGrid
        Left = 0
        Top = 56
        Width = 1092
        Height = 240
        Align = alTop
        DataSource = dsPedidos
        Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgAlwaysShowSelection, dgCancelOnExit]
        ReadOnly = True
        TabOrder = 1
        TitleFont.Charset = DEFAULT_CHARSET
        TitleFont.Color = clWindowText
        TitleFont.Height = -12
        TitleFont.Name = 'Segoe UI'
        TitleFont.Style = []
        OnDrawColumnCell = grdPedidosDrawColumnCell
        Columns = <
          item
            Expanded = False
            FieldName = 'ID'
            Title.Caption = 'Venda'
            Width = 56
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'ORIGEM'
            Title.Caption = 'Origem'
            Width = 68
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'COD_PORTAL'
            Title.Caption = 'Pedido do portal'
            Width = 96
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'DATA_IMPORTACAO'
            Title.Caption = 'Data do pedido'
            Width = 124
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'CLIENTE_ID'
            Title.Caption = 'Cliente'
            Width = 56
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'CLIENTE_PORTAL'
            Title.Caption = 'Cliente no portal'
            Width = 96
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'CLIENTE_NOME'
            Title.Caption = 'Nome do cliente'
            Width = 240
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'QTD_ITENS'
            Title.Caption = 'Itens'
            Width = 44
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'SOMA_ITENS'
            Title.Caption = 'Soma dos itens'
            Width = 100
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'TOTAL_LIQUIDO'
            Title.Caption = 'Total do pedido'
            Width = 100
            Visible = True
          end>
      end
      object pnlItensTopo: TPanel
        Left = 0
        Top = 301
        Width = 1092
        Height = 44
        Align = alTop
        BevelOuter = bvNone
        TabOrder = 2
        object lblItens: TLabel
          Left = 12
          Top = 4
          Width = 91
          Height = 15
          Caption = 'Itens do pedido'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
        end
        object lblTotalPedido: TLabel
          Left = 12
          Top = 23
          Width = 82
          Height = 15
          Caption = 'lblTotalPedido'
        end
      end
      object grdItens: TDBGrid
        Left = 0
        Top = 345
        Width = 1092
        Height = 238
        Align = alClient
        DataSource = dsItens
        Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgAlwaysShowSelection, dgCancelOnExit]
        ReadOnly = True
        TabOrder = 3
        TitleFont.Charset = DEFAULT_CHARSET
        TitleFont.Color = clWindowText
        TitleFont.Height = -12
        TitleFont.Name = 'Segoe UI'
        TitleFont.Style = []
        Columns = <
          item
            Expanded = False
            FieldName = 'SEQUENCIA'
            Title.Caption = 'Item'
            Width = 40
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'PRODUTO_ID'
            Title.Caption = 'Produto'
            Width = 56
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'PRODUTO_PORTAL'
            Title.Caption = 'Produto no portal'
            Width = 100
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'DESCRICAO'
            Title.Caption = 'Descri'#231#227'o'
            Width = 300
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'QUANTIDADE'
            Title.Caption = 'Quantidade'
            Width = 72
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'PRECO_UNITARIO'
            Title.Caption = 'Pre'#231'o unit'#225'rio'
            Width = 100
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'TOTAL_LIQUIDO'
            Title.Caption = 'Valor l'#237'quido'
            Width = 100
            Visible = True
          end>
      end
    end
    object tsClientes: TTabSheet
      Caption = 'Clientes'
      ImageIndex = 2
      object pnlClientesTopo: TPanel
        Left = 0
        Top = 0
        Width = 1092
        Height = 56
        Align = alTop
        BevelOuter = bvNone
        TabOrder = 0
        object lblFiltroCliente: TLabel
          Left = 12
          Top = 6
          Width = 260
          Height = 15
          Caption = 'Pesquisar (c'#243'digo interno, c'#243'digo do portal ou nome)'
        end
        object edtFiltroCliente: TEdit
          Left = 12
          Top = 24
          Width = 260
          Height = 23
          TabOrder = 0
          OnKeyPress = edtFiltroClienteKeyPress
        end
        object btnPesquisarClientes: TButton
          Left = 280
          Top = 23
          Width = 90
          Height = 25
          Caption = 'Pesquisar'
          TabOrder = 1
          OnClick = btnPesquisarClientesClick
        end
        object btnNovoCliente: TButton
          Left = 376
          Top = 23
          Width = 110
          Height = 25
          Caption = 'Novo cliente...'
          TabOrder = 2
          OnClick = btnNovoClienteClick
        end
        object btnAlterarCliente: TButton
          Left = 492
          Top = 23
          Width = 115
          Height = 25
          Caption = 'Alterar cliente...'
          TabOrder = 3
          OnClick = btnAlterarClienteClick
        end
        object btnExcluirCliente: TButton
          Left = 613
          Top = 23
          Width = 110
          Height = 25
          Caption = 'Excluir cliente'
          TabOrder = 4
          OnClick = btnExcluirClienteClick
        end
      end
      object grdClientes: TDBGrid
        Left = 0
        Top = 56
        Width = 1092
        Height = 527
        Align = alClient
        DataSource = dsClientes
        Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgAlwaysShowSelection, dgCancelOnExit]
        ReadOnly = True
        TabOrder = 1
        TitleFont.Charset = DEFAULT_CHARSET
        TitleFont.Color = clWindowText
        TitleFont.Height = -12
        TitleFont.Name = 'Segoe UI'
        TitleFont.Style = []
        Columns = <
          item
            Expanded = False
            FieldName = 'ID'
            Title.Caption = 'C'#243'digo interno (ERP)'
            Width = 124
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'COD_PORTAL'
            Title.Caption = 'C'#243'digo do portal'
            Width = 104
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'NOME'
            Title.Caption = 'Nome'
            Width = 480
            Visible = True
          end>
      end
    end
    object tsEstoque: TTabSheet
      Caption = 'Estoque'
      ImageIndex = 3
      object splEstoque: TSplitter
        Left = 0
        Top = 316
        Width = 1092
        Height = 5
        Cursor = crVSplit
        Align = alTop
      end
      object pnlEstoqueTopo: TPanel
        Left = 0
        Top = 0
        Width = 1092
        Height = 56
        Align = alTop
        BevelOuter = bvNone
        TabOrder = 0
        object lblFiltroProduto: TLabel
          Left = 12
          Top = 6
          Width = 270
          Height = 15
          Caption = 'Pesquisar (c'#243'digo interno, c'#243'digo do portal ou descri'#231#227'o)'
        end
        object edtFiltroProduto: TEdit
          Left = 12
          Top = 24
          Width = 260
          Height = 23
          TabOrder = 0
          OnKeyPress = edtFiltroProdutoKeyPress
        end
        object btnPesquisarProdutos: TButton
          Left = 280
          Top = 23
          Width = 90
          Height = 25
          Caption = 'Pesquisar'
          TabOrder = 1
          OnClick = btnPesquisarProdutosClick
        end
        object btnEntrada: TButton
          Left = 376
          Top = 23
          Width = 100
          Height = 25
          Caption = 'Entrada...'
          TabOrder = 2
          OnClick = btnEntradaClick
        end
        object btnSaida: TButton
          Left = 482
          Top = 23
          Width = 100
          Height = 25
          Caption = 'Sa'#237'da...'
          TabOrder = 3
          OnClick = btnSaidaClick
        end
      end
      object grdProdutos: TDBGrid
        Left = 0
        Top = 56
        Width = 1092
        Height = 260
        Align = alTop
        DataSource = dsProdutos
        Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgAlwaysShowSelection, dgCancelOnExit]
        ReadOnly = True
        TabOrder = 1
        TitleFont.Charset = DEFAULT_CHARSET
        TitleFont.Color = clWindowText
        TitleFont.Height = -12
        TitleFont.Name = 'Segoe UI'
        TitleFont.Style = []
        Columns = <
          item
            Expanded = False
            FieldName = 'ID'
            Title.Caption = 'C'#243'digo interno'
            Width = 92
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'COD_PORTAL'
            Title.Caption = 'C'#243'digo do portal'
            Width = 100
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'DESCRICAO'
            Title.Caption = 'Descri'#231#227'o'
            Width = 320
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'QTD_FISICA'
            Title.Caption = 'F'#237'sico'
            Width = 64
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'QTD_RESERVADA'
            Title.Caption = 'Reservado'
            Width = 72
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'DISPONIVEL'
            Title.Caption = 'Dispon'#237'vel'
            Width = 72
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'TEM_ESTOQUE'
            Title.Caption = 'Linha de estoque'
            Width = 100
            Visible = True
          end>
      end
      object pnlMovimentosTopo: TPanel
        Left = 0
        Top = 321
        Width = 1092
        Height = 32
        Align = alTop
        BevelOuter = bvNone
        TabOrder = 2
        object lblMovimentos: TLabel
          Left = 12
          Top = 8
          Width = 144
          Height = 15
          Caption = 'Movimentos de estoque'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
        end
        object chkSomenteProduto: TCheckBox
          Left = 420
          Top = 7
          Width = 260
          Height = 17
          Caption = 'Somente o produto selecionado'
          Checked = True
          State = cbChecked
          TabOrder = 0
          OnClick = chkSomenteProdutoClick
        end
      end
      object grdMovimentos: TDBGrid
        Left = 0
        Top = 353
        Width = 1092
        Height = 230
        Align = alClient
        DataSource = dsMovimentos
        Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgAlwaysShowSelection, dgCancelOnExit]
        ReadOnly = True
        TabOrder = 3
        TitleFont.Charset = DEFAULT_CHARSET
        TitleFont.Color = clWindowText
        TitleFont.Height = -12
        TitleFont.Name = 'Segoe UI'
        TitleFont.Style = []
        Columns = <
          item
            Expanded = False
            FieldName = 'ID'
            Title.Caption = 'Movimento'
            Width = 72
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'DATA_HORA'
            Title.Caption = 'Data e hora'
            Width = 124
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'PRODUTO_ID'
            Title.Caption = 'Produto'
            Width = 56
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'DESCRICAO'
            Title.Caption = 'Descri'#231#227'o'
            Width = 200
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'TIPO'
            Title.Caption = 'Tipo'
            Width = 60
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'QUANTIDADE'
            Title.Caption = 'Quantidade'
            Width = 72
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'FISICO_ANTERIOR'
            Title.Caption = 'F'#237'sico anterior'
            Width = 88
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'FISICO_POSTERIOR'
            Title.Caption = 'F'#237'sico posterior'
            Width = 92
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'MOTIVO'
            Title.Caption = 'Motivo'
            Width = 320
            Visible = True
          end>
      end
    end
  end
  object dsTentativas: TDataSource
    OnDataChange = dsTentativasDataChange
    Left = 960
    Top = 160
  end
  object dsPedidos: TDataSource
    OnDataChange = dsPedidosDataChange
    Left = 960
    Top = 216
  end
  object dsItens: TDataSource
    Left = 960
    Top = 272
  end
  object dsClientes: TDataSource
    OnDataChange = dsClientesDataChange
    Left = 1032
    Top = 160
  end
  object dsProdutos: TDataSource
    OnDataChange = dsProdutosDataChange
    Left = 1032
    Top = 216
  end
  object dsMovimentos: TDataSource
    Left = 1032
    Top = 272
  end
end
