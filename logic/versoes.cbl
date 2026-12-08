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
01  LINHA-VERSAO            PIC X(74).

WORKING-STORAGE SECTION.
01  FS-VERSOES              PIC X(02) VALUE SPACES.
01  WS-FIM                  PIC X(01) VALUE "N".
01  WS-LINHA-TELA           PIC 9(02) VALUE 06.
01  WS-PAUSA                PIC X(01) VALUE SPACES.

PROCEDURE DIVISION.
INICIO-VERSOES.
    DISPLAY " " AT LINE 01 COL 01 BLANK SCREEN BACKGROUND-COLOR 0

    DISPLAY "+============================================================================+"
        AT LINE 01 COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0 HIGHLIGHT
    DISPLAY "|  DBRegister - REGISTRO DE VERSOES DO SISTEMA                               |"
        AT LINE 02 COL 02 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0 HIGHLIGHT
    DISPLAY "+============================================================================+"
        AT LINE 03 COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0 HIGHLIGHT

    MOVE "N" TO WS-FIM
    MOVE 05  TO WS-LINHA-TELA

    OPEN INPUT ARQ-VERSOES
    IF FS-VERSOES NOT = "00"
        DISPLAY "ERRO: Arquivo data/versoes.txt nao encontrado."
            AT LINE 06 COL 04 WITH FOREGROUND-COLOR 4 BACKGROUND-COLOR 0 HIGHLIGHT
    ELSE
        PERFORM UNTIL WS-FIM = "S" OR WS-LINHA-TELA > 20
            READ ARQ-VERSOES
                AT END
                    MOVE "S" TO WS-FIM
                NOT AT END
                    IF LINHA-VERSAO(1:1) = "["
                        DISPLAY LINHA-VERSAO
                            AT LINE WS-LINHA-TELA COL 04
                            WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0 HIGHLIGHT
                    ELSE
                        DISPLAY LINHA-VERSAO
                            AT LINE WS-LINHA-TELA COL 04
                            WITH FOREGROUND-COLOR 7 BACKGROUND-COLOR 0
                    END-IF
                    ADD 1 TO WS-LINHA-TELA
            END-READ
        END-PERFORM
        CLOSE ARQ-VERSOES
    END-IF

    DISPLAY "+----------------------------------------------------------------------------+"
        AT LINE 22 COL 02 WITH FOREGROUND-COLOR 3 BACKGROUND-COLOR 0
    DISPLAY " Pressione [ENTER] para retornar ao menu principal..."
        AT LINE 23 COL 02 WITH FOREGROUND-COLOR 2 BACKGROUND-COLOR 0
    ACCEPT WS-PAUSA AT LINE 23 COL 56 WITH FOREGROUND-COLOR 7 BACKGROUND-COLOR 0

    GOBACK.
