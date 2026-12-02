unit Sig.View.Configuracao;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, System.UITypes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls,
  Sig.Config;

type
  TFrmConfiguracao = class(TForm)
    grpBanco: TGroupBox;
    lblServidor: TLabel;
    edtServidor: TEdit;
    lblPorta: TLabel;
    edtPorta: TEdit;
    lblArquivo: TLabel;
    edtArquivo: TEdit;
    lblUsuarioBanco: TLabel;
    edtUsuarioBanco: TEdit;
    lblSenhaBanco: TLabel;
    edtSenhaBanco: TEdit;
    lblBiblioteca: TLabel;
    edtBiblioteca: TEdit;
    btnTestarBanco: TButton;
    lblResultadoTeste: TLabel;
    grpPortal: TGroupBox;
    lblUrl: TLabel;
    edtUrl: TEdit;
    lblUsuarioPortal: TLabel;
    edtUsuarioPortal: TEdit;
    lblSenhaPortal: TLabel;
    edtSenhaPortal: TEdit;
    lblTempoLimite: TLabel;
    edtTempoLimite: TEdit;
    lblAvisoSenhas: TLabel;
    pnlBotoes: TPanel;
    btnSalvar: TButton;
    btnCancelar: TButton;
    procedure btnTestarBancoClick(Sender: TObject);
    procedure btnSalvarClick(Sender: TObject);
  private
    FConfig: TConfiguracao;
    procedure Exibir(const AConfig: TConfiguracao);
    function LerTela(out AConfig: TConfiguracao): Boolean;
    procedure Recusar(const ATexto: string; AFoco: TWinControl);
  public
    class function Executar(AOwner: TComponent; var AConfig: TConfiguracao): Boolean;
  end;

implementation

uses
  System.Variants,
  Sig.Banco;

{$R *.dfm}

const
  PORTA_MAXIMA = 65535;
  TEMPO_LIMITE_MINIMO = 1000;
  TEMPO_LIMITE_MAXIMO = 120000;

class function TFrmConfiguracao.Executar(AOwner: TComponent;
  var AConfig: TConfiguracao): Boolean;
var
  F: TFrmConfiguracao;
begin
  F := TFrmConfiguracao.Create(AOwner);
  try
    F.FConfig := AConfig;
    F.Exibir(AConfig);
    F.lblResultadoTeste.Caption := '';
    Result := F.ShowModal = mrOk;
    if Result then
      AConfig := F.FConfig;
  finally
    F.Free;
  end;
end;

procedure TFrmConfiguracao.Exibir(const AConfig: TConfiguracao);
begin
  edtServidor.Text := AConfig.Banco.Servidor;
  edtPorta.Text := IntToStr(AConfig.Banco.Porta);
  edtArquivo.Text := AConfig.Banco.Arquivo;
  edtUsuarioBanco.Text := AConfig.Banco.Usuario;
  edtSenhaBanco.Text := AConfig.Banco.Senha;
  edtBiblioteca.Text := AConfig.Banco.BibliotecaCliente;

  edtUrl.Text := AConfig.Portal.UrlBase;
  edtUsuarioPortal.Text := AConfig.Portal.Usuario;
  edtSenhaPortal.Text := AConfig.Portal.Senha;
  edtTempoLimite.Text := IntToStr(AConfig.Portal.TempoLimiteMs);
end;

procedure TFrmConfiguracao.Recusar(const ATexto: string; AFoco: TWinControl);
begin
  MessageDlg(ATexto, mtWarning, [mbOK], 0);
  if Assigned(AFoco) and AFoco.CanFocus then
    AFoco.SetFocus;
end;

function TFrmConfiguracao.LerTela(out AConfig: TConfiguracao): Boolean;
var
  Porta, TempoLimite: Integer;
  Url: string;
