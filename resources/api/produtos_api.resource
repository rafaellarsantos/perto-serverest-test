language: pt-br

*** Configurações ***
Documentação        Chamadas à API de produtos do ServeRest (massa de dados).
Biblioteca          RequestsLibrary
Recurso             ../configs/qa.resource


*** Palavras-Chave ***
Buscar produto válido via API
    [Documentação]    Retorna um produto com estoque, nome sem aspas e sem outro produto de mesmo nome,
    ...               para que o card dele seja localizado sem ambiguidade na tela.

    ${resposta}=    GET    ${API_URL}/produtos    expected_status=200
    ${produtos}=    Set Variable    ${resposta.json()}[produtos]
    ${nomes}=       Evaluate    [p["nome"] for p in $produtos]

    FOR    ${produto}    IN    @{produtos}
        ${nome}=      Set Variable    ${produto}[nome]
        ${unico}=     Evaluate    $nomes.count($nome) == 1
        ${simples}=   Evaluate    "'" not in $nome and '"' not in $nome and $nome == $nome.strip()
        IF    ${produto}[quantidade] > 0 and ${unico} and ${simples}
            RETURN    ${produto}
        END
    END

    Fail    Nenhum produto com estoque e nome único foi encontrado na API.
