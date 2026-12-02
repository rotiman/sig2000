object FrmSelecionarProduto: TFrmSelecionarProduto
  Left = 0
  Top = 0
  ActiveControl = edtFiltro
  Caption = 'Selecionar produto do estoque'
  ClientHeight = 480
  ClientWidth = 760
  Color = clBtnFace
  Constraints.MinHeight = 380
  Constraints.MinWidth = 640
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poOwnerFormCenter
  TextHeight = 15
  object pnlTopo: TPanel
    Left = 0
    Top = 0
    Width = 760
    Height = 56
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 0
    DesignSize = (
      760
      56)
    object lblFiltro: TLabel
      Left = 12
      Top = 6
      Width = 308
      Height = 15
      Caption = 'Pesquisar (c'#243'digo interno, c'#243'digo do portal ou descri'#231#227'o)'
    end
    object lblInfo: TLabel
      Left = 422
      Top = 28
      Width = 326
      Height = 15
      Anchors = [akLeft, akTop, akRight]
      AutoSize = False
      Caption = 'lblInfo'
      EllipsisPosition = epEndEllipsis
    end
    object edtFiltro: TEdit
      Left = 12
      Top = 24
      Width = 300
      Height = 23
      TabOrder = 0
      OnKeyPress = edtFiltroKeyPress
    end
    object btnPesquisar: TButton
      Left = 320
      Top = 23
      Width = 90
      Height = 25
      Caption = 'Pesquisar'
      TabOrder = 1
      OnClick = btnPesquisarClick
    end
  end
  object lvProdutos: TListView
    AlignWithMargins = True
    Left = 12
    Top = 56
    Width = 736
    Height = 304
    Margins.Left = 12
    Margins.Top = 0
    Margins.Right = 12
    Margins.Bottom = 4
    Align = alClient
    Columns = <
      item
        Alignment = taRightJustify
        Caption = 'C'#243'digo'
        Width = 68
      end
      item
        Caption = 'Descri'#231#227'o'
        Width = 280
      end
      item
        Alignment = taRightJustify
        Caption = 'F'#237'sico'
        Width = 74
      end
      item
        Alignment = taRightJustify
        Caption = 'Reservado'
        Width = 78
      end
      item
        Alignment = taRightJustify
        Caption = 'Dispon'#237'vel'
        Width = 80
      end
      item
        Alignment = taRightJustify
        Caption = 'Pre'#231'o unit'#225'rio'
        Width = 118
      end>
    GridLines = True
    HideSelection = False
    ReadOnly = True
    RowSelect = True
    TabOrder = 1
    ViewStyle = vsReport
    OnCustomDrawItem = lvProdutosCustomDrawItem
    OnDblClick = lvProdutosDblClick
    OnSelectItem = lvProdutosSelectItem
  end
  object pnlSelecao: TPanel
    Left = 0
    Top = 364
    Width = 760
    Height = 116
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 2
    DesignSize = (
      760
      116)
    object lblQuantidade: TLabel
      Left = 12
      Top = 8
      Width = 62
      Height = 15
      Caption = 'Quantidade'
    end
    object lblPreco: TLabel
      Left = 128
      Top = 8
      Width = 104
      Height = 15
      Caption = 'Pre'#231'o unit'#225'rio (R$)'
    end
    object lblSubtotal: TLabel
      Left = 276
      Top = 29
      Width = 472
      Height = 17
      Anchors = [akLeft, akTop, akRight]
      AutoSize = False
      Caption = 'Total do item: R$ 0,00'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object lblAviso: TLabel
      Left = 12
      Top = 54
      Width = 736
      Height = 24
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
    object edtQuantidade: TEdit
      Left = 12
      Top = 26
      Width = 100
      Height = 23
      MaxLength = 9
      NumbersOnly = True
      TabOrder = 0
      Text = '1'
      OnChange = ValoresChange
    end
    object edtPreco: TEdit
      Left = 128
      Top = 26
      Width = 130
      Height = 23
      MaxLength = 18
      TabOrder = 1
      Text = '0,00'
      OnChange = ValoresChange
    end
    object btnConfirmar: TButton
      Left = 548
      Top = 82
      Width = 104
      Height = 27
      Anchors = [akTop, akRight]
      Caption = 'Confirmar'
      Default = True
      TabOrder = 2
      OnClick = btnConfirmarClick
    end
    object btnCancelar: TButton
      Left = 658
      Top = 82
      Width = 90
      Height = 27
      Anchors = [akTop, akRight]
      Cancel = True
      Caption = 'Cancelar'
      ModalResult = 2
      TabOrder = 3
    end
  end
end
