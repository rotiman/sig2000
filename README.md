# SIG-2000 — Importação de pedidos B2B com reserva de estoque

Solução do [desafio técnico SIG 2000](DESAFIO.md): aplicação VCL em Delphi com
banco Firebird que importa carrinhos da DummyJSON como pedidos B2B, reserva o
estoque de forma atômica, guarda o histórico de tentativas com **Tentar
novamente** e oferece as áreas **Clientes** e **Estoque**.

Tudo é nativo do RAD Studio: VCL, FireDAC, `System.Net.HttpClient`,
`System.JSON` e DUnitX. Não há componentes de terceiros.

## Versões e dependências

| Item | Versão usada |
|---|---|
| Delphi | RAD Studio 12 Athens (compilador 36.0), Win32 |
| Firebird | 3.0 (testado com o servidor e o `isql` 3.0.0.32483), dialeto 3, `CHARACTER SET UTF8` |
| Bibliotecas | Somente as nativas do RAD Studio: VCL, FireDAC (driver FB), `System.Net.HttpClient`, `System.JSON`, DUnitX (vem com o RAD Studio) |
| Cliente Firebird | `fbclient.dll` de **32 bits** (o executável é Win32) |

O código não usa nada exclusivo do Firebird 3, mas o Firebird 4 e o 5 não
foram testados aqui.

## Estrutura do repositório

```
DESAFIO.md               enunciado original
README.md                este arquivo
docs\telas\              telas da aplicação em execução (exemplo visual)
config\                  SIG2000.ini.exemplo (modelo da configuração local)
sql\                     01_estrutura.sql e 02_carga_inicial.sql (fornecidos pela SIG 2000)
sql\testes\              scripts dos cenários CA10b, CA11 e reinício dos dados
tools\                   criar_banco.cmd, reiniciar_dados.cmd, executar_sql.cmd
src\SIG2000.dproj        aplicação VCL
  Dominio\               tipos, status e mensagens ao usuário
  Infra\                 configuração (INI) e acesso ao Firebird (transações e repetição)
  Portal\                cliente HTTP nativo, protocolo DummyJSON e portal simulado
  Repositorio\           SQL de cadastros, estoque, pedidos e tentativas
  Servico\               importação, estoque e clientes (regras de negócio)
  View\                  telas VCL
testes\SIG2000Testes.dproj   testes DUnitX (console)
```