begin
  Result := False;
  AConfig := FConfig;

  Porta := 0;
  if (Trim(edtPorta.Text) <> '') and
    (not TryStrToInt(Trim(edtPorta.Text), Porta) or (Porta < 0) or (Porta > PORTA_MAXIMA)) then
  begin
    Recusar(Format('Porta inválida. Use um número de 1 a %d, ou deixe vazio para o padrão.',
      [PORTA_MAXIMA]), edtPorta);
    Exit;
  end;
  if Trim(edtArquivo.Text) = '' then
  begin
    Recusar('Informe o arquivo do banco (.FDB) ou o alias.', edtArquivo);
    Exit;
  end;
  if Trim(edtUsuarioBanco.Text) = '' then
  begin
    Recusar('Informe o usuário do banco.', edtUsuarioBanco);
    Exit;
  end;
  if (Trim(edtBiblioteca.Text) <> '') and not FileExists(Trim(edtBiblioteca.Text)) then
  begin
    Recusar('A biblioteca cliente informada não existe. Deixe vazio para usar a ' +
      'fbclient.dll do PATH.', edtBiblioteca);
    Exit;
  end;

  Url := Trim(edtUrl.Text);
  if not (Url.StartsWith('http://', True) or Url.StartsWith('https://', True)) then
  begin
    Recusar('A URL do portal deve começar com http:// ou https://.', edtUrl);
    Exit;
  end;
  while Url.EndsWith('/') do
    Url := Url.Substring(0, Url.Length - 1);
  if Trim(edtUsuarioPortal.Text) = '' then
  begin
    Recusar('Informe o usuário do portal.', edtUsuarioPortal);
    Exit;
  end;
  if not TryStrToInt(Trim(edtTempoLimite.Text), TempoLimite) or
    (TempoLimite < TEMPO_LIMITE_MINIMO) or (TempoLimite > TEMPO_LIMITE_MAXIMO) then
  begin
    Recusar(Format('Tempo limite inválido. Use de %d a %d milissegundos.',
      [TEMPO_LIMITE_MINIMO, TEMPO_LIMITE_MAXIMO]), edtTempoLimite);
    Exit;
  end;

  AConfig.Banco.Servidor := Trim(edtServidor.Text);
  AConfig.Banco.Porta := Porta;
  AConfig.Banco.Arquivo := Trim(edtArquivo.Text);
  AConfig.Banco.Usuario := Trim(edtUsuarioBanco.Text);
  AConfig.Banco.Senha := edtSenhaBanco.Text;
  AConfig.Banco.BibliotecaCliente := Trim(edtBiblioteca.Text);

  AConfig.Portal.UrlBase := Url;
  AConfig.Portal.Usuario := Trim(edtUsuarioPortal.Text);
  AConfig.Portal.Senha := edtSenhaPortal.Text;
  AConfig.Portal.TempoLimiteMs := TempoLimite;
  Result := True;
end;

procedure TFrmConfiguracao.btnTestarBancoClick(Sender: TObject);
var
  Config: TConfiguracao;
  Banco: TBanco;
  Versao: string;
begin
  if not LerTela(Config) then
    Exit;
  lblResultadoTeste.Caption := 'Conectando...';
  lblResultadoTeste.Font.Color := clWindowText;
  lblResultadoTeste.Update;
  Screen.Cursor := crHourGlass;
  try
    try
      Banco := TBanco.Create(Config.Banco, ExtractFilePath(ParamStr(0)));
      try
        Banco.Conectar;
        Versao := VarToStr(Banco.Conexao.ExecSQLScalar(
          'SELECT RDB$GET_CONTEXT(''SYSTEM'', ''ENGINE_VERSION'') FROM RDB$DATABASE'));
      finally
        Banco.Free;
      end;
      lblResultadoTeste.Font.Color := clGreen;
      lblResultadoTeste.Caption := Format('Conectado ao Firebird %s em %s.',
        [Versao, Config.Banco.ArquivoCompleto(ExtractFilePath(ParamStr(0)))]);
    except
      on E: Exception do
      begin
        lblResultadoTeste.Font.Color := clRed;
        lblResultadoTeste.Caption := 'Falha: ' + DescreverErroBanco(E);
      end;
    end;
  finally
    Screen.Cursor := crDefault;
  end;
end;

procedure TFrmConfiguracao.btnSalvarClick(Sender: TObject);
var
  Config: TConfiguracao;
begin
  if not LerTela(Config) then
    Exit;
  FConfig := Config;
  ModalResult := mrOk;
end;

end.
