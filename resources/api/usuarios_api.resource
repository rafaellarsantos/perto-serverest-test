language: pt-br

*** Configurações ***
Documentação        Chamadas à API de usuários do ServeRest (massa de dados).
Biblioteca          RequestsLibrary
Recurso             ../configs/qa.resource


*** Palavras-Chave ***
Buscar usuário válido via API
    [Documentação]    Retorna um usuário não administrador cujo login na API é aceito.
    ...               Usuário administrador é ignorado porque o front o leva a outra home.

    ${resposta}=    GET    ${API_URL}/usuarios
    ...    params=administrador=false
    ...    expected_status=200

    FOR    ${usuario}    IN    @{resposta.json()}[usuarios]
        ${login}=    POST    ${API_URL}/login
        ...    json=${{ {"email": $usuario["email"], "password": $usuario["password"]} }}
        ...    expected_status=any
        IF    ${login.status_code} == 200    RETURN    ${usuario}
    END

    Fail    Nenhum usuário não administrador com login válido foi encontrado na API.
