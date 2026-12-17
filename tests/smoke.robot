*** Settings ***
Library    RequestsLibrary
Library    SeleniumLibrary

*** Variables ***
${API}    https://serverest.dev
${WEB}    https://www.saucedemo.com

*** Test Cases ***
API - Listar usuarios retorna 200
    ${resp}=    GET    ${API}/usuarios    expected_status=200
    Log    ${resp.json()}

Web - Login com standard_user
    Open Browser    ${WEB}    chrome
    Input Text    id:user-name    standard_user
    Input Password    id:password    secret_sauce
    Click Button    id:login-button
    Wait Until Page Contains    Products
    [Teardown]    Close Browser