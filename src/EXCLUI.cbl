       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXCLUI.

       DATA DIVISION.
       WORKING-STORAGE SECTION.

       EXEC SQL BEGIN DECLARE SECTION END-EXEC.
       01 DBNAME          PIC X(50).
       01 USERNAME        PIC X(30).
       01 PASSWD          PIC X(30).
       01 HV-CODIGO       PIC S9(9).
       01 HV-DESCRICAO    PIC X(20).
       EXEC SQL END DECLARE SECTION END-EXEC.

       EXEC SQL INCLUDE SQLCA END-EXEC.

       01 WS-CONFIRMACAO  PIC X.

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

           DISPLAY "EXCLUSAO DE PRODUTO"
           DISPLAY "CODIGO DO PRODUTO: "
           ACCEPT HV-CODIGO

           EXEC SQL
               SELECT descricao
               INTO :HV-DESCRICAO
               FROM produtos
               WHERE codigo = :HV-CODIGO
           END-EXEC

           IF SQLCODE = 100
               DISPLAY "PRODUTO NAO ENCONTRADO."
               GOBACK
           END-IF

           IF SQLCODE NOT = 0
               DISPLAY "ERRO NA CONSULTA."
               DISPLAY "CODIGO SQL: " SQLCODE
               GOBACK
           END-IF

           DISPLAY "PRODUTO: " HV-DESCRICAO
           DISPLAY "CONFIRMA EXCLUSAO? (S/N): "
           ACCEPT WS-CONFIRMACAO

           IF WS-CONFIRMACAO = "S" OR
              WS-CONFIRMACAO = "s"

               EXEC SQL
                   DELETE FROM produtos
                   WHERE codigo = :HV-CODIGO
               END-EXEC

               IF SQLCODE = 0
                   EXEC SQL COMMIT END-EXEC
                   DISPLAY "PRODUTO EXCLUIDO COM SUCESSO!"
               ELSE
                   EXEC SQL ROLLBACK END-EXEC
                   DISPLAY "ERRO AO EXCLUIR PRODUTO."
                   DISPLAY "CODIGO SQL: " SQLCODE
               END-IF
           ELSE
               DISPLAY "EXCLUSAO CANCELADA."
           END-IF

           GOBACK.