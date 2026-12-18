*** Settings ***
Documentation     Checkout - Sauce Demo (https://www.saucedemo.com)
...               Reproduz o bug encontrado em teste exploratório com o usuário problem_user:
...               ao digitar no campo "Last Name", o valor substitui o "First Name"
...               e o "Last Name" fica vazio.
Library           SeleniumLibrary
Test Teardown     Close Browser

*** Variables ***
${WEB}              https://www.saucedemo.com
${BROWSER}          chrome
${USUARIO}          problem_user
${SENHA}            secret_sauce
${FIRST_NAME}       teste
${LAST_NAME}        testeteste
# Desativa o popup nativo do Chrome "senha encontrada em vazamento" (secret_sauce),
# que fica sobre a página e faz os cliques seguintes serem ignorados.
# --no-sandbox / --disable-dev-shm-usage / --window-size: necessários no container da pipeline.
${CHROME_OPTIONS}   add_argument("--incognito");add_argument("--no-sandbox");add_argument("--disable-dev-shm-usage");add_argument("--window-size=1920,1080");add_experimental_option("prefs", {"credentials_enable_service": False, "profile.password_manager_enabled": False, "profile.password_manager_leak_detection": False})

*** Test Cases ***
Validar input do campo "Last Name" no checkout
    [Documentation]    Esperado: cada campo mantém o próprio valor digitado.
    ...                Com o problem_user o teste FALHA enquanto o bug existir.
    [Tags]    checkout    bug    problem_user
    Dado que estou logado com o usuario "${USUARIO}"
    E adicionei um produto ao carrinho
    E acessei o checkout a partir do carrinho
    Quando preencho o campo "First Name" com "${FIRST_NAME}"
    E preencho o campo "Last Name" com "${LAST_NAME}"
    Então o campo "First Name" deve conter "${FIRST_NAME}"
    E o campo "Last Name" deve conter "${LAST_NAME}"

*** Keywords ***
Dado que estou logado com o usuario "${usuario}"
    Open Browser    ${WEB}    ${BROWSER}    options=${CHROME_OPTIONS}
    Maximize Browser Window
    Input Text        id:user-name    ${usuario}
    Input Password    id:password     ${SENHA}
    Click Button      id:login-button
    Wait Until Element Is Visible    css:.inventory_list

E adicionei um produto ao carrinho
    Click Button    id:add-to-cart-sauce-labs-backpack
    Element Text Should Be    css:.shopping_cart_badge    1

E acessei o checkout a partir do carrinho
    Click Element    css:.shopping_cart_link
    Wait Until Element Is Visible    id:checkout
    Click Button     id:checkout
    Wait Until Element Is Visible    id:first-name

Quando preencho o campo "First Name" com "${valor}"
    Click Element    id:first-name
    Input Text       id:first-name    ${valor}

E preencho o campo "Last Name" com "${valor}"
    Click Element    id:last-name
    Input Text       id:last-name    ${valor}

Então o campo "First Name" deve conter "${valor}"
    # Continua em caso de falha para que a validação do "Last Name" também seja reportada.
    Run Keyword And Continue On Failure
    ...    Textfield Value Should Be    id:first-name    ${valor}
    ...    message=Campo "First Name" foi alterado ao digitar no "Last Name" (esperado "${valor}").

E o campo "Last Name" deve conter "${valor}"
    Textfield Value Should Be    id:last-name    ${valor}
    ...    message=Campo "Last Name" não recebeu o valor digitado (esperado "${valor}").
