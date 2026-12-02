object FrmCliente: TFrmCliente
  Left = 0
  Top = 0
  BorderStyle = bsDialog
  Caption = 'Cadastrar cliente'
  ClientHeight = 226
  ClientWidth = 440
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poOwnerFormCenter
  TextHeight = 15
  object lblCodPortal: TLabel
    Left = 16
    Top = 14
    Width = 179
    Height = 15
    Caption = 'C'#243'digo do cliente no portal (userId)'
  end
  object lblNome: TLabel
    Left = 16
    Top = 68
    Width = 33
    Height = 15
    Caption = 'Nome'
  end
  object lblAviso: TLabel
    Left = 16
    Top = 122
    Width = 408
    Height = 48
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
  object edtCodPortal: TEdit
    Left = 16
    Top = 33
    Width = 140
    Height = 23
    MaxLength = 9
    NumbersOnly = True
    TabOrder = 0
  end
  object edtNome: TEdit
    Left = 16
    Top = 87
    Width = 408
    Height = 23
    MaxLength = 100
    TabOrder = 1
  end
  object pnlBotoes: TPanel
    Left = 0
    Top = 182
    Width = 440
    Height = 44
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 2
    object btnGravar: TButton
      Left = 238
      Top = 8
      Width = 90
      Height = 27
      Caption = 'Gravar'
      Default = True
      TabOrder = 0
      OnClick = btnGravarClick
    end
    object btnCancelar: TButton
      Left = 334
      Top = 8
      Width = 90
      Height = 27
      Cancel = True
      Caption = 'Cancelar'
      ModalResult = 2
      TabOrder = 1
    end
  end
end
