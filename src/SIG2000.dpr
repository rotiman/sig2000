program SIG2000;

uses
  Vcl.Forms,
  FireDAC.VCLUI.Wait,
  Sig.Tipos in 'Dominio\Sig.Tipos.pas',
  Sig.Mensagens in 'Dominio\Sig.Mensagens.pas',
  Sig.Config in 'Infra\Sig.Config.pas',
  Sig.Banco in 'Infra\Sig.Banco.pas',
  Sig.Portal.Http in 'Portal\Sig.Portal.Http.pas',
  Sig.Portal.DummyJson in 'Portal\Sig.Portal.DummyJson.pas',
  Sig.Portal.Simulado in 'Portal\Sig.Portal.Simulado.pas',
  Sig.Repo.Cadastros in 'Repositorio\Sig.Repo.Cadastros.pas',
  Sig.Repo.Estoque in 'Repositorio\Sig.Repo.Estoque.pas',
  Sig.Repo.Pedidos in 'Repositorio\Sig.Repo.Pedidos.pas',
  Sig.Repo.Tentativas in 'Repositorio\Sig.Repo.Tentativas.pas',
  Sig.Servico.Clientes in 'Servico\Sig.Servico.Clientes.pas',
  Sig.Servico.Estoque in 'Servico\Sig.Servico.Estoque.pas',
  Sig.Servico.Importacao in 'Servico\Sig.Servico.Importacao.pas',
  Sig.Servico.Pedidos in 'Servico\Sig.Servico.Pedidos.pas',
  Sig.View.Principal in 'View\Sig.View.Principal.pas' {FrmPrincipal},
  Sig.View.Cliente in 'View\Sig.View.Cliente.pas' {FrmCliente},
  Sig.View.AjusteEstoque in 'View\Sig.View.AjusteEstoque.pas' {FrmAjusteEstoque},
  Sig.View.Configuracao in 'View\Sig.View.Configuracao.pas' {FrmConfiguracao},
  Sig.View.Simulador in 'View\Sig.View.Simulador.pas' {FrmSimulador},
  Sig.View.PedidosPortal in 'View\Sig.View.PedidosPortal.pas' {FrmPedidosPortal},
  Sig.View.SelecionarProduto in 'View\Sig.View.SelecionarProduto.pas' {FrmSelecionarProduto},
  Sig.View.PedidoManual in 'View\Sig.View.PedidoManual.pas' {FrmPedidoManual};

{$R *.res}

begin
  {$IFDEF DEBUG}
  ReportMemoryLeaksOnShutdown := True;
  {$ENDIF}
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.Title := 'SIG 2000 - Importação de pedidos B2B';
  Application.CreateForm(TFrmPrincipal, FrmPrincipal);
  Application.Run;
end.
