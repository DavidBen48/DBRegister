IDENTIFICATION DIVISION.
PROGRAM-ID. DBTERMINAL-MOD.

DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-ATIVO                PIC X(01) VALUE "S".
01  WS-CMD-RAW              PIC X(40) VALUE SPACES.
01  WS-CMD                  PIC X(40) VALUE SPACES.

01  WS-ACAO-EST             PIC X(10) VALUE "RESUMO    ".
01  WS-TOT-ITENS            PIC 9(07) VALUE 0.
01  WS-TOT-UNIDADES         PIC 9(09) VALUE 0.
01  WS-TOT-FINANCEIRO       PIC 9(11)V99 VALUE 0.

01  WS-ITENS-ED             PIC Z,ZZZ,ZZ9.
01  WS-UNID-ED              PIC ZZZ,ZZZ,ZZ9.
01  WS-FIN-ED               PIC ZZ,ZZZ,ZZZ,ZZ9.99.

PROCEDURE DIVISION.
INICIO-TERMINAL.
    MOVE "S" TO WS-ATIVO
    PERFORM TELA-BOAS-VINDAS

    PERFORM UNTIL WS-ATIVO = "N"
        MOVE SPACES TO WS-CMD-RAW WS-CMD
        DISPLAY "DBT@DBLS>                                                             "
            AT LINE 22 COL 04 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0 HIGHLIGHT
        ACCEPT WS-CMD-RAW
            AT LINE 22 COL 14 WITH FOREGROUND-COLOR 7 BACKGROUND-COLOR 0

        MOVE FUNCTION LOWER-CASE(FUNCTION TRIM(WS-CMD-RAW)) TO WS-CMD

        EVALUATE WS-CMD
            WHEN "helpdb"
                PERFORM CMD-HELPDB
            WHEN "statusdb"
                PERFORM CMD-STATUSDB
            WHEN "verdb"
                PERFORM CMD-VERDB
            WHEN "limpar"
                PERFORM TELA-BOAS-VINDAS
            WHEN "sair"
                MOVE "N" TO WS-ATIVO
            WHEN SPACES
                CONTINUE
            WHEN OTHER
                PERFORM LIMPAR-AREA-SAIDA
                DISPLAY "Comando desconhecido. Digite 'helpdb' para listar os comandos."
                    AT LINE 09 COL 04 WITH FOREGROUND-COLOR 4 BACKGROUND-COLOR 0 HIGHLIGHT
        END-EVALUATE
    END-PERFORM

    GOBACK.

TELA-BOAS-VINDAS.
    DISPLAY " " AT LINE 01 COL 01 BLANK SCREEN BACKGROUND-COLOR 0
    DISPLAY "+============================================================================+"
        AT LINE 01 COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0 HIGHLIGHT
    DISPLAY "|  DBTerminal (Beta: v0.5)  ::  Console Administrativo DBLS Enterprise       |"
        AT LINE 02 COL 02 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0 HIGHLIGHT
    DISPLAY "+============================================================================+"
        AT LINE 03 COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0 HIGHLIGHT
    DISPLAY " Bem-vindo ao Terminal desenvolvido pelo David Ben."
        AT LINE 05 COL 04 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0 HIGHLIGHT
    DISPLAY " Ambiente em fase Beta para futuros comandos basicos de aprimoramento."
        AT LINE 06 COL 04 WITH FOREGROUND-COLOR 7 BACKGROUND-COLOR 0
    DISPLAY " Digite 'helpdb' para ver os comandos disponiveis ou 'sair' para retornar."
        AT LINE 07 COL 04 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0
    DISPLAY "+----------------------------------------------------------------------------+"
        AT LINE 21 COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0.

LIMPAR-AREA-SAIDA.
    DISPLAY "                                                                          " AT LINE 09 COL 03 WITH BACKGROUND-COLOR 0
    DISPLAY "                                                                          " AT LINE 10 COL 03 WITH BACKGROUND-COLOR 0
    DISPLAY "                                                                          " AT LINE 11 COL 03 WITH BACKGROUND-COLOR 0
    DISPLAY "                                                                          " AT LINE 12 COL 03 WITH BACKGROUND-COLOR 0
    DISPLAY "                                                                          " AT LINE 13 COL 03 WITH BACKGROUND-COLOR 0
    DISPLAY "                                                                          " AT LINE 14 COL 03 WITH BACKGROUND-COLOR 0
    DISPLAY "                                                                          " AT LINE 15 COL 03 WITH BACKGROUND-COLOR 0
    DISPLAY "                                                                          " AT LINE 16 COL 03 WITH BACKGROUND-COLOR 0
    DISPLAY "                                                                          " AT LINE 17 COL 03 WITH BACKGROUND-COLOR 0
    DISPLAY "                                                                          " AT LINE 18 COL 03 WITH BACKGROUND-COLOR 0
    DISPLAY "                                                                          " AT LINE 19 COL 03 WITH BACKGROUND-COLOR 0.

