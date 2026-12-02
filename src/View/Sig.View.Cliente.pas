unit Sig.View.Cliente;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, System.UITypes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls,
  Sig.Repo.Cadastros, Sig.Servico.Clientes;

type
  TFrmCliente = class(TForm)
    lblCodPortal: TLabel;
    edtCodPortal: TEdit;
    lblNome: TLabel;
    edtNome: TEdit;
    lblAviso: TLabel;
    pnlBotoes: TPanel;
    btnGravar: TButton;
    btnCancelar: TButton;
    procedure btnGravarClick(Sender: TObject);
  private
    FServico: TServicoClientes;
    FModoEdicao: Boolean;
    FClienteId: Integer;
    procedure Avisar(const ATexto: string; AFoco: TWinControl);
  public
    class function Executar(AOwner: TComponent; AServico: TServicoClientes;
      ACodPortal: Integer; out AClienteId: Integer): Boolean;
    class function ExecutarAlteracao(AOwner: TComponent; AServico: TServicoClientes;
      const ACliente: TClienteErp): Boolean;
  end;

implementation

uses
  Sig.Tipos, Sig.Banco;

{$R *.dfm}

class function TFrmCliente.Executar(AOwner: TComponent; AServico: TServicoClientes;
  ACodPortal: Integer; out AClienteId: Integer): Boolean;
var
  F: TFrmCliente;
begin
  AClienteId := 0;
  F := TFrmCliente.Create(AOwner);
  try
    F.FServico := AServico;
    F.FModoEdicao := False;
    F.lblAviso.Caption := '';
    if ACodPortal > 0 then
    begin
      F.edtCodPortal.Text := IntToStr(ACodPortal);
      F.ActiveControl := F.edtNome;
    end
    else
      F.ActiveControl := F.edtCodPortal;
    Result := F.ShowModal = mrOk;
    if Result then
      AClienteId := F.FClienteId;
  finally
    F.Free;
  end;
end;

class function TFrmCliente.ExecutarAlteracao(AOwner: TComponent; AServico: TServicoClientes;
  const ACliente: TClienteErp): Boolean;
var
  F: TFrmCliente;
begin
  F := TFrmCliente.Create(AOwner);
  try
    F.FServico := AServico;
    F.FModoEdicao := True;
    F.FClienteId := ACliente.Id;
    F.Caption := Format('Alterar cliente (código interno %d)', [ACliente.Id]);
    F.lblAviso.Caption := '';
    F.edtCodPortal.Text := IntToStr(ACliente.CodPortal);
    F.edtNome.Text := ACliente.Nome;
    F.ActiveControl := F.edtNome;
    Result := F.ShowModal = mrOk;
  finally
    F.Free;
  end;
end;

procedure TFrmCliente.Avisar(const ATexto: string; AFoco: TWinControl);
begin
  lblAviso.Caption := ATexto;
  if Assigned(AFoco) and AFoco.CanFocus then
  begin
    AFoco.SetFocus;
    if AFoco is TCustomEdit then
      TCustomEdit(AFoco).SelectAll;
  end;
end;

procedure TFrmCliente.btnGravarClick(Sender: TObject);
var
  CodPortal: Integer;
  Resultado: TResultadoCadastro;
begin
  lblAviso.Caption := '';
  try
    CodPortal := ValidarCodigoPortal(edtCodPortal.Text);
  except
    on E: EValidacao do
    begin
      Avisar(E.Message, edtCodPortal);
      Exit;
    end;
  end;

  try
    Screen.Cursor := crHourGlass;
    try
      if FModoEdicao then
        Resultado := FServico.Alterar(FClienteId, CodPortal, edtNome.Text)
      else
        Resultado := FServico.Cadastrar(CodPortal, edtNome.Text);
    finally
      Screen.Cursor := crDefault;
    end;
  except
    on E: EValidacao do
    begin
      Avisar(E.Message, edtNome);
      Exit;
    end;
    on E: Exception do
    begin
      Avisar('Não foi possível gravar o cliente: ' + DescreverErroBanco(E), nil);
      Exit;
    end;
  end;

  if not Resultado.Gravado then
  begin
    if Resultado.ClienteId > 0 then
      Avisar(Resultado.Mensagem, edtCodPortal)
    else
      Avisar(Resultado.Mensagem, nil);
    Exit;
  end;

  if FModoEdicao then
    MessageDlg(Resultado.Mensagem, mtInformation, [mbOK], 0);
  FClienteId := Resultado.ClienteId;
  ModalResult := mrOk;
end;

end.
