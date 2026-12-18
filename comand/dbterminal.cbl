IDENTIFICATION DIVISION.
PROGRAM-ID. DBTERMINAL-MOD.

DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-ATIVO                PIC X(01) VALUE "S".
01  WS-CMD-RAW              PIC X(40) VALUE SPACES.
01  WS-CMD                  PIC X(40) VALUE SPACES.
01  WS-LIN                  PIC 9(02) VALUE 09.

01  WS-ACAO-EST             PIC X(10) VALUE "RESUMO    ".
01  WS-TOT-ITENS            PIC 9(07) VALUE 0.
01  WS-TOT-UNIDADES         PIC 9(09) VALUE 0.
01  WS-TOT-FINANCEIRO       PIC 9(11)V99 VALUE 0.

01  WS-ITENS-ED             PIC Z,ZZZ,ZZ9.
01  WS-UNID-ED              PIC ZZZ,ZZZ,ZZ9.
01  WS-FIN-ED               PIC ZZ,ZZZ,ZZZ,ZZ9.99.

PROCEDURE DIVISION.
*> cobol-lint CL002 inicio-terminal
INICIO-TERMINAL.
    MOVE "S" TO WS-ATIVO
    PERFORM TELA-BOAS-VINDAS

    PERFORM UNTIL WS-ATIVO = "N"
        MOVE SPACES TO WS-CMD-RAW WS-CMD
        DISPLAY "|                                                                            |"
            AT LINE 21 COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0 HIGHLIGHT
        DISPLAY "DBT ===>"
            AT LINE 21 COL 05 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0 HIGHLIGHT
        ACCEPT WS-CMD-RAW
            AT LINE 21 COL 14 WITH FOREGROUND-COLOR 7 BACKGROUND-COLOR 0

        MOVE FUNCTION LOWER-CASE(FUNCTION TRIM(WS-CMD-RAW)) TO WS-CMD

        EVALUATE WS-CMD
            WHEN "db help"
                PERFORM CMD-DB-HELP
            WHEN "db estoque"
                PERFORM CMD-DB-ESTOQUE
            WHEN "db detalhes"
                PERFORM CMD-DB-DETALHES
            WHEN "limpar"
                PERFORM TELA-BOAS-VINDAS
            WHEN "sair"
                MOVE "N" TO WS-ATIVO
            WHEN SPACES
                CONTINUE
            WHEN OTHER
                PERFORM LIMPAR-AREA-SAIDA
                DISPLAY "ERRO: Comando nao reconhecido. Digite 'db help' para ajuda."
                    AT LINE 10 COL 05 WITH FOREGROUND-COLOR 4 BACKGROUND-COLOR 0 HIGHLIGHT
        END-EVALUATE
    END-PERFORM

    GOBACK.

TELA-BOAS-VINDAS.
    DISPLAY " " AT LINE 01 COL 01 BLANK SCREEN BACKGROUND-COLOR 0
    DISPLAY "+============================================================================+"
        AT LINE 01 COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0 HIGHLIGHT
    DISPLAY "|                                                                            |"
        AT LINE 02 COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0 HIGHLIGHT
    DISPLAY "|                                                                            |"
        AT LINE 03 COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0 HIGHLIGHT       
    DISPLAY "+============================================================================+"
        AT LINE 04 COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0 HIGHLIGHT

    PERFORM VARYING WS-LIN FROM 05 BY 1 UNTIL WS-LIN > 19
        DISPLAY "|                                                                            |"
            AT LINE WS-LIN COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0
    END-PERFORM

    DISPLAY "+============================================================================+"
        AT LINE 20 COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0 HIGHLIGHT
    DISPLAY "|                                                                            |"
        AT LINE 21 COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0 HIGHLIGHT
    DISPLAY "+============================================================================+"
        AT LINE 22 COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0 HIGHLIGHT

    DISPLAY "versao: 0.9.1 -> mainframe ISPF"
        AT LINE 03 COL 46 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0
    DISPLAY "Desenvolvido por David Ben"
        AT LINE 03 COL 05 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0

    DISPLAY "Bem-vindo ao Terminal desenvolvido pelo David Ben."
        AT LINE 05 COL 05 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0 HIGHLIGHT
    DISPLAY "Ambiente em fase Beta para comandos basicos de aprimoramento."
        AT LINE 06 COL 05 WITH FOREGROUND-COLOR 7 BACKGROUND-COLOR 0
    DISPLAY "Digite 'db help' para listar comandos ou 'sair' para retornar."
        AT LINE 07 COL 05 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0
    DISPLAY "+----------------------------------------------------------------------------+"
        AT LINE 08 COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0.

LIMPAR-AREA-SAIDA.
    PERFORM VARYING WS-LIN FROM 09 BY 1 UNTIL WS-LIN > 19
        DISPLAY "|                                                                            |"
            AT LINE WS-LIN COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0
    END-PERFORM.

CMD-DB-HELP.
    PERFORM LIMPAR-AREA-SAIDA
    DISPLAY "COMANDOS DISPONIVEIS NO DBTERMINAL:"
        AT LINE 10 COL 05 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0 HIGHLIGHT
    DISPLAY "db help     - Exibe esta lista de comandos do DBTerminal"
        AT LINE 12 COL 05 WITH FOREGROUND-COLOR 7 BACKGROUND-COLOR 0
    DISPLAY "db estoque  - Exibe metricas em tempo real de data/estoque.dat"
        AT LINE 13 COL 05 WITH FOREGROUND-COLOR 7 BACKGROUND-COLOR 0
    DISPLAY "db detalhes - Mostra detalhes da arquitetura e versao do sistema"
        AT LINE 14 COL 05 WITH FOREGROUND-COLOR 7 BACKGROUND-COLOR 0
    DISPLAY "limpar      - Limpa a tela de saida do console"
        AT LINE 15 COL 05 WITH FOREGROUND-COLOR 7 BACKGROUND-COLOR 0
    DISPLAY "sair        - Encerra o DBTerminal e retorna ao menu principal"
        AT LINE 16 COL 05 WITH FOREGROUND-COLOR 7 BACKGROUND-COLOR 0.

CMD-DB-ESTOQUE.
    PERFORM LIMPAR-AREA-SAIDA
    MOVE "RESUMO    " TO WS-ACAO-EST
    CALL "ESTOQUE-MOD" USING WS-ACAO-EST WS-TOT-ITENS WS-TOT-UNIDADES WS-TOT-FINANCEIRO

    MOVE WS-TOT-ITENS      TO WS-ITENS-ED
    MOVE WS-TOT-UNIDADES   TO WS-UNID-ED
    MOVE WS-TOT-FINANCEIRO TO WS-FIN-ED

    DISPLAY "DIAGNOSTICO DO ESTOQUE (data/estoque.dat):"
        AT LINE 10 COL 05 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0 HIGHLIGHT
    DISPLAY "Registros Cadastrados (SKUs) ..:" AT LINE 12 COL 05 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0
    DISPLAY FUNCTION TRIM(WS-ITENS-ED)        AT LINE 12 COL 38 WITH FOREGROUND-COLOR 7 BACKGROUND-COLOR 0
    DISPLAY "Total de Unidades em Estoque ..:" AT LINE 13 COL 05 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0
    DISPLAY FUNCTION TRIM(WS-UNID-ED)         AT LINE 13 COL 38 WITH FOREGROUND-COLOR 7 BACKGROUND-COLOR 0
    DISPLAY "Valor Total em Estoque (R$) ...:" AT LINE 14 COL 05 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0
    DISPLAY FUNCTION TRIM(WS-FIN-ED)          AT LINE 14 COL 38 WITH FOREGROUND-COLOR 7 BACKGROUND-COLOR 0.


CMD-DB-DETALHES.
    PERFORM LIMPAR-AREA-SAIDA
    DISPLAY "Sistema  : DBRegister v0.9.1 (Mainframe ISPF)"
        AT LINE 12 COL 05 WITH FOREGROUND-COLOR 7 BACKGROUND-COLOR 0
    DISPLAY "versao: 0.9.1 -> mainframe ISPF"
        AT LINE 03 COL 46 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0
    DISPLAY "Console  : DBTerminal Beta v0.5"  
        AT LINE 13 COL 05 WITH FOREGROUND-COLOR 7 BACKGROUND-COLOR 0
    DISPLAY "Storage  : COBOL Indexed Binary (COMP-3)"
        AT LINE 14 COL 05 WITH FOREGROUND-COLOR 7 BACKGROUND-COLOR 0
    DISPLAY "Autor    : David Ben - DBLS Enterprise"
        AT LINE 15 COL 05 WITH FOREGROUND-COLOR 7 BACKGROUND-COLOR 0.
