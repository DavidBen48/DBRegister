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
    CALL "SYSTEM" USING "printf '\033]4;0;#000000\007\003]11;\#000000\007'"
    PERFORM FLUXO-LOGIN

    IF WS-AUTH-STATUS NOT = 1
       CALL "SYSTEM" USING "printf '\033]104;0;\007\003]111;\007'"
       STOP RUN
    END-IF

    PERFORM FLUXO-MENU-PRINCIPAL
    DISPLAY " " AT LINE 01 COL 01 BLANK SCREEN BACKGROUND-COLOR 0
    CALL "SYSTEM" USING "printf '\033]104;0;\007\003]111;\007'"
    STOP RUN.

*> =====================================================================
*> TELA DE LOGIN (PADRAO MAINFRAME ISPF)
*> =====================================================================
FLUXO-LOGIN.
    MOVE 0 TO WS-AUTH-STATUS WS-TENTATIVAS

    PERFORM UNTIL WS-AUTH-STATUS = 1 OR WS-TENTATIVAS >= 3
        DISPLAY " " AT LINE 01 COL 01 BLANK SCREEN BACKGROUND-COLOR 0

        DISPLAY "+============================================================================+"
            AT LINE 01 COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0 HIGHLIGHT
        DISPLAY "|                                                                            |"
            AT LINE 02 COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0 HIGHLIGHT
        DISPLAY "|                                                                            |"
            AT LINE 03 COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0 HIGHLIGHT
        DISPLAY "+============================================================================+"
            AT LINE 04 COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0 HIGHLIGHT

        DISPLAY "DBRegister :: ACESSO AO SISTEMA"
            AT LINE 02 COL 05 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0 HIGHLIGHT
        DISPLAY "DBLS Enterprise | PNL:DBL000"
            AT LINE 02 COL 50 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0
        DISPLAY "Desenvolvido por David Ben"
            AT LINE 03 COL 05 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0
        DISPLAY "versao: 0.9.1 -> mainframe ISPF"
            AT LINE 03 COL 46 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0

        DISPLAY "+----------------------------------------------------+"
            AT LINE 07 COL 14 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0 HIGHLIGHT
        DISPLAY "|  AUTENTICACAO RESTRITA - CONSOLE MAINFRAME         |"
            AT LINE 08 COL 14 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0 HIGHLIGHT
        DISPLAY "+----------------------------------------------------+"
            AT LINE 09 COL 14 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0
        DISPLAY "|                                                    |"
            AT LINE 10 COL 14 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0
        DISPLAY "|  [login] ===>                                      |"
            AT LINE 11 COL 14 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0
        DISPLAY "|                                                    |"
            AT LINE 12 COL 14 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0
        DISPLAY "|  [senha] ===>                                      |"
            AT LINE 13 COL 14 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0
        DISPLAY "|                                                    |"
            AT LINE 14 COL 14 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0
        DISPLAY "+----------------------------------------------------+"
            AT LINE 15 COL 14 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0 HIGHLIGHT

        DISPLAY "[login] ===>" AT LINE 11 COL 17 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0 HIGHLIGHT
        DISPLAY "[senha] ===>" AT LINE 13 COL 17 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0 HIGHLIGHT

        DISPLAY "+============================================================================+"
            AT LINE 20 COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0
        DISPLAY "|  [ENTER] Autenticar   |   Tentativas max: 3   |   STORAGE: data/auth.cfg   |"
            AT LINE 21 COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0
        DISPLAY "+============================================================================+"
            AT LINE 22 COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0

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
                DISPLAY "ERRO CRITICO: Arquivo data/auth.cfg nao encontrado. [ENTER]"
                    AT LINE 17 COL 14 WITH FOREGROUND-COLOR 4 BACKGROUND-COLOR 0 HIGHLIGHT
                ACCEPT WS-PAUSA AT LINE 17 COL 74 WITH FOREGROUND-COLOR 7 BACKGROUND-COLOR 0
                MOVE 3 TO WS-TENTATIVAS
            WHEN OTHER
                ADD 1 TO WS-TENTATIVAS
                DISPLAY "ACESSO NEGADO: Login ou senha incorretos. [ENTER]"
                    AT LINE 17 COL 14 WITH FOREGROUND-COLOR 4 BACKGROUND-COLOR 0 HIGHLIGHT
                ACCEPT WS-PAUSA AT LINE 17 COL 64 WITH FOREGROUND-COLOR 7 BACKGROUND-COLOR 0
        END-EVALUATE
    END-PERFORM.