`bin\`, `dcu\`, `banco\` e qualquer `*.ini` estão no `.gitignore`: executáveis,
bancos e senhas nunca vão para o Git.

## Exemplo visual

Telas reais da aplicação em execução, na pasta [`docs/telas`](docs/telas).

**1. Importação e histórico.** Pedido 3 rejeitado por estoque insuficiente e
pedidos 1 e 2 importados. O botão **Pedidos do portal...** abre a lista de
todos os pedidos do portal.

![Importação e histórico](docs/telas/01-importacao-e-historico.png)

**2. Pedidos do portal.** Cada pedido com a situação no SIG: em verde os já
importados (com o número da venda), em vermelho escuro os que tiveram
tentativa sem sucesso.

![Pedidos do portal](docs/telas/02-pedidos-do-portal.png)

**3. Só os não importados.** O filtro esconde os pedidos que já viraram venda.

![Só os não importados](docs/telas/03-so-os-nao-importados.png)

**4. Importado pela lista.** O pedido 4, escolhido na lista, vira a venda 3 e
entra no histórico como `IMPORTADO`.

![Importado pela lista](docs/telas/04-importado-pela-lista.png)

**5. Pedidos: pesquisa.** Busca pelo número do pedido no portal.

![Pesquisa de pedidos](docs/telas/05-pedidos-pesquisa.png)

**6. Pedidos: Ver todos.** Lista todas as vendas importadas, com a quantidade
e os itens da venda selecionada.

![Ver todos os pedidos](docs/telas/06-pedidos-ver-todos.png)

## 1. Preparar o banco

Com o serviço do Firebird ativo:

```bat
tools\criar_banco.cmd
```

O script cria `banco\SIG2000.FDB` (dialeto 3, UTF8, páginas de 8 KB) e aplica
`sql\01_estrutura.sql` e `sql\02_carga_inicial.sql`. A senha do SYSDBA vem da
variável `ISC_PASSWORD` ou é digitada na hora, e não fica gravada em lugar
nenhum. Também aceita outro caminho e usuário:
`tools\criar_banco.cmd D:\dados\SIG2000.FDB SYSDBA`.

Para fazer à mão, crie um banco com dialeto 3 e rode os dois scripts no `isql`.

Para voltar à carga inicial (apaga pedidos, tentativas e movimentos e mantém a
estrutura): `tools\reiniciar_dados.cmd`.

## 2. Compilar

**IDE:** abra `src\SIG2000.dproj` e compile em Win32 (Debug ou Release). O
executável sai em `bin\SIG2000.exe`. Os testes estão em
`testes\SIG2000Testes.dproj` e saem em `bin\SIG2000Testes.exe`.

**Linha de comando (MSBuild):**

```bat
call "C:\Program Files (x86)\Embarcadero\Studio\23.0\bin\rsvars.bat"
msbuild src\SIG2000.dproj /t:Build /p:Config=Debug /p:Platform=Win32
msbuild testes\SIG2000Testes.dproj /t:Build /p:Config=Debug /p:Platform=Win32
```

## 3. Configurar a conexão e o portal

Copie `config\SIG2000.ini.exemplo` para `bin\SIG2000.ini` e preencha as senhas.
Também dá para fazer tudo pela própria aplicação, no botão **Configuração...**,
que grava o mesmo arquivo e tem o botão **Testar conexão**.

| Seção | Chave | Uso |
|---|---|---|
| `[Banco]` | `Servidor`, `Porta` | `localhost` e `3050`. `Servidor` vazio = conexão local, sem TCP/IP |
| | `Arquivo` | Caminho do `.FDB` ou alias. Caminho relativo = relativo ao executável (padrão `..\banco\SIG2000.FDB`) |
| | `Usuario`, `Senha` | Usuário do Firebird |
| | `BibliotecaCliente` | `fbclient.dll` de 32 bits. Vazio = procura ao lado do executável, na pasta de sistema e nas instalações do Firebird 5/4/3 (em Windows 64 bits, na pasta `WOW64`) |
| `[Portal]` | `UrlBase`, `Usuario`, `Senha` | `https://dummyjson.com`, `emilys` e a senha de demonstração do [DESAFIO.md](DESAFIO.md) |
| | `TempoLimiteMs` | Tempo limite de cada chamada HTTP |
| `[Simulacao]` | `Ativo` e demais | Portal simulado dos cenários CA08 a CA14 (editado pela tela **Simulador...**) |

**Senhas e tokens.** A senha do portal fica só no `bin\SIG2000.ini` local,
fora do Git. O `accessToken` e o `refreshToken` ficam só na memória do
processo: não são gravados no INI, no banco nem nas mensagens do histórico. Um
teste automatizado confere isso (`SenhaETokensNaoAparecemNoRegistro`).

## 4. Roteiro da demonstração pela interface (CA01 a CA07)

