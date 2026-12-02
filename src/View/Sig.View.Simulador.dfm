object FrmSimulador: TFrmSimulador
  Left = 0
  Top = 0
  BorderStyle = bsDialog
  Caption = 'Portal simulado'
  ClientHeight = 600
  ClientWidth = 620
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poOwnerFormCenter
  OnCreate = FormCreate
  TextHeight = 15
  object lblCenario: TLabel
    Left = 16
    Top = 42
    Width = 80
    Height = 15
    Caption = 'Cen'#225'rio pronto'
  end
  object lblDescricaoCenario: TLabel
    Left = 16
    Top = 92
    Width = 588
    Height = 48
    AutoSize = False
    Caption = 'lblDescricaoCenario'
    WordWrap = True
  end
  object chkAtivo: TCheckBox
    Left = 16
    Top = 12
    Width = 588
    Height = 17
    Caption = 'Simular o portal (as importa'#231#245'es n'#227'o acessam a internet)'
    TabOrder = 0
  end
  object cbxCenario: TComboBox
    Left = 16
    Top = 61
    Width = 480
    Height = 23
    Style = csDropDownList
    DropDownCount = 16
    TabOrder = 1
    OnChange = cbxCenarioChange
  end
  object btnAplicarCenario: TButton
    Left = 504
    Top = 60
    Width = 100
    Height = 25
    Caption = 'Aplicar'
    TabOrder = 2
    OnClick = btnAplicarCenarioClick
  end
  object grpRespostas: TGroupBox
    Left = 24
    Top = 146
    Width = 588
    Height = 166
    Caption = ' Respostas do portal '
    TabOrder = 3
    object lblLogin: TLabel
      Left = 14
      Top = 22
      Width = 102
      Height = 15
      Caption = 'Login (/auth/login)'
    end
    object lblConsulta: TLabel
      Left = 300
      Top = 22
      Width = 188
      Height = 15
      Caption = 'Busca do carrinho (/auth/carts/{id})'
    end
    object lblRenovacao: TLabel
      Left = 14
      Top = 72
      Width = 139
      Height = 15
      Caption = 'Renova'#231#227'o (/auth/refresh)'
    end
    object lblConsultaRepetida: TLabel
      Left = 300
      Top = 72
      Width = 148
      Height = 15
      Caption = 'Busca repetida ap'#243's renovar'
    end
    object lblAtraso: TLabel
      Left = 14
      Top = 122
      Width = 152
      Height = 15
      Caption = 'Atraso de cada resposta (ms)'
    end
    object lblPausa: TLabel
      Left = 302
      Top = 120
      Width = 270
      Height = 34
      AutoSize = False
      Caption = 'Pausa com a venda aberta, antes do commit (ms)'
      WordWrap = True
    end
    object cbxLogin: TComboBox
      Left = 14
      Top = 41
      Width = 272
      Height = 23
      Style = csDropDownList
      TabOrder = 0
    end
    object cbxConsulta: TComboBox
      Left = 300
      Top = 41
      Width = 272
      Height = 23
      Style = csDropDownList
      TabOrder = 1
    end
    object cbxRenovacao: TComboBox
      Left = 14
      Top = 91
      Width = 272
      Height = 23
      Style = csDropDownList
      TabOrder = 2
    end
    object cbxConsultaRepetida: TComboBox
      Left = 300
      Top = 91
      Width = 272
      Height = 23
      Style = csDropDownList
      TabOrder = 3
    end
    object edtAtraso: TEdit
      Left = 14
      Top = 140
      Width = 70
      Height = 23
      MaxLength = 5
      NumbersOnly = True
      TabOrder = 4
    end
    object edtPausa: TEdit
      Left = 300
      Top = 138
      Width = 90
      Height = 23
      MaxLength = 5
      NumbersOnly = True
      TabOrder = 5
    end
  end
  object grpCarrinho: TGroupBox
    Left = 16
    Top = 322
    Width = 588
    Height = 226
    Caption = ' Carrinho devolvido pela busca '
    TabOrder = 4
    object lblModelo: TLabel
      Left = 14
      Top = 22
      Width = 41
      Height = 15
      Caption = 'Modelo'
    end
    object lblCarrinhoAjuda: TLabel
      Left = 14
      Top = 200
      Width = 558
      Height = 15
      AutoSize = False
      Caption = 
        '{ID} '#233' trocado pelo n'#250'mero consultado. Vazio = pedido 1 da Dummy' +
        'JSON.'
    end
    object cbxModelo: TComboBox
      Left = 14
      Top = 41
      Width = 452
      Height = 23
      Style = csDropDownList
      TabOrder = 0
    end
    object btnUsarModelo: TButton
      Left = 472
      Top = 40
      Width = 100
      Height = 25
      Caption = 'Usar modelo'
      TabOrder = 1
      OnClick = btnUsarModeloClick
    end
    object memCarrinho: TMemo
      Left = 14
      Top = 72
      Width = 558
      Height = 122
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Consolas'
      Font.Style = []
      ParentFont = False
      ScrollBars = ssVertical
      TabOrder = 2
    end
  end
  object pnlBotoes: TPanel
    Left = 0
    Top = 556
    Width = 620
    Height = 44
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 5
    object btnSalvar: TButton
      Left = 418
      Top = 8
      Width = 90
      Height = 27
      Caption = 'Salvar'
      Default = True
      TabOrder = 0
      OnClick = btnSalvarClick
    end
    object btnCancelar: TButton
      Left = 514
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