CMD-HELPDB.
    PERFORM LIMPAR-AREA-SAIDA
    DISPLAY "COMANDOS DISPONIVEIS NO DBTERMINAL:"
        AT LINE 09 COL 04 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0 HIGHLIGHT
    DISPLAY "  helpdb    - Exibe esta lista de comandos do DBTerminal"
        AT LINE 11 COL 04 WITH FOREGROUND-COLOR 7 BACKGROUND-COLOR 0
    DISPLAY "  statusdb  - Calcula e exibe metricas em tempo real do estoque.dat"
        AT LINE 12 COL 04 WITH FOREGROUND-COLOR 7 BACKGROUND-COLOR 0
    DISPLAY "  verdb     - Mostra detalhes da arquitetura e versao do nucleo"
        AT LINE 13 COL 04 WITH FOREGROUND-COLOR 7 BACKGROUND-COLOR 0
    DISPLAY "  limpar    - Limpa a tela de saida do console"
        AT LINE 14 COL 04 WITH FOREGROUND-COLOR 7 BACKGROUND-COLOR 0
    DISPLAY "  sair      - Encerra o DBTerminal e retorna ao menu principal"
        AT LINE 15 COL 04 WITH FOREGROUND-COLOR 7 BACKGROUND-COLOR 0.

CMD-STATUSDB.
    PERFORM LIMPAR-AREA-SAIDA
    MOVE "RESUMO    " TO WS-ACAO-EST
    CALL "ESTOQUE-MOD" USING WS-ACAO-EST WS-TOT-ITENS WS-TOT-UNIDADES WS-TOT-FINANCEIRO

    MOVE WS-TOT-ITENS      TO WS-ITENS-ED
    MOVE WS-TOT-UNIDADES   TO WS-UNID-ED
    MOVE WS-TOT-FINANCEIRO TO WS-FIN-ED

    DISPLAY "DIAGNOSTICO DO BANCO DE DADOS (data/estoque.dat):"
        AT LINE 09 COL 04 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0 HIGHLIGHT
    DISPLAY "  Registros Cadastrados (SKUs) ..:" AT LINE 11 COL 04 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0
    DISPLAY WS-ITENS-ED                         AT LINE 11 COL 39 WITH FOREGROUND-COLOR 7 BACKGROUND-COLOR 0
    DISPLAY "  Total de Unidades em Estoque ..:" AT LINE 12 COL 04 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0
    DISPLAY WS-UNID-ED                          AT LINE 12 COL 39 WITH FOREGROUND-COLOR 7 BACKGROUND-COLOR 0
    DISPLAY "  Valor Total em Estoque (R$) ...:" AT LINE 13 COL 04 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0
    DISPLAY WS-FIN-ED                           AT LINE 13 COL 39 WITH FOREGROUND-COLOR 7 BACKGROUND-COLOR 0.

CMD-VERDB.
    PERFORM LIMPAR-AREA-SAIDA
    DISPLAY "INFORMACOES DO SISTEMA:"
        AT LINE 09 COL 04 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0 HIGHLIGHT
    DISPLAY "  Sistema  : DBRegister v0.1.5 (testes iniciais)"
        AT LINE 11 COL 04 WITH FOREGROUND-COLOR 7 BACKGROUND-COLOR 0
    DISPLAY "  Console  : DBTerminal Beta v0.5"
        AT LINE 12 COL 04 WITH FOREGROUND-COLOR 7 BACKGROUND-COLOR 0
    DISPLAY "  Storage  : COBOL Indexed Binary (COMP-3)"
        AT LINE 13 COL 04 WITH FOREGROUND-COLOR 7 BACKGROUND-COLOR 0
    DISPLAY "  Autor    : David Ben - DBLS Enterprise"
        AT LINE 14 COL 04 WITH FOREGROUND-COLOR 7 BACKGROUND-COLOR 0.
