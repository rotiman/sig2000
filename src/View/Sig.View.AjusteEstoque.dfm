object FrmAjusteEstoque: TFrmAjusteEstoque
  Left = 0
  Top = 0
  BorderStyle = bsDialog
  Caption = 'Ajuste de estoque'
  ClientHeight = 286
  ClientWidth = 480
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poOwnerFormCenter
  TextHeight = 15
  object lblProduto: TLabel
    Left = 16
    Top = 12
    Width = 448
    Height = 19
    AutoSize = False
    Caption = 'lblProduto'
    EllipsisPosition = epEndEllipsis
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Segoe UI'
    Font.Style = [fsBold]
    ParentFont = False
  end
  object lblSaldo: TLabel
    Left = 16
    Top = 36
    Width = 448
    Height = 32
    AutoSize = False
    Caption = 'lblSaldo'
    WordWrap = True
  end
  object lblQuantidade: TLabel
    Left = 16
    Top = 76
    Width = 62
    Height = 15
    Caption = 'Quantidade'
  end
  object lblMotivo: TLabel
    Left = 16
    Top = 130
    Width = 39
    Height = 15
    Caption = 'Motivo'
  end
  object lblAviso: TLabel
    Left = 16
    Top = 184
    Width = 448
    Height = 50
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
    Left = 16
    Top = 95
    Width = 100
    Height = 23
    MaxLength = 9
    NumbersOnly = True
    TabOrder = 0
  end
  object edtMotivo: TEdit
    Left = 16
    Top = 149
    Width = 448
    Height = 23
    MaxLength = 200
    TabOrder = 1
  end
  object pnlBotoes: TPanel
    Left = 0
    Top = 242
    Width = 480
    Height = 44
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 2
    object btnGravar: TButton
      Left = 246
      Top = 8
      Width = 122
      Height = 27
      Caption = 'Registrar'
      Default = True
      TabOrder = 0
      OnClick = btnGravarClick
    end
    object btnCancelar: TButton
      Left = 374
      Top = 8
      Width = 90
      Height = 27
      Cancel = True
      Caption = 'Fechar'
      ModalResult = 2
      TabOrder = 1
    end
  end
end
