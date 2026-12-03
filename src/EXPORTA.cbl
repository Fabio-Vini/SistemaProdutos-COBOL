
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPORTA.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT ARQUIVO-INDEXADO
               ASSIGN TO "dados/produtos.idx"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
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

       EXEC SQL BEGIN DECLARE SECTION END-EXEC.
       01 DBNAME          PIC X(50).
       01 USERNAME        PIC X(30).
       01 PASSWD          PIC X(30).

       01 HV-TOTAL        PIC S9(9).
       01 HV-CODIGO       PIC S9(9).
       01 HV-DESCRICAO    PIC X(20).
       01 HV-PRECO        PIC 9(5)V99.
       01 HV-QUANTIDADE   PIC S9(9).
       EXEC SQL END DECLARE SECTION END-EXEC.

       EXEC SQL INCLUDE SQLCA END-EXEC.

       PROCEDURE DIVISION.

       INICIO.
           DISPLAY "EXPORTACAO PARA ARQUIVO INDEXADO"

           MOVE "trabalho_cobol@localhost:5433" TO DBNAME
           MOVE "cobol_user" TO USERNAME
           MOVE "Cobol2026!" TO PASSWD

           EXEC SQL
               CONNECT :USERNAME IDENTIFIED BY :PASSWD
               USING :DBNAME
           END-EXEC

           IF SQLCODE NOT = 0
               DISPLAY "ERRO NA CONEXAO COM O BANCO."
               DISPLAY "SQLCODE: " SQLCODE
               GOBACK
           END-IF

           DISPLAY "CONEXAO COM BANCO REALIZADA!"

           EXEC SQL
               SELECT COUNT(*) INTO :HV-TOTAL
               FROM produtos
           END-EXEC

           DISPLAY "TOTAL DE PRODUTOS: " HV-TOTAL
           DISPLAY "SQLCODE COUNT: " SQLCODE

           IF SQLCODE NOT = 0
               DISPLAY "ERRO AO CONTAR PRODUTOS."
               GOBACK
           END-IF

           EXEC SQL
               DECLARE C_PRODUTOS CURSOR FOR
               SELECT codigo, descricao, preco, quantidade
               FROM produtos
               ORDER BY codigo
           END-EXEC

           EXEC SQL
               OPEN C_PRODUTOS
           END-EXEC

           DISPLAY "SQLCODE APOS OPEN: " SQLCODE
           DISPLAY "SQLSTATE: " SQLSTATE
           DISPLAY "SQLERRMC: " SQLERRMC

           IF SQLCODE NOT = 0
               DISPLAY "ERRO AO ABRIR CURSOR."
               GOBACK
           END-IF

           OPEN OUTPUT ARQUIVO-INDEXADO

           IF WS-STATUS NOT = "00"
               DISPLAY "ERRO AO CRIAR ARQUIVO: " WS-STATUS
               GOBACK
           END-IF

           PERFORM LER-PRODUTOS UNTIL SQLCODE = 100

           CLOSE ARQUIVO-INDEXADO

           EXEC SQL
               CLOSE C_PRODUTOS
           END-EXEC

           EXEC SQL
               COMMIT WORK
           END-EXEC

           DISPLAY " "
           DISPLAY "EXPORTACAO FINALIZADA!"
           DISPLAY "REGISTROS EXPORTADOS: " WS-TOTAL

           GOBACK.

       LER-PRODUTOS.
           EXEC SQL
               FETCH C_PRODUTOS
               INTO :HV-CODIGO,
                    :HV-DESCRICAO,
                    :HV-PRECO,
                    :HV-QUANTIDADE
           END-EXEC

           IF SQLCODE = 0
               MOVE HV-CODIGO TO CODIGO
               MOVE HV-DESCRICAO TO DESCRICAO
               MOVE HV-PRECO TO PRECO
               MOVE HV-QUANTIDADE TO QUANTIDADE

               WRITE REGISTRO-INDEXADO

               IF WS-STATUS = "00"
                   ADD 1 TO WS-TOTAL
               ELSE
                   DISPLAY "ERRO AO GRAVAR: " WS-STATUS
                   MOVE 100 TO SQLCODE
               END-IF
           ELSE
               IF SQLCODE NOT = 100
                   DISPLAY "ERRO NO FETCH: " SQLCODE
                   MOVE 100 TO SQLCODE
               END-IF
           END-IF.
