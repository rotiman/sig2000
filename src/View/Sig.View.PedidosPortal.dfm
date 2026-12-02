object FrmPedidosPortal: TFrmPedidosPortal
  Left = 0
  Top = 0
  ActiveControl = lvPedidos
  Caption = 'Pedidos do portal'
  ClientHeight = 480
  ClientWidth = 780
  Color = clBtnFace
  Constraints.MinHeight = 320
  Constraints.MinWidth = 620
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
    Width = 780
    Height = 60
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 0
    DesignSize = (
      780
      60)
    object lblInfo: TLabel
      Left = 12
      Top = 10
      Width = 560
      Height = 17
      Anchors = [akLeft, akTop, akRight]
      AutoSize = False
      Caption = 'lblInfo'
      EllipsisPosition = epEndEllipsis
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object lblDica: TLabel
      Left = 12
      Top = 34
      Width = 560
      Height = 17
      Anchors = [akLeft, akTop, akRight]
      AutoSize = False
      Caption = 'lblDica'
      EllipsisPosition = epEndEllipsis
    end
    object chkSoNaoImportados: TCheckBox
      Left = 586
      Top = 9
      Width = 182
      Height = 19
      Anchors = [akTop, akRight]
      Caption = 'S'#243' os n'#227'o importados'
      TabOrder = 0
      OnClick = chkSoNaoImportadosClick
    end
    object btnAtualizar: TButton
      Left = 678
      Top = 30
      Width = 90
      Height = 25
      Anchors = [akTop, akRight]
      Caption = 'Atualizar'
      TabOrder = 1
      OnClick = btnAtualizarClick
    end
  end
  object lvPedidos: TListView
    AlignWithMargins = True
    Left = 12
    Top = 60
    Width = 756
    Height = 372
    Margins.Left = 12
    Margins.Top = 0
    Margins.Right = 12
    Margins.Bottom = 4
    Align = alClient
    Columns = <
      item
        Alignment = taRightJustify
        Caption = 'Pedido'
        Width = 70
      end
      item
        Alignment = taRightJustify
        Caption = 'Cliente no portal'
        Width = 110
      end
      item
        Alignment = taRightJustify
        Caption = 'Itens'
        Width = 55
      end
      item
        Alignment = taRightJustify
        Caption = 'Unidades'
        Width = 70
      end
      item
        Alignment = taRightJustify
        Caption = 'Total do pedido'
        Width = 120
      end
      item
        Caption = 'Situa'#231#227'o no SIG'
        Width = 300
      end>
    GridLines = True
    HideSelection = False
    ReadOnly = True
    RowSelect = True
    TabOrder = 1
    ViewStyle = vsReport
    OnCustomDrawItem = lvPedidosCustomDrawItem
    OnDblClick = lvPedidosDblClick
    OnSelectItem = lvPedidosSelectItem
  end
  object pnlRodape: TPanel
    Left = 0
    Top = 436
    Width = 780
    Height = 44
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 2
    DesignSize = (
      780
      44)
    object btnImportarSelecionado: TButton
      Left = 538
      Top = 8
      Width = 134
      Height = 27
      Anchors = [akTop, akRight]
      Caption = 'Importar selecionado'
      Default = True
      TabOrder = 0
      OnClick = btnImportarSelecionadoClick
    end
    object btnFechar: TButton
      Left = 678
      Top = 8
      Width = 90
      Height = 27
      Anchors = [akTop, akRight]
      Cancel = True
      Caption = 'Fechar'
      ModalResult = 2
      TabOrder = 1
    end
  end
end
