language: pt-br

*** Configurações ***
Documentação        Chamadas à API de carrinhos do ServeRest.
Biblioteca          RequestsLibrary
Recurso             ../configs/qa.resource


*** Palavras-Chave ***
Validar via API que o produto está no carrinho do usuário
    [Arguments]    ${id_usuario}    ${id_produto}

    ${resposta}=    GET    ${API_URL}/carrinhos
    ...    params=idUsuario=${id_usuario}
    ...    expected_status=200

    ${ids}=    Evaluate    [p["idProduto"] for c in $resposta.json()["carrinhos"] for p in c["produtos"]]

    Should Contain    ${ids}    ${id_produto}
    ...    msg=O produto ${id_produto} não está em nenhum carrinho do usuário ${id_usuario} na API.
