       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONSULTA.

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

           DISPLAY "CONSULTA DE PRODUTO"
           DISPLAY "DIGITE O CODIGO: "
           ACCEPT HV-CODIGO

           EXEC SQL
               SELECT descricao, preco, quantidade
               INTO :HV-DESCRICAO, :HV-PRECO,
                    :HV-QUANTIDADE
               FROM produtos
               WHERE codigo = :HV-CODIGO
           END-EXEC

           IF SQLCODE = 0
               DISPLAY " "
               DISPLAY "PRODUTO ENCONTRADO"
               DISPLAY "CODIGO: " HV-CODIGO
               DISPLAY "DESCRICAO: " HV-DESCRICAO
               DISPLAY "PRECO: " HV-PRECO
               DISPLAY "QUANTIDADE: " HV-QUANTIDADE
           ELSE
               IF SQLCODE = 100
                   DISPLAY "PRODUTO NAO ENCONTRADO."
               ELSE
                   DISPLAY "ERRO NA CONSULTA."
                   DISPLAY "CODIGO SQL: " SQLCODE
               END-IF
           END-IF

           GOBACK.