IDENTIFICATION DIVISION.
PROGRAM-ID. DBREGISTER-MAIN.

DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-LOGIN-DIG            PIC X(20) VALUE SPACES.
01  WS-SENHA-DIG            PIC X(20) VALUE SPACES.
01  WS-AUTH-STATUS          PIC 9(01) VALUE 0.
01  WS-TENTATIVAS           PIC 9(01) VALUE 0.

01  WS-OPCAO                PIC X(01) VALUE SPACES.
01  WS-EXECUTANDO           PIC X(01) VALUE "S".
01  WS-PAUSA                PIC X(01) VALUE SPACES.

*> Parametros para chamada do modulo de estoque
01  WS-ACAO                 PIC X(10) VALUE SPACES.
01  WS-DUMMY-ITENS          PIC 9(07) VALUE 0.
01  WS-DUMMY-UNID           PIC 9(09) VALUE 0.
01  WS-DUMMY-FIN            PIC 9(11)V99 VALUE 0.

PROCEDURE DIVISION.
INICIO-SISTEMA.
    PERFORM FLUXO-LOGIN

    IF WS-AUTH-STATUS NOT = 1
        STOP RUN
    END-IF

    PERFORM FLUXO-MENU-PRINCIPAL
    DISPLAY " " AT LINE 01 COL 01 BLANK SCREEN BACKGROUND-COLOR 0
    STOP RUN.

*> =====================================================================
*> TELA DE LOGIN
*> =====================================================================
FLUXO-LOGIN.
    MOVE 0 TO WS-AUTH-STATUS WS-TENTATIVAS

    PERFORM UNTIL WS-AUTH-STATUS = 1 OR WS-TENTATIVAS >= 3
        DISPLAY " " AT LINE 01 COL 01 BLANK SCREEN BACKGROUND-COLOR 0

        DISPLAY "+============================================================================+"
            AT LINE 02 COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0 HIGHLIGHT
        DISPLAY "|                                DBRegister                                  |"
            AT LINE 03 COL 02 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0 HIGHLIGHT
        DISPLAY "|                 Desenvolvido por David Ben - DBLS Enterprise               |"
            AT LINE 04 COL 02 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0
        DISPLAY "+============================================================================+"
            AT LINE 05 COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0 HIGHLIGHT

        DISPLAY "+----------------------------------------------+"
            AT LINE 08 COL 17 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0
        DISPLAY "|  AUTENTICACAO RESTRITA                       |"
            AT LINE 09 COL 17 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0 HIGHLIGHT
        DISPLAY "+----------------------------------------------+"
            AT LINE 10 COL 17 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0
        DISPLAY "|  [login] :                                   |"
            AT LINE 11 COL 17 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0
        DISPLAY "|  [senha] :                                   |"
            AT LINE 13 COL 17 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0
        DISPLAY "+----------------------------------------------+"
            AT LINE 15 COL 17 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0

        DISPLAY "versao: 0.1.5 -> testes iniciais"
            AT LINE 22 COL 03 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0

        MOVE SPACES TO WS-LOGIN-DIG WS-SENHA-DIG

        ACCEPT WS-LOGIN-DIG
            AT LINE 11 COL 30 WITH FOREGROUND-COLOR 7 BACKGROUND-COLOR 0
        ACCEPT WS-SENHA-DIG
            AT LINE 13 COL 30 WITH FOREGROUND-COLOR 7 BACKGROUND-COLOR 0 SECURE

        CALL "AUTH-MOD" USING WS-LOGIN-DIG WS-SENHA-DIG WS-AUTH-STATUS

        EVALUATE WS-AUTH-STATUS
            WHEN 1
                CONTINUE
            WHEN 2
                DISPLAY "ERRO CRITICO: Arquivo data/auth.cfg nao encontrado."
                    AT LINE 17 COL 17 WITH FOREGROUND-COLOR 4 BACKGROUND-COLOR 0 HIGHLIGHT
                ACCEPT WS-PAUSA AT LINE 18 COL 17 WITH FOREGROUND-COLOR 7 BACKGROUND-COLOR 0
                MOVE 3 TO WS-TENTATIVAS
            WHEN OTHER
                ADD 1 TO WS-TENTATIVAS
                DISPLAY "ACESSO NEGADO: Login ou senha incorretos. [ENTER]"
                    AT LINE 17 COL 17 WITH FOREGROUND-COLOR 4 BACKGROUND-COLOR 0 HIGHLIGHT
                ACCEPT WS-PAUSA AT LINE 17 COL 67 WITH FOREGROUND-COLOR 7 BACKGROUND-COLOR 0
        END-EVALUATE
    END-PERFORM.