Parta da carga inicial (`tools\criar_banco.cmd` ou `tools\reiniciar_dados.cmd`)
e use o portal real (`[Simulacao] Ativo=0`; o rótulo do portal no topo fica
verde: “Portal: https://dummyjson.com (usuário emilys)”). Abra `bin\SIG2000.exe`.

| CA | O que fazer | O que conferir |
|---|---|---|
| CA01 | Aba **Importação e histórico**: em **Número do pedido no portal** digite `1` e clique em **Importar pedido**. | Resultado `ESTOQUE_INSUFICIENTE`: “Produto 501 (portal 162, Vestido azul): solicitado 4, disponível 3”. As abas **Pedidos** e **Estoque** continuam sem venda e sem reserva. |
| CA02 | Aba **Estoque**: pesquise `501`, selecione e clique em **Entrada...**. Quantidade `2`, motivo `Reposição para o pedido 1`, **Registrar**. | Físico 5, disponível 5. Em **Movimentos de estoque**, a entrada com o motivo e o físico anterior 3 e posterior 5. |
| CA03 | Volte ao **Histórico de tentativas**, selecione a tentativa do CA01 e clique em **Tentar novamente**. | Nova tentativa `IMPORTADO`, com a coluna **Origem** apontando para a do CA01, que continua `ESTOQUE_INSUFICIENTE`. No **Estoque**, o 501 fica com físico 5, reservado 4 e disponível 1; os 502, 503 e 504 com 3, 3 e 2 reservados. |
| CA04 | Selecione a tentativa importada e clique em **Ver pedido** (ou use a aba **Pedidos**). | Cliente 1001 (portal 1), quatro itens numerados de 1 a 4 com quantidade, preço unitário e valor líquido da resposta, e total R$ 11.510,81 = soma dos valores líquidos. |
| CA05 | Importe o número `1` de novo. | `JA_IMPORTADO`, identificando a venda existente. Continua uma única venda, com os mesmos itens e reservas. |
| CA06 | **Estoque**, produto 501: **Saída...** de `2` (com motivo) e depois **Saída...** de `1`. | A primeira é recusada: “solicitado 2, disponível 1”. A segunda é efetivada: físico 4, reservado 4, disponível 0. Só uma saída nos movimentos. |
| CA07 | Feche e abra a aplicação. | Pedido, saldos, dois movimentos (entrada e saída) e três tentativas continuam consultáveis. |

## 5. Falhas e concorrência pela interface (CA08 a CA14)

Esses cenários usam o **portal simulado**: ele troca **somente** a camada
HTTP. Login, renovação da sessão, leitura do JSON, validação e gravação passam
pelo mesmo código usado com a DummyJSON. No botão **Simulador...**, escolha um
**Cenário pronto**, clique em **Aplicar** e depois em **Salvar**. A
configuração vai para o `bin\SIG2000.ini`, e o rótulo do portal no topo fica
vermelho mostrando os status simulados (“Portal SIMULADO - login 200, busca
401, …”). Para voltar ao portal real, desmarque **Simular o portal** no mesmo
diálogo.

Rode `tools\reiniciar_dados.cmd` antes de cada grupo para partir da carga
inicial. Os scripts SQL dos cenários rodam com
`tools\executar_sql.cmd <script>`, que usa por padrão o `banco\SIG2000.FDB`.
Use um número ainda não importado em cada linha: um número já importado
termina `JA_IMPORTADO` sem consultar o portal (CA05).

| CA | Preparação | O que fazer e conferir |
|---|---|---|
| CA08a | Cenário **CA08a - token expirado na busca, renovação aceita**. O carrinho é o do pedido 1, que pede 4 unidades do produto 501: na aba **Estoque**, faça uma **Entrada...** de 2 unidades no 501. | Importe `11`. A busca recebe 401, a sessão é renovada, a busca é repetida uma vez e **a mesma tentativa** termina `IMPORTADO`. |
| CA08b | Cenário **CA08b - token expirado na busca, renovação recusada**. | Importe `12`. `FALHA_AUTENTICACAO` indicando a etapa de renovação. Pedidos e saldos não mudam. |
| CA09 | Cenários **CA09a (404)** e **CA09b (503)**. | Importe `13` no primeiro e `14` no segundo. `NAO_ENCONTRADO` e `FALHA_API`, com o número consultado. |
| CA10a | Cenário **CA10a/b - produto 9999 sem cadastro**. | Importe `21`. `REJEITADO_CADASTRO`: “Pedido 21 rejeitado. Produto do portal 9999 sem cadastro…”. Nada gravado, nem para o produto 113; o 9999 continua sem cadastro. |
| CA10b | `tools\executar_sql.cmd sql\testes\CA10b_cadastrar_produto_9999.sql` | Selecione a rejeição do CA10a e clique em **Tentar novamente**: nova tentativa vinculada `IMPORTADO`, pedido com os dois itens e as reservas. A rejeição original continua no histórico. |
| CA10c | Cenário **CA10c a f - cliente 9999 sem cadastro**. | Importe `22`. `REJEITADO_CADASTRO` com o cliente do portal 9999. O botão **Cadastrar cliente...** fica disponível nessa tentativa. |
| CA10d | Na rejeição do CA10c, clique em **Cadastrar cliente...**. | O código 9999 já vem preenchido. Nome `Distribuidora de Teste`, **Gravar**. O cliente aparece na aba **Clientes** com o código interno gerado; a tentativa original continua rejeitada. |
| CA10e | Aba **Clientes**, **Novo cliente...**, código 9999 e outro nome. | A tela avisa que o código do portal já está em uso. Continua um único cliente 9999, “Distribuidora de Teste”. |
| CA10f | Selecione a rejeição do CA10c e clique em **Tentar novamente**. | `IMPORTADO`, com **Origem** = tentativa do CA10c. O pedido aponta para o código interno do cliente do CA10d. Uma unidade do produto 502 reservada. |
| CA11 | Cenário **CA11 - falha de gravação no item 2** e `tools\executar_sql.cmd sql\testes\CA11_ativar_falha_item2.sql` | Importe `23`. `FALHA_GRAVACAO` informando a operação (“ao gravar o item 2 (produto 503)”). Nenhum cabeçalho, item ou reserva; a tentativa continua consultável. Desfaça com `sql\testes\CA11_desativar_falha_item2.sql`. |

### CA12 a CA14: duas instâncias

O cenário **CA12 a CA14 - concorrência** devolve quatro unidades do produto 162
(interno 501) para qualquer número e **segura a transação da venda aberta por
8 s antes do commit**, já com as linhas de estoque travadas. Isso abre uma
janela para agir na segunda instância. O tempo fica no campo
**Pausa com a venda aberta, antes do commit (ms)**.

1. Aplique e salve o cenário de concorrência. Abra **duas** vezes o
   `bin\SIG2000.exe` (A e B), que leem o mesmo INI.
2. Antes de cada linha da tabela, rode `tools\reiniciar_dados.cmd` e, na aba
   **Estoque**, faça uma **Entrada...** no produto 501: 2 unidades no CA12 e no
   CA14 (físico 5, disponível 5) e 5 unidades no CA13 (físico 8, saldo para
   duas cópias da venda). As telas recarregam ao trocar de aba.

| CA | Instância A | Instância B (durante os 8 s de A) | Resultado |
|---|---|---|---|
| CA12 | Importe `31`. | Importe `32`. B fica esperando a trava de A. | A: `IMPORTADO`. B: `ESTOQUE_INSUFICIENTE`, solicitado 4, disponível 1. Produto 501 com 4 reservados e 1 disponível. |
| CA13 | Importe `41`. | Importe `41`. | Uma tentativa `IMPORTADO` e outra `JA_IMPORTADO` para o mesmo pedido. Uma única venda e uma única reserva de 4 (físico 8, disponível 4). |
| CA14 | Em B, **antes**, abra **Saída...** do 501: a tela mostra disponível 5. Em A, importe `51`. | Com a tela ainda aberta, informe 2 e um motivo e clique em **Registrar** (durante ou depois dos 8 s). | A saída é recusada com o disponível atual (“solicitado 2, disponível 1”). A reserva de 4 é preservada e nenhuma saída é gravada. |

## 6. Testes automatizados (DUnitX)

```bat
copy testes\SIG2000Testes.ini.exemplo bin\SIG2000Testes.ini
bin\SIG2000Testes.exe
```

- Os testes usam um banco **exclusivo**, por padrão `banco\SIG2000_TESTES.FDB`,
  e o criam na primeira execução com os mesmos scripts de `sql\`. Antes de cada
  caso os dados voltam à carga inicial. Por segurança, eles se recusam a rodar
  sobre um arquivo chamado `SIG2000.FDB`.
- A senha do banco vem do `bin\SIG2000Testes.ini` ou da variável
  `ISC_PASSWORD` (se nenhum dos dois existir, `masterkey`).
- O portal é sempre o simulado, atrás do cliente real do protocolo: os testes
  não acessam a internet.
- Opções: `--exit:Pause` espera um Enter no fim e `--xmlfile:resultado.xml`
  gera o relatório NUnit. Código de saída 0 = tudo passou.

Resultado atual: **56 testes, 56 aprovados**.

| Fixture | Casos |
|---|---|
| `TTestesAceite` | CA01 a CA07 em sequência, como no roteiro da interface |
| `TTestesFalhas` | CA08a, CA08b, nova recusa após renovar, login recusado, CA09a (404), CA09b (503 e depois Tentar novamente), sem resposta, resposta inválida, CA10a a CA10f, CA11 (com o mesmo script `CA11_ativar_falha_item2.sql`) e validações de entrada |
| `TTestesConcorrencia` | CA12, CA13 e CA14 com **duas conexões independentes** (duas instâncias). Cada caso tem duas versões: uma em que B age enquanto A segura a transação aberta, e outra com as duas iniciadas ao mesmo tempo |
| `TTestesCarrinho`, `TTestesConversao`, `TTestesMensagens`, `TTestesProtocoloPortal` | Leitura do JSON, valores com duas casas, mensagens ao usuário e o protocolo login → 401 → renovação → uma repetição, sem banco |

Nos testes de concorrência, o registro de cada caso mostra quanto tempo B
esperou pela trava de A (cerca de 1,5 s, a pausa usada nos testes) e quantas
vezes a unidade de trabalho foi repetida.

## 7. Como a solução protege os dados

### Saldo sob concorrência

- Toda gravação passa por `TBanco.Executar` (`src\Infra\Sig.Banco.pas`): uma
  transação **READ COMMITTED** com espera (`wait`, `lock_timeout=10`).
- Antes de validar o saldo, a importação trava as linhas de `ESTOQUE` dos
  produtos do pedido com `SELECT ... WITH LOCK`, **em ordem crescente de
  produto**. A ordem fixa evita deadlock entre pedidos com os mesmos produtos.
  A validação soma as linhas repetidas de um mesmo produto e confere o
  disponível de **todos** os itens antes de gravar qualquer coisa.
- Quem chega depois espera a trava. Quando a outra transação termina, o
  Firebird devolve conflito de atualização. O `Executar` desfaz tudo e
  **repete a unidade de trabalho inteira** (até 8 vezes, com espera curta e
  crescente), relendo do zero o “já importado”, os cadastros e os saldos. A
  decisão é sempre tomada sobre o estado confirmado mais recente: no CA12, a
  segunda venda enxerga as 4 unidades já reservadas e é recusada.
- A saída de estoque segue a mesma regra: trava a linha, confere o disponível
  **no momento da gravação** (não o que a tela mostrava) e grava o ajuste e o
  movimento na mesma transação. Por isso o CA14 recusa a saída.
- O `CHECK (QTD_RESERVADA >= 0 AND QTD_FISICA >= QTD_RESERVADA)` da estrutura
  é a última barreira: mesmo um erro de programação não deixa a reserva passar
  do físico.

### Pedido duplicado

- `PEDIDO.COD_PORTAL` é `UNIQUE` na estrutura fornecida.
- A tentativa verifica o “já importado” no início (sem chamar o portal) e de
  novo **dentro** da transação da venda, depois de travar o estoque.
- Se duas instâncias passam juntas pela verificação (CA13), a segunda espera a
  trava de estoque da primeira ou bate na chave única. O `Executar` trata as
  duas coisas como conflito de concorrência e repete; na repetição a venda já
  existe e a tentativa termina `JA_IMPORTADO`, identificando o pedido
  existente, sem tocar nas reservas.

### Histórico preservado após rollback

- A tentativa é gravada como `EM_ANDAMENTO` e confirmada numa **transação
  própria, antes** de consultar o portal.
- Cabeçalho, itens, reservas e o encerramento `IMPORTADO` vão numa única
  transação. Qualquer erro desfaz a venda inteira, e a tentativa é encerrada
  como `FALHA_GRAVACAO` (com a operação que falhou) **noutra transação**. O
  rollback da venda nunca apaga a tentativa (CA11).
- **Tentar novamente** cria uma tentativa nova com `TENTATIVA_ORIGEM_ID`
  apontando para a original, cujo resultado e mensagem não são alterados.
