       IDENTIFICATION DIVISION.
       PROGRAM-ID. INCLUI.

       DATA DIVISION.
       WORKING-STORAGE SECTION.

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

       01 WS-PRECO-TEXTO  PIC X(10).

       PROCEDURE DIVISION.

       INICIO.
           MOVE "trabalho_cobol@localhost:5433" TO DBNAME
           MOVE "cobol_user" TO USERNAME
           MOVE "Cobol2026!" TO PASSWD

           EXEC SQL
               CONNECT :USERNAME IDENTIFIED BY :PASSWD
               USING :DBNAME
           END-EXEC

           IF SQLCODE NOT = 0
               DISPLAY "ERRO NA CONEXAO COM O BANCO."
               GOBACK
           END-IF

           DISPLAY "INCLUSAO DE PRODUTO"
           DISPLAY "CODIGO: "
           ACCEPT HV-CODIGO

           DISPLAY "DESCRICAO: "
           ACCEPT HV-DESCRICAO

           DISPLAY "PRECO (EX: 25.90): "
           ACCEPT WS-PRECO-TEXTO
           COMPUTE HV-PRECO =
               FUNCTION NUMVAL(WS-PRECO-TEXTO)

           DISPLAY "QUANTIDADE: "
           ACCEPT HV-QUANTIDADE

           EXEC SQL
               INSERT INTO produtos
                   (codigo, descricao, preco, quantidade)
               VALUES
                   (:HV-CODIGO, :HV-DESCRICAO,
                    :HV-PRECO, :HV-QUANTIDADE)
           END-EXEC

           IF SQLCODE = 0
               EXEC SQL COMMIT END-EXEC
               DISPLAY "PRODUTO INCLUIDO COM SUCESSO!"
           ELSE
               EXEC SQL ROLLBACK END-EXEC
               DISPLAY "ERRO: PRODUTO NAO INCLUIDO."
               DISPLAY "CODIGO SQL: " SQLCODE
           END-IF

           GOBACK.