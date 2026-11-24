# Exercício 1: Arquitetura do teste "Adicionar produto ao carrinho"

## 1. Diagnóstico do código atual

| # | Achado | Onde | Impacto |
|---|--------|------|---------|
| 1 | Só o login está em camadas (`login_sucesso_test` → `login_steps` → `login_page` → `login_page_objects`). Cadastro e login negativo não usam camadas. | `tests/web/*` | Duplicação de keywords e seletores |
| 2 | Seletores direto no teste (`id: nome`, `tag: button`, `link: Cadastre-se`, `xpath: //button[...]`) | `cadastrar_test`, `cadastrar_aleatorio_test`, `cadastro_usuario`, `login_insucesso_test`, `login_datapool_test` | Viola "nenhum seletor fora de `resources/pages`" |
| 3 | Seletor `xpath: //button[text() = 'Logout']` dentro de um step | `login_steps.resource` | Seletor fora da camada de páginas |
| 4 | Keywords de step com nome da página errada: `que a tela de login carregou` chama `Esperar a tela de cadastro carregar`; login usa `Submeter o formulário de cadastro` | `login_steps`, `home_page` | Nome engana quem lê |
| 5 | Keyword de página chamada de "Ações da página de Login" em `home_page` | `home_page.resource` | Documentação errada |
| 6 | Arquivos vazios: `cadastrar_steps`, `cadastro_page`, `cadastro_page_objects` | `resources/` | Estrutura pela metade |
| 7 | Keywords de step copiadas em vários testes (`que acessei o sistema ServeRest`, `acessei a página de cadastro`, `submeto os dados`) | `tests/web/*` | Mudança de tela exige editar vários arquivos |
| 8 | Credenciais fixas no teste | `login_sucesso_test` | Sem separação dados/lógica |
| 9 | `Open Browser` repetido em cada suíte | `tests/web/*` | Sem keyword de setup central |
| 10 | `login_datapool_test` aponta `../data/` e `../resources/` a partir de `tests/web/`; os caminhos corretos seriam `../../` | `login_datapool_test.robot` | Suíte provavelmente não roda |
| 11 | `qa.resource` fica em `configs/` e concentra só URL/browser | `resources/configs` | OK, mantido |

## 2. Cenário em Gherkin

```gherkin
Funcionalidade: Carrinho (Lista de Compras)

  Cenário: Adicionar produto ao carrinho
    Dado que estou autenticado na Serverest Store
    Quando adiciono o produto "Logitech MX Vertical" à lista de compras
    Então devo estar na página da lista de compras
    E devo ver o produto "Logitech MX Vertical" na lista de compras com quantidade 1
```

## 3. Ações, camada, keyword e arquivo

| # | Ação (em ordem) | Camada | Keyword | Arquivo |
|---|-----------------|--------|---------|---------|
| 1 | Abrir o navegador na URL | Teste (setup) | `Open Browser` | `tests/e2e/carrinho_test.robot` |
| 2 | Orquestrar o login | Step | `que estou autenticado na Serverest Store` | `resources/steps/carrinho_steps.resource` |
| 3 | Esperar a tela de login | Step (reuso) | `que a tela de login do sistema carregou` | `resources/steps/login_steps.resource` |
| 4 | Preencher e-mail e senha | Step (reuso) → Page | `preencho corretamente meus dados de login` → `Preencher campo de e-mail`, `Preencher campo de senha` | `login_steps.resource` → `resources/pages/login_page.resource` |
| 5 | Clicar em Entrar | Step (reuso) → Page | `submeto o formulário para entrar` → `Submeter o formulário de cadastro` | `login_steps.resource` → `login_page.resource` |
| 6 | Confirmar a vitrine | Step (reuso) | `devo visualizar a Serverest Store` | `login_steps.resource` |
| 7 | Adicionar o produto | Step → Page | `adiciono o produto à lista de compras` → `Adicionar produto à lista de compras` | `carrinho_steps.resource` → `resources/pages/produtos_page.resource` |
| 8 | Esperar a Lista de Compras | Step → Page | `devo estar na página da lista de compras` → `Esperar a lista de compras carregar` | `carrinho_steps.resource` → `resources/pages/carrinho_page.resource` |
| 9 | Validar o produto na lista | Step → Page | `devo ver o produto na lista de compras com quantidade` → `Validar que o produto está na lista de compras` | `carrinho_steps.resource` → `carrinho_page.resource` |
| 10 | Validar a quantidade | Step → Page | mesmo step → `Validar a quantidade do produto na lista de compras` | `carrinho_steps.resource` → `carrinho_page.resource` |
| 11 | Fechar o navegador | Teste (teardown) | `Close Browser` | `tests/e2e/carrinho_test.robot` |

Seletores (page objects), a preencher no Exercício 2:

| Arquivo | Variáveis previstas |
|---------|---------------------|
| `resources/page_objects/produtos_page_objects.resource` | `${PRODUTO_CARD}`, `${ADICIONAR_LISTA_BUTTON}` |
| `resources/page_objects/carrinho_page_objects.resource` | `${LISTA_TITULO}`, `${LISTA_ITEM_NOME}`, `${LISTA_ITEM_QUANTIDADE}` |

## 4. Fluxo entre camadas

```
tests/e2e/carrinho_test.robot        (só Gherkin, sem seletor)
  └─ resources/steps/carrinho_steps.resource     (compõe ações; sem seletor)
       ├─ resources/steps/login_steps.resource   (reuso)
       ├─ resources/pages/produtos_page.resource ──> page_objects/produtos_page_objects.resource
       └─ resources/pages/carrinho_page.resource ──> page_objects/carrinho_page_objects.resource
```

## 5. Checklist da revisão

- [x] Teste só tem Gherkin e variáveis; sem seletor.
- [x] Steps só chamam pages ou outros steps; sem seletor.
- [x] Cada page importa só o seu page object.
- [x] Todas as keywords novas de page têm corpo `Fail    Implementar no Exercício 2`.
- [x] `robot --dryrun tests/e2e/carrinho_test.robot` passa.
- [ ] Exercício 2: implementar as keywords e os seletores, confirmar o nome do produto no ambiente, rodar a suíte web.
- [ ] Exercício 2: corrigir os itens 2 a 5 e 10 do diagnóstico para chegar a "nenhum seletor fora de `resources/pages`".