*> =====================================================================
*> MENU PRINCIPAL
*> =====================================================================
FLUXO-MENU-PRINCIPAL.
    MOVE "S" TO WS-EXECUTANDO

    PERFORM UNTIL WS-EXECUTANDO = "N"
        DISPLAY " " AT LINE 01 COL 01 BLANK SCREEN BACKGROUND-COLOR 0

        DISPLAY "+============================================================================+"
            AT LINE 02 COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0 HIGHLIGHT
        DISPLAY "|                                DBRegister                                  |"
            AT LINE 03 COL 02 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0 HIGHLIGHT
        DISPLAY "|                 Desenvolvido por David Ben - DBLS Enterprise               |"
            AT LINE 04 COL 02 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0
        DISPLAY "+============================================================================+"
            AT LINE 05 COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0 HIGHLIGHT

        DISPLAY " [1] - Novo Item para o Estoque"
            AT LINE 08 COL 10 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0 HIGHLIGHT
        DISPLAY " [2] - Acessar Estoque"
            AT LINE 09 COL 10 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0 HIGHLIGHT
        DISPLAY " [3] - Atualizar Item"
            AT LINE 10 COL 10 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0 HIGHLIGHT
        DISPLAY " [4] - Deletar Item"
            AT LINE 11 COL 10 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0 HIGHLIGHT
        DISPLAY " [5] - Acessar versoes"
            AT LINE 12 COL 10 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0 HIGHLIGHT
        DISPLAY " [6] - DBTerminal (Beta: v0.5)"
            AT LINE 13 COL 10 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0 HIGHLIGHT
        DISPLAY " [0] - Sair/Encerrar"
            AT LINE 15 COL 10 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0 HIGHLIGHT

        DISPLAY "+----------------------------------------------------------------------------+"
            AT LINE 18 COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0
        DISPLAY " Selecione uma opcao [0-6]: "
            AT LINE 19 COL 04 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0
        DISPLAY "versao: 0.1.5 -> testes iniciais"
            AT LINE 22 COL 03 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0

        MOVE SPACES TO WS-OPCAO
        ACCEPT WS-OPCAO AT LINE 19 COL 32 WITH FOREGROUND-COLOR 7 BACKGROUND-COLOR 0

        EVALUATE WS-OPCAO
            WHEN "1"
                MOVE "NOVO      " TO WS-ACAO
                CALL "ESTOQUE-MOD" USING WS-ACAO WS-DUMMY-ITENS WS-DUMMY-UNID WS-DUMMY-FIN
            WHEN "2"
                MOVE "LISTAR    " TO WS-ACAO
                CALL "ESTOQUE-MOD" USING WS-ACAO WS-DUMMY-ITENS WS-DUMMY-UNID WS-DUMMY-FIN
            WHEN "3"
                MOVE "ATUALIZAR " TO WS-ACAO
                CALL "ESTOQUE-MOD" USING WS-ACAO WS-DUMMY-ITENS WS-DUMMY-UNID WS-DUMMY-FIN
            WHEN "4"
                MOVE "DELETAR   " TO WS-ACAO
                CALL "ESTOQUE-MOD" USING WS-ACAO WS-DUMMY-ITENS WS-DUMMY-UNID WS-DUMMY-FIN
            WHEN "5"
                CALL "VERSOES-MOD"
            WHEN "6"
                CALL "DBTERMINAL-MOD"
            WHEN "0"
                MOVE "N" TO WS-EXECUTANDO
            WHEN OTHER
                DISPLAY "Opcao invalida. Pressione [ENTER]..."
                    AT LINE 20 COL 04 WITH FOREGROUND-COLOR 4 BACKGROUND-COLOR 0 HIGHLIGHT
                ACCEPT WS-PAUSA AT LINE 20 COL 41 WITH FOREGROUND-COLOR 7 BACKGROUND-COLOR 0
        END-EVALUATE
    END-PERFORM.
