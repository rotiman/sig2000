object FrmConfiguracao: TFrmConfiguracao
  Left = 0
  Top = 0
  BorderStyle = bsDialog
  Caption = 'Configura'#231#227'o'
  ClientHeight = 500
  ClientWidth = 560
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poOwnerFormCenter
  TextHeight = 15
  object lblAvisoSenhas: TLabel
    Left = 16
    Top = 410
    Width = 528
    Height = 40
    AutoSize = False
    Caption =
      'As senhas ficam somente no arquivo SIG2000.ini ao lado do execut'#225 +
      'vel, que n'#227'o vai para o Git. Os tokens de acesso do portal ficam s' +
      #243' na mem'#243'ria e nunca s'#227'o gravados.'
    WordWrap = True
  end
  object grpBanco: TGroupBox
    Left = 16
    Top = 10
    Width = 528
    Height = 232
    Caption = ' Banco de dados (Firebird) '
    TabOrder = 0
    object lblServidor: TLabel
      Left = 14
      Top = 24
      Width = 245
      Height = 15
      Caption = 'Servidor (vazio = conex'#227'o local, sem TCP/IP)'
    end
    object lblPorta: TLabel
      Left = 300
      Top = 24
      Width = 28
      Height = 15
      Caption = 'Porta'
    end
    object lblArquivo: TLabel
      Left = 14
      Top = 74
      Width = 349
      Height = 15
      Caption = 'Arquivo do banco ou alias (relativo = relativo ao execut'#225'vel)'
    end
    object lblUsuarioBanco: TLabel
      Left = 14
      Top = 124
      Width = 40
      Height = 15
      Caption = 'Usu'#225'rio'
    end
    object lblSenhaBanco: TLabel
      Left = 180
      Top = 124
      Width = 32
      Height = 15
      Caption = 'Senha'
    end
    object lblBiblioteca: TLabel
      Left = 346
      Top = 124
      Width = 166
      Height = 15
      Caption = 'Biblioteca cliente (fbclient.dll)'
    end
    object lblResultadoTeste: TLabel
      Left = 140
      Top = 182
      Width = 374
      Height = 40
      AutoSize = False
      Caption = 'lblResultadoTeste'
      WordWrap = True
    end
    object edtServidor: TEdit
      Left = 14
      Top = 43
      Width = 272
      Height = 23
      TabOrder = 0
    end
    object edtPorta: TEdit
      Left = 300
      Top = 43
      Width = 80
      Height = 23
      MaxLength = 5
      NumbersOnly = True
      TabOrder = 1
    end
    object edtArquivo: TEdit
      Left = 14
      Top = 93
      Width = 500
      Height = 23
      TabOrder = 2
    end
    object edtUsuarioBanco: TEdit
      Left = 14
      Top = 143
      Width = 152
      Height = 23
      TabOrder = 3
    end
    object edtSenhaBanco: TEdit
      Left = 180
      Top = 143
      Width = 152
      Height = 23
      PasswordChar = '*'
      TabOrder = 4
    end
    object edtBiblioteca: TEdit
      Left = 346
      Top = 143
      Width = 168
      Height = 23
      TabOrder = 5
    end
    object btnTestarBanco: TButton
      Left = 14
      Top = 182
      Width = 112
      Height = 27
      Caption = 'Testar conex'#227'o'
      TabOrder = 6
      OnClick = btnTestarBancoClick
    end
  end
  object grpPortal: TGroupBox
    Left = 16
    Top = 252
    Width = 528
    Height = 148
    Caption = ' Portal B2B (DummyJSON) '
    TabOrder = 1
    object lblUrl: TLabel
      Left = 14
      Top = 24
      Width = 21
      Height = 15
      Caption = 'URL'
    end
    object lblUsuarioPortal: TLabel
      Left = 14
      Top = 78
      Width = 40
      Height = 15
      Caption = 'Usu'#225'rio'
    end
    object lblSenhaPortal: TLabel
      Left = 180
      Top = 78
      Width = 32
      Height = 15
      Caption = 'Senha'
    end
    object lblTempoLimite: TLabel
      Left = 346
      Top = 78
      Width = 117
      Height = 15
      Caption = 'Tempo limite (ms)'
    end
    object edtUrl: TEdit
      Left = 14
      Top = 43
      Width = 500
      Height = 23
      TabOrder = 0
    end
    object edtUsuarioPortal: TEdit
      Left = 14
      Top = 97
      Width = 152
      Height = 23
      TabOrder = 1
    end
    object edtSenhaPortal: TEdit
      Left = 180
      Top = 97
      Width = 152
      Height = 23
      PasswordChar = '*'
      TabOrder = 2
    end
    object edtTempoLimite: TEdit
      Left = 346
      Top = 97
      Width = 100
      Height = 23
      MaxLength = 6
      NumbersOnly = True
      TabOrder = 3
    end
  end
  object pnlBotoes: TPanel
    Left = 0
    Top = 456
    Width = 560
    Height = 44
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 2
    object btnSalvar: TButton
      Left = 358
      Top = 8
      Width = 90
      Height = 27
      Caption = 'Salvar'
      Default = True
      TabOrder = 0
      OnClick = btnSalvarClick
    end
    object btnCancelar: TButton
      Left = 454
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
