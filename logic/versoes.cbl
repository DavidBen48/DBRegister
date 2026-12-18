IDENTIFICATION DIVISION.
PROGRAM-ID. VERSOES-MOD.

ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT ARQ-VERSOES ASSIGN TO "data/versoes.txt"
        ORGANIZATION IS LINE SEQUENTIAL
        FILE STATUS IS FS-VERSOES.

DATA DIVISION.
FILE SECTION.
FD  ARQ-VERSOES.
01  LINHA-VERSAO            PIC X(72).

WORKING-STORAGE SECTION.
01  FS-VERSOES              PIC X(02) VALUE SPACES.
01  WS-FIM                  PIC X(01) VALUE "N".
01  WS-LINHA-TELA           PIC 9(02) VALUE 05.
01  WS-LIN                  PIC 9(02) VALUE 05.
01  WS-PAUSA                PIC X(01) VALUE SPACES.

PROCEDURE DIVISION.
INICIO-VERSOES.
    PERFORM DESENHAR-MOLDURA-VERSOES

    MOVE "N" TO WS-FIM
    MOVE 05  TO WS-LINHA-TELA

    OPEN INPUT ARQ-VERSOES
    IF FS-VERSOES NOT = "00"
        DISPLAY "ERRO: Arquivo data/versoes.txt nao encontrado."
            AT LINE 06 COL 05 WITH FOREGROUND-COLOR 4 BACKGROUND-COLOR 0 HIGHLIGHT
    ELSE
        PERFORM UNTIL WS-FIM = "S"
            READ ARQ-VERSOES
                AT END
                    MOVE "S" TO WS-FIM
                NOT AT END
                    IF WS-LINHA-TELA > 19
                        DISPLAY "[ENTER] Proxima pagina de versoes..."
                            AT LINE 21 COL 05 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0 HIGHLIGHT
                        ACCEPT WS-PAUSA AT LINE 21 COL 43 WITH FOREGROUND-COLOR 7 BACKGROUND-COLOR 0
                        PERFORM DESENHAR-MOLDURA-VERSOES
                        MOVE 05 TO WS-LINHA-TELA
                    END-IF

                    IF LINHA-VERSAO(1:1) = "["
                        DISPLAY LINHA-VERSAO
                            AT LINE WS-LINHA-TELA COL 05
                            WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0 HIGHLIGHT
                    ELSE
                        DISPLAY LINHA-VERSAO
                            AT LINE WS-LINHA-TELA COL 05
                            WITH FOREGROUND-COLOR 7 BACKGROUND-COLOR 0
                    END-IF
                    ADD 1 TO WS-LINHA-TELA
            END-READ
        END-PERFORM
        CLOSE ARQ-VERSOES
    END-IF

    DISPLAY "[ENTER] Retornar ao Menu Principal (DBM001)"
        AT LINE 21 COL 05 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0
    ACCEPT WS-PAUSA AT LINE 21 COL 50 WITH FOREGROUND-COLOR 7 BACKGROUND-COLOR 0

    GOBACK.

DESENHAR-MOLDURA-VERSOES.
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

    DISPLAY "DBRegister :: HISTORICO DE VERSOES"
        AT LINE 02 COL 05 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0 HIGHLIGHT
    DISPLAY "DBLS Enterprise | PNL:DBV005"
        AT LINE 02 COL 50 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0
    DISPLAY "Desenvolvido por David Ben"
        AT LINE 03 COL 05 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0
    DISPLAY "versao: 0.9.1 -> mainframe ISPF"
        AT LINE 03 COL 46 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0.
