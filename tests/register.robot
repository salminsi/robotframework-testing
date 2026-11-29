*** Settings ***

Documentation           Rekisteröitymisen testit
Library                 Browser
Resource                ../resources/common.resource
Variables               ../env.py

Suite Setup             New Browser    chromium    headless=True
Suite Teardown          Close Browser


*** Variables ***

${BASE_URL}             https://authentication-6o1.pages.dev/
${SIGNUP_URL}           https://authentication-6o1.pages.dev/signUp

${NAME_FIELD}           role=textbox[name="Full name"i]
${EMAIL_FIELD}          role=textbox[name="Email"i]
${PASSWORD_FIELD}       role=textbox[name="Password"i]

${SIGNUP_BUTTON}        role=button[name="Sign up"s]
${SIGN_IN}              role=button[name="Sign in"s]

${NAME}                 Jaska Jokunen
${EMAIL}                jokunen@email.com
${PASSWORD}             123hgf654rRy!

${INVALID_EMAIL}        nononono.com


*** Test Cases ***

Rekisteröitymiseen pääsee suoraan url-osoitteella
    [Documentation]             Rekisteröitymiseen tulee päästä suoraan /signUp -osoitteesta.
    New Page                    ${SIGNUP_URL}
    Get Url         contains    /signUp
    Wait For Elements State     ${SIGNUP_BUTTON}    visible

Rekisteröitymiseen pääsee etusivun linkistä
    [Documentation]             Rekisteröitymiseen tulee päästä etusivun "Sign up" -linkistä.
    New Page                    ${BASE_URL}
    Click                       role=link[name="Sign up"s]
    Get Url         contains    /signUp
    Wait For Elements State     ${SIGNUP_BUTTON}    visible

Nimi on pakollinen
    [Documentation]             Nimi täytyy antaa rekisteröityessä.
    Rekisteröidy                ${EMPTY}    ${EMAIL}    ${PASSWORD}
    Wait For Elements State     text=Name is required.    visible

Sähköposti on pakollinen
    [Documentation]             Sähköposti täytyy antaa rekisteröityessä.
    Rekisteröidy                ${NAME}     ${EMPTY}    ${PASSWORD}
    Wait For Elements State     text=Please enter a valid email address.    visible

Salasana on pakollinen
    [Documentation]             Salasana täytyy antaa rekisteröityessä.
    Rekisteröidy                ${NAME}    ${EMAIL}     ${EMPTY}
    Wait For Elements State     text=Password must be at least 6 characters long.    visible

Virheellinen sähköpostin muoto
    [Documentation]             Sähköposti täytyy antaa oikeassa muodossa.
    Rekisteröidy                ${NAME}    ${INVALID_EMAIL}    ${PASSWORD}
    Wait For Elements State     text=Please enter a valid email address.    visible

Liian lyhyt salasana
    [Documentation]             Salasana täytyy antaa riittävän pitkänä.
    Rekisteröidy                ${NAME}    ${EMAIL}    sala
    Wait For Elements State     text=Password must be at least 6 characters long.    visible

Virheelliset tiedot
    [Documentation]             Virheellisistä tiedoista tulee näyttää virheilmoitus.
    Rekisteröidy                -        j        s
    Wait For Elements State     text=Please enter a valid email address.    visible
    Wait For Elements State     text=Password must be at least 6 characters long.    visible

Sähköposti on jo käytössä
    [Documentation]             Rekisteröitymisyritys jo rekisteröidyllä sähköpostilla näyttää virheilmoituksen.
    New Page                    ${SIGNUP_URL}
    Fill Text                   ${NAME_FIELD}        Jane Doe
    Fill Secret                 ${EMAIL_FIELD}       ${JANE_USERNAME}
    Fill Secret                 ${PASSWORD_FIELD}    ${JANE_PASSWORD}
    Click                       ${SIGNUP_BUTTON}
    Wait For Elements State     text=Email is already in use    visible

Rekisteröityminen ja kirjautuminen uudella tilillä
    [Documentation]             Rekisteröitymisessä luotua tiliä voi käyttää kirjautumiseen heti.
    Rekisteröidy                Risto Reipas    risto@ririri.com    fghpokZofth42!
    Wait For Elements State     text=Account created successfully    visible
    Get Url            ==       ${BASE_URL}

    Fill Text                   input[type="email"]       risto@ririri.com
    Fill Text                   input[type="password"]    fghpokZofth42!
    Click                       ${SIGN_IN}
    Wait For Elements State     text=Welcome Risto Reipas!    visible
    Get Url        contains     dashboard


*** Keywords ***

Rekisteröidy
    [Arguments]     ${name}    ${email}    ${password}
    New Page        ${SIGNUP_URL}
    Fill Text       ${NAME_FIELD}        ${name}
    Fill Text       ${EMAIL_FIELD}       ${email}
    Fill Text       ${PASSWORD_FIELD}    ${password}
    Click           ${SIGNUP_BUTTON}