*> =====================================================================
*> MENU PRINCIPAL (ISPF: OPCAO NO TOPO, LISTA A ESQUERDA, STATUS A DIREITA)
*> =====================================================================
FLUXO-MENU-PRINCIPAL.
    MOVE "S" TO WS-EXECUTANDO

    PERFORM UNTIL WS-EXECUTANDO = "N"
        DISPLAY " " AT LINE 01 COL 01 BLANK SCREEN BACKGROUND-COLOR 0

        *> Moldura principal fechada (78 colunas: COL 02 ate COL 79)
        DISPLAY "+============================================================================+"
            AT LINE 01 COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0 HIGHLIGHT
        DISPLAY "|                                                                            |"
            AT LINE 02 COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0 HIGHLIGHT
        DISPLAY "|                                                                            |"
            AT LINE 03 COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0 HIGHLIGHT
        DISPLAY "+============================================================================+"
            AT LINE 04 COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0 HIGHLIGHT
        DISPLAY "|                                                                            |"
            AT LINE 05 COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0
        DISPLAY "+---------------------------------------------------+------------------------+"
            AT LINE 06 COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0
        DISPLAY "|                                                   |                        |"
            AT LINE 07 COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0
        DISPLAY "+---------------------------------------------------+------------------------+"
            AT LINE 08 COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0
        DISPLAY "|                                                   |                        |"
            AT LINE 09 COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0
        DISPLAY "|                                                   |                        |"
            AT LINE 10 COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0
        DISPLAY "|                                                   |                        |"
            AT LINE 11 COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0
        DISPLAY "|                                                   |                        |"
            AT LINE 12 COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0
        DISPLAY "|                                                   |                        |"
            AT LINE 13 COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0
        DISPLAY "|                                                   |                        |"
            AT LINE 14 COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0
        DISPLAY "|                                                   |                        |"
            AT LINE 15 COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0
        DISPLAY "|                                                   |                        |"
            AT LINE 16 COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0
        DISPLAY "|                                                   |                        |"
            AT LINE 17 COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0
        DISPLAY "|                                                   |                        |"
            AT LINE 18 COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0
        DISPLAY "+---------------------------------------------------+------------------------+"
            AT LINE 19 COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0
        DISPLAY "|                                                                            |"
            AT LINE 20 COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0
        DISPLAY "+============================================================================+"
            AT LINE 21 COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0 HIGHLIGHT
        DISPLAY "|                                                                            |"
            AT LINE 22 COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0 HIGHLIGHT
        DISPLAY "+============================================================================+"
            AT LINE 23 COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0 HIGHLIGHT

        *> Cabecalho
        DISPLAY "DBRegister :: MENU PRINCIPAL"
            AT LINE 02 COL 05 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0 HIGHLIGHT
        DISPLAY "DBLS Enterprise | PNL:DBM001"
            AT LINE 02 COL 50 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0
        DISPLAY "Desenvolvido por David Ben"
            AT LINE 03 COL 05 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0
        DISPLAY "versao: 0.9.1 -> mainframe ISPF"
            AT LINE 03 COL 46 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0

        *> Linha de comando ISPF
        DISPLAY "OPCAO ===>"
            AT LINE 05 COL 05 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0 HIGHLIGHT

        *> Titulos das secoes
        DISPLAY "MODULOS DO SISTEMA"
            AT LINE 07 COL 05 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0 HIGHLIGHT
        DISPLAY "AMBIENTE"
            AT LINE 07 COL 57 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0 HIGHLIGHT

        *> Lista de opcoes totalmente a esquerda (COL 05)
        DISPLAY "[1] - Novo Item para o Estoque"
            AT LINE 10 COL 05 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0 HIGHLIGHT
        DISPLAY "[2] - Acessar Estoque"
            AT LINE 11 COL 05 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0 HIGHLIGHT
        DISPLAY "[3] - Atualizar Item"
            AT LINE 12 COL 05 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0 HIGHLIGHT
        DISPLAY "[4] - Deletar Item"
            AT LINE 13 COL 05 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0 HIGHLIGHT
        DISPLAY "[5] - Acessar versoes"
            AT LINE 14 COL 05 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0 HIGHLIGHT
        DISPLAY "[6] - DBTerminal (Beta: v0.5)"
            AT LINE 15 COL 05 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0 HIGHLIGHT
        DISPLAY "[0] - Sair/Encerrar"
            AT LINE 17 COL 05 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0 HIGHLIGHT

        *> Painel lateral de status (estilo ISPF)
        DISPLAY "USER   :" AT LINE 10 COL 57 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0
        DISPLAY WS-LOGIN-DIG(1:12) AT LINE 10 COL 66 WITH FOREGROUND-COLOR 7 BACKGROUND-COLOR 0
        DISPLAY "MOTOR  :" AT LINE 11 COL 57 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0
        DISPLAY "GnuCOBOL" AT LINE 11 COL 66 WITH FOREGROUND-COLOR 7 BACKGROUND-COLOR 0
        DISPLAY "BANCO  :" AT LINE 12 COL 57 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0
        DISPLAY "INDEXED"  AT LINE 12 COL 66 WITH FOREGROUND-COLOR 7 BACKGROUND-COLOR 0
        DISPLAY "DADOS  :" AT LINE 13 COL 57 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0
        DISPLAY "COMP-3"   AT LINE 13 COL 66 WITH FOREGROUND-COLOR 7 BACKGROUND-COLOR 0
        DISPLAY "STATUS :" AT LINE 14 COL 57 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0
        DISPLAY "ONLINE"   AT LINE 14 COL 66 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0 HIGHLIGHT

        *> Barra de status e rodape
        DISPLAY "MSG: Digite o numero da opcao [0-6] em OPCAO ===> e pressione [ENTER]."
            AT LINE 20 COL 05 WITH FOREGROUND-COLOR 7 BACKGROUND-COLOR 0
        DISPLAY "[1-6] Acessar Modulo   |   [0] Encerrar Sessao   |   [ENTER] Confirmar"
            AT LINE 22 COL 05 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0

        MOVE SPACES TO WS-OPCAO
        ACCEPT WS-OPCAO AT LINE 05 COL 16 WITH FOREGROUND-COLOR 7 BACKGROUND-COLOR 0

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
                DISPLAY "ERRO: Opcao invalida. Pressione [ENTER] para tentar novamente.        "
                    AT LINE 20 COL 05 WITH FOREGROUND-COLOR 4 BACKGROUND-COLOR 0 HIGHLIGHT
                ACCEPT WS-PAUSA AT LINE 20 COL 68 WITH FOREGROUND-COLOR 7 BACKGROUND-COLOR 0
        END-EVALUATE
    END-PERFORM.
