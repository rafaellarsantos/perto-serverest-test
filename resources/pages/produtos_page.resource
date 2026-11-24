language: pt-br

*** Configurações ***
Documentação        Ações da página de produtos (vitrine da Serverest Store).
Biblioteca          SeleniumLibrary
Biblioteca          String
Recurso             ../page_objects/produtos_page_objects.resource


*** Palavras-Chave ***
Adicionar produto à lista de compras
    [Documentação]    Clica em "Adicionar a lista" no card do produto informado.
    [Arguments]       ${nome_produto}

    ${botao}=    Replace String    ${ADICIONAR_LISTA_BUTTON}    {NOME}    ${nome_produto}

    Wait Until Element Is Visible    ${botao}    timeout=10s
    ...    error=O produto "${nome_produto}" não foi exibido na vitrine.
    Click Button    ${botao}
