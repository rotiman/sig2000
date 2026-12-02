unit Sig.View.AjusteEstoque;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, System.UITypes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls,
  Sig.Repo.Estoque, Sig.Servico.Estoque;

type
  TFrmAjusteEstoque = class(TForm)
    lblProduto: TLabel;
    lblSaldo: TLabel;
    lblQuantidade: TLabel;
    edtQuantidade: TEdit;
    lblMotivo: TLabel;
    edtMotivo: TEdit;
    lblAviso: TLabel;
    pnlBotoes: TPanel;
    btnGravar: TButton;
    btnCancelar: TButton;
    procedure btnGravarClick(Sender: TObject);
  private
    FServico: TServicoEstoque;
    FProdutoId: Integer;
    FTipo: TTipoMovimento;
    procedure MostrarSaldo(const ATitulo: string; const ASaldo: TSaldo);
    procedure Avisar(const ATexto: string; AFoco: TWinControl);
  public
    class function Executar(AOwner: TComponent; AServico: TServicoEstoque;
      AProdutoId: Integer; const ADescricao: string; ATipo: TTipoMovimento): Boolean;
  end;

implementation

uses
  Sig.Tipos, Sig.Banco;

{$R *.dfm}

class function TFrmAjusteEstoque.Executar(AOwner: TComponent; AServico: TServicoEstoque;
  AProdutoId: Integer; const ADescricao: string; ATipo: TTipoMovimento): Boolean;
var
  F: TFrmAjusteEstoque;
begin
  F := TFrmAjusteEstoque.Create(AOwner);
  try
    F.FServico := AServico;
    F.FProdutoId := AProdutoId;
    F.FTipo := ATipo;
    F.lblAviso.Caption := '';
    if ATipo = tmEntrada then
    begin
      F.Caption := 'Entrada de estoque';
      F.btnGravar.Caption := 'Registrar entrada';
    end
    else
    begin
      F.Caption := 'Saída de estoque';
      F.btnGravar.Caption := 'Registrar saída';
    end;
    F.lblProduto.Caption := Format('Produto %d - %s', [AProdutoId, ADescricao]);

    try
      F.MostrarSaldo('Saldo ao abrir', AServico.ConsultarSaldo(AProdutoId));
    except
      on E: Exception do
      begin
        F.lblSaldo.Caption := 'Saldo indisponível.';
        F.lblAviso.Caption := 'Não foi possível ler o saldo: ' + DescreverErroBanco(E);
      end;
    end;

    F.ActiveControl := F.edtQuantidade;
    Result := F.ShowModal = mrOk;
  finally
    F.Free;
  end;
end;

procedure TFrmAjusteEstoque.MostrarSaldo(const ATitulo: string; const ASaldo: TSaldo);
begin
  if not ASaldo.Existe then
    lblSaldo.Caption := ATitulo + ': produto ainda sem linha de estoque (a primeira entrada a cria).'
  else
    lblSaldo.Caption := Format('%s: físico %d, reservado %d, disponível %d.',
      [ATitulo, ASaldo.Fisico, ASaldo.Reservado, ASaldo.Disponivel]);
end;

procedure TFrmAjusteEstoque.Avisar(const ATexto: string; AFoco: TWinControl);
begin
  lblAviso.Caption := ATexto;
  if Assigned(AFoco) and AFoco.CanFocus then
  begin
    AFoco.SetFocus;
    if AFoco is TCustomEdit then
      TCustomEdit(AFoco).SelectAll;
  end;
end;

procedure TFrmAjusteEstoque.btnGravarClick(Sender: TObject);
var
  Quantidade: Integer;
  Resultado: TResultadoAjuste;
begin
  lblAviso.Caption := '';
  try
    Quantidade := ValidarQuantidade(edtQuantidade.Text);
  except
    on E: EValidacao do
    begin
      Avisar(E.Message, edtQuantidade);
      Exit;
    end;
  end;

  try
    Screen.Cursor := crHourGlass;
    try
      Resultado := FServico.Registrar(FProdutoId, FTipo, Quantidade, edtMotivo.Text);
    finally
      Screen.Cursor := crDefault;
    end;
  except
    on E: EValidacao do
    begin
      Avisar(E.Message, edtMotivo);
      Exit;
    end;
    on E: Exception do
    begin
      Avisar('Não foi possível gravar o ajuste: ' + DescreverErroBanco(E), nil);
      Exit;
    end;
  end;

  if not Resultado.Efetivado then
  begin
    MostrarSaldo('Saldo atual', Resultado.Saldo);
    Avisar(Resultado.Mensagem, edtQuantidade);
    Exit;
  end;

  MessageDlg(Resultado.Mensagem, mtInformation, [mbOK], 0);
  ModalResult := mrOk;
end;

end.
