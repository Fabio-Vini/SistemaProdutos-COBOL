       IDENTIFICATION DIVISION.
       PROGRAM-ID. IMPORTA.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT ARQUIVO-PRODUTOS
               ASSIGN TO "dados/produtos.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-STATUS.

       DATA DIVISION.
       FILE SECTION.

       FD ARQUIVO-PRODUTOS.
       01 REGISTRO-PRODUTO.
          05 CODIGO       PIC 9(5).
          05 DESCRICAO    PIC X(20).
          05 PRECO        PIC 9(5)V99.
          05 QUANTIDADE   PIC 9(5).

       WORKING-STORAGE SECTION.

       01 WS-STATUS       PIC XX.
       01 WS-IMPORTADOS   PIC 9(5) VALUE ZERO.
       01 WS-REJEITADOS   PIC 9(5) VALUE ZERO.
       01 WS-FIM          PIC X VALUE "N".

       EXEC SQL BEGIN DECLARE SECTION END-EXEC.
       01 DBNAME          PIC X(50).
       01 USERNAME        PIC X(30).
       01 PASSWD          PIC X(30).

       01 HV-CODIGO       PIC S9(9).
       01 HV-DESCRICAO    PIC X(20).
       01 HV-PRECO        PIC 9(5)V99.
       01 HV-QUANTIDADE   PIC S9(9).
       EXEC SQL END DECLARE SECTION END-EXEC.

       EXEC SQL INCLUDE SQLCA END-EXEC.

       PROCEDURE DIVISION.

       INICIO.
           DISPLAY "IMPORTACAO DE PRODUTOS"

           MOVE "trabalho_cobol@localhost:5433" TO DBNAME
           MOVE "cobol_user" TO USERNAME
           MOVE "Cobol2026!" TO PASSWD

           EXEC SQL
               CONNECT :USERNAME IDENTIFIED BY :PASSWD
               USING :DBNAME
           END-EXEC

           IF SQLCODE NOT = 0
               DISPLAY "ERRO AO CONECTAR AO BANCO."
               DISPLAY "SQLCODE: " SQLCODE
               GOBACK
           END-IF

           DISPLAY "CONEXAO COM BANCO REALIZADA!"

           OPEN INPUT ARQUIVO-PRODUTOS

           IF WS-STATUS NOT = "00"
               DISPLAY "ERRO AO ABRIR ARQUIVO: " WS-STATUS
               GOBACK
           END-IF

           PERFORM UNTIL WS-FIM = "S"
               READ ARQUIVO-PRODUTOS
                   AT END
                       MOVE "S" TO WS-FIM
                   NOT AT END
                       PERFORM INSERIR-PRODUTO
               END-READ
           END-PERFORM

           CLOSE ARQUIVO-PRODUTOS

           DISPLAY " "
           DISPLAY "IMPORTACAO FINALIZADA"
           DISPLAY "IMPORTADOS: " WS-IMPORTADOS
           DISPLAY "REJEITADOS: " WS-REJEITADOS

           GOBACK.

       INSERIR-PRODUTO.
           MOVE CODIGO TO HV-CODIGO
           MOVE DESCRICAO TO HV-DESCRICAO
           MOVE PRECO TO HV-PRECO
           MOVE QUANTIDADE TO HV-QUANTIDADE

           EXEC SQL
               INSERT INTO produtos
                   (codigo, descricao, preco, quantidade)
               VALUES
                   (:HV-CODIGO, :HV-DESCRICAO,
                    :HV-PRECO, :HV-QUANTIDADE)
           END-EXEC

           IF SQLCODE = 0
               EXEC SQL COMMIT END-EXEC
               ADD 1 TO WS-IMPORTADOS
               DISPLAY "PRODUTO IMPORTADO: " CODIGO
           ELSE
               EXEC SQL ROLLBACK END-EXEC
               ADD 1 TO WS-REJEITADOS
               DISPLAY "PRODUTO REJEITADO: " CODIGO
           END-IF.