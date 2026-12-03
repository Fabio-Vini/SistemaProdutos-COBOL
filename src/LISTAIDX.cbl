
       >>SOURCE FORMAT FREE
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LISTAIDX.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT ARQUIVO-INDEXADO
               ASSIGN TO "dados/produtos.idx"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS CODIGO
               ALTERNATE RECORD KEY IS DESCRICAO
               FILE STATUS IS WS-STATUS.

       DATA DIVISION.
       FILE SECTION.

       FD ARQUIVO-INDEXADO.
       01 REGISTRO-INDEXADO.
           05 CODIGO       PIC 9(5).
           05 DESCRICAO    PIC X(20).
           05 PRECO        PIC 9(5)V99.
           05 QUANTIDADE   PIC 9(5).

       WORKING-STORAGE SECTION.
       01 WS-STATUS       PIC XX.
       01 WS-TOTAL        PIC 9(5) VALUE ZERO.

       PROCEDURE DIVISION.
       INICIO.
           DISPLAY "LISTAGEM DO ARQUIVO INDEXADO"
           DISPLAY " "

           OPEN INPUT ARQUIVO-INDEXADO

           IF WS-STATUS NOT = "00"
               DISPLAY "ERRO AO ABRIR ARQUIVO: " WS-STATUS
               GOBACK
           END-IF

           DISPLAY "CODIGO  DESCRICAO            PRECO     "
                   "QUANTIDADE"
           DISPLAY "----------------------------------------"
                   "----------------"

           PERFORM LER-PRODUTOS

           DISPLAY " "
           DISPLAY "TOTAL DE REGISTROS: " WS-TOTAL

           CLOSE ARQUIVO-INDEXADO
           GOBACK.

       LER-PRODUTOS.
           READ ARQUIVO-INDEXADO NEXT RECORD
               AT END
                   CONTINUE
               NOT AT END
                   DISPLAY CODIGO "  "
                           DESCRICAO "  "
                           PRECO "  "
                           QUANTIDADE
                   ADD 1 TO WS-TOTAL
                   PERFORM LER-PRODUTOS
           END-READ.
