*** Settings ***
Library         RequestsLibrary
Library         Collections
Library         FakerLibrary    locale=pt_BR
Resource        qa.resource
Resource        dados.resource


*** Keywords ***
Abrir sessão na API
    Create Session      serverest       ${API_URL}      verify=${True}

Criar usuário com credenciais
    [Arguments]     ${administrador}=true
    ${usuario}=     Gerar usuário
    Set To Dictionary       ${usuario}      administrador=${administrador}
    POST On Session     serverest       /usuarios       json=${usuario}     expected_status=201
    ${login}=       Create Dictionary
    ...     email=${usuario}[email]
    ...     password=${usuario}[password]
    ${resp_login}=      POST On Session     serverest       /login      json=${login}       expected_status=200
    ${headers}=     Create Dictionary       Authorization=${resp_login.json()}[authorization]
    RETURN      ${usuario}      ${headers}

Criar Administrador
    ${usuario}      ${headers}=     Criar usuário com credenciais       true
    RETURN      ${usuario}      ${headers}

Criar administrador e obter token
    ${usuario}      ${headers}=     Criar usuário com credenciais       true
    RETURN      ${headers}

Buscar usuário válido
    ${resp}=    GET On Session
    ...    serverest
    ...    /usuarios
    ...    expected_status=200

    ${usuarios}=    Set Variable    ${resp.json()}[usuarios]
    ${candidatos}=    Create List

    FOR    ${usuario}    IN    @{usuarios}
        IF    '${usuario}[administrador]' == 'false'
            Append To List    ${candidatos}    ${usuario}
        END
    END

    ${quantidade}=    Get Length    ${candidatos}
    Should Be True    ${quantidade} > 0
    ...    msg=Nenhum usuário não administrador foi encontrado

    ${usuario}=    FakerLibrary.Random Element    ${candidatos}

    ${credenciais}=    Create Dictionary
    ...    email=${usuario}[email]
    ...    password=${usuario}[password]

    ${login}=    POST On Session
    ...    serverest
    ...    /login
    ...    json=${credenciais}
    ...    expected_status=any

    Should Be Equal As Integers    ${login.status_code}    200
    ...    msg=O usuário sorteado não conseguiu realizar login
    RETURN    ${usuario}


Buscar produto válido
    ${resp}=    GET On Session
    ...    serverest
    ...    /produtos
    ...    expected_status=200

    ${produtos}=    Set Variable    ${resp.json()}[produtos]
    ${disponiveis}=    Create List

    FOR    ${produto}    IN    @{produtos}
        IF    ${produto}[quantidade] > 0
            Append To List    ${disponiveis}    ${produto}
        END
    END

    ${quantidade}=    Get Length    ${disponiveis}
    Should Be True    ${quantidade} > 0
    ...    msg=Nenhum produto disponível foi encontrado

    ${produto}=    FakerLibrary.Random Element    ${disponiveis}
    RETURN    ${produto}


Validar produto no carrinho via API
    [Arguments]    ${id_usuario}    ${id_produto}

    ${resp}=    GET On Session
    ...    serverest
    ...    /carrinhos
    ...    expected_status=200

    ${carrinhos}=    Set Variable    ${resp.json()}[carrinhos]

    FOR    ${carrinho}    IN    @{carrinhos}
        IF    '${carrinho}[idUsuario]' == '${id_usuario}'
            ${produtos}=    Set Variable    ${carrinho}[produtos]

            FOR    ${item}    IN    @{produtos}
                IF    '${item}[idProduto]' == '${id_produto}'
                    Should Be True    ${item}[quantidade] > 0
                    RETURN
                END
            END
        END
    END

    Fail    O produto ${id_produto} não foi encontrado no carrinho do usuário ${id_usuario}


Excluir E Confirmar Exclusão
    [Arguments]     ${id}       ${headers}
    DELETE On Session       serverest       /produtos/${id}     headers=${headers}      expected_status=200
    ${resp}=    GET On Session      serverest       /produtos/${id}        expected_status=400
    Should Be Equal     ${resp.json()}[message]     Produto não encontrado

