object FrmPedidoManual: TFrmPedidoManual
  Left = 0
  Top = 0
  ActiveControl = cbxCliente
  Caption = 'Incluir pedido'
  ClientHeight = 520
  ClientWidth = 780
  Color = clBtnFace
  Constraints.MinHeight = 440
  Constraints.MinWidth = 660
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poOwnerFormCenter
  OnDestroy = FormDestroy
  TextHeight = 15
  object grpDados: TGroupBox
    AlignWithMargins = True
    Left = 12
    Top = 10
    Width = 756
    Height = 124
    Margins.Left = 12
    Margins.Top = 10
    Margins.Right = 12
    Margins.Bottom = 4
    Align = alTop
    Caption = 'Dados do pedido'
    TabOrder = 0
    DesignSize = (
      756
      124)
    object lblNumero: TLabel
      Left = 12
      Top = 22
      Width = 101
      Height = 15
      Caption = 'N'#250'mero do pedido'
    end
    object lblData: TLabel
      Left = 148
      Top = 22
      Width = 82
      Height = 15
      Caption = 'Data do pedido'
    end
    object lblCliente: TLabel
      Left = 284
      Top = 22
      Width = 37
      Height = 15
      Caption = 'Cliente'
    end
    object lblObservacao: TLabel
      Left = 12
      Top = 70
      Width = 122
      Height = 15
      Caption = 'Observa'#231#227'o (opcional)'
    end
    object edtNumero: TEdit
      Left = 12
      Top = 40
      Width = 120
      Height = 23
      Color = clBtnFace
      ReadOnly = True
      TabOrder = 0
      TabStop = False
    end
    object dtpData: TDateTimePicker
      Left = 148
      Top = 40
      Width = 120
      Height = 23
      Date = 46000.000000000000000000
      Time = 0.000000000000000000
      TabOrder = 1
    end
    object cbxCliente: TComboBox
      Left = 284
      Top = 40
      Width = 460
      Height = 23
      Anchors = [akLeft, akTop, akRight]
      Style = csDropDownList
      TabOrder = 2
    end
    object edtObservacao: TEdit
      Left = 12
      Top = 88
      Width = 732
      Height = 23
      Anchors = [akLeft, akTop, akRight]
      MaxLength = 500
      TabOrder = 3
    end
  end
  object pnlAcoesItens: TPanel
    Left = 0
    Top = 138
    Width = 780
    Height = 40
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 1
    object lblItens: TLabel
      Left = 12
      Top = 12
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
    object btnAdicionarProduto: TButton
      Left = 140
      Top = 7
      Width = 132
      Height = 26
      Caption = 'Adicionar produto...'
      TabOrder = 0
      OnClick = btnAdicionarProdutoClick
    end
    object btnAlterarQuantidade: TButton
      Left = 278
      Top = 7
      Width = 134
      Height = 26
      Caption = 'Alterar quantidade...'
      TabOrder = 1
      OnClick = btnAlterarQuantidadeClick
    end
    object btnRemoverProduto: TButton
      Left = 418
      Top = 7
      Width = 118
      Height = 26
      Caption = 'Remover produto'
      TabOrder = 2
      OnClick = btnRemoverProdutoClick
    end
  end
  object lvItens: TListView
    AlignWithMargins = True
    Left = 12
    Top = 178
    Width = 756
    Height = 270
    Margins.Left = 12
    Margins.Top = 0
    Margins.Right = 12
    Margins.Bottom = 4
    Align = alClient
    Columns = <
      item
        Alignment = taRightJustify
        Caption = 'C'#243'digo'
        Width = 72
      end
      item
        Caption = 'Produto'
        Width = 326
      end
      item
        Alignment = taRightJustify
        Caption = 'Quantidade'
        Width = 84
      end
      item
        Alignment = taRightJustify
        Caption = 'Pre'#231'o unit'#225'rio'
        Width = 120
      end
      item
        Alignment = taRightJustify
        Caption = 'Total do item'
        Width = 124
      end>
    GridLines = True
    HideSelection = False
    ReadOnly = True
    RowSelect = True
    TabOrder = 2
    ViewStyle = vsReport
    OnDblClick = lvItensDblClick
    OnSelectItem = lvItensSelectItem
  end
  object pnlRodape: TPanel
    Left = 0
    Top = 452
    Width = 780
    Height = 68
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 3
    DesignSize = (
      780
      68)
    object lblTotal: TLabel
      Left = 12
      Top = 8
      Width = 520
      Height = 19
      Anchors = [akLeft, akTop, akRight]
      AutoSize = False
      Caption = 'Total do pedido: R$ 0,00'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object lblAviso: TLabel
      Left = 12
      Top = 30
      Width = 520
      Height = 32
      Anchors = [akLeft, akTop, akRight]
      AutoSize = False
      Caption = 'lblAviso'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clRed
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      WordWrap = True
    end
    object btnGravar: TButton
      Left = 550
      Top = 20
      Width = 118
      Height = 28
      Anchors = [akTop, akRight]
      Caption = 'Gravar Pedido'
      Default = True
      TabOrder = 0
      OnClick = btnGravarClick
    end
    object btnCancelar: TButton
      Left = 674
      Top = 20
      Width = 94
      Height = 28
      Anchors = [akTop, akRight]
      Cancel = True
      Caption = 'Cancelar'
      ModalResult = 2
      TabOrder = 1
    end
  end
end
