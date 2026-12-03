       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALTERA.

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
       
       01 WS-DESCRICAO PIC X(20).
       01 WS-PRECO-TEXTO  PIC X(10).
       01 WS-QTD-TEXTO    PIC X(10).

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

           DISPLAY "ALTERACAO DE PRODUTO"
           DISPLAY "CODIGO DO PRODUTO: "
           ACCEPT HV-CODIGO

           EXEC SQL
               SELECT descricao, preco, quantidade
               INTO :HV-DESCRICAO, :HV-PRECO,
                    :HV-QUANTIDADE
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

           DISPLAY "DESCRICAO ATUAL: " HV-DESCRICAO
           DISPLAY "NOVA DESCRICAO (ENTER MANTEM): "
           ACCEPT WS-DESCRICAO

            IF WS-DESCRICAO NOT = SPACES
                MOVE WS-DESCRICAO TO HV-DESCRICAO
            END-IF

           DISPLAY "PRECO ATUAL: " HV-PRECO
           DISPLAY "NOVO PRECO (ENTER MANTEM): "
           ACCEPT WS-PRECO-TEXTO

           IF WS-PRECO-TEXTO NOT = SPACES
               COMPUTE HV-PRECO =
                   FUNCTION NUMVAL(WS-PRECO-TEXTO)
           END-IF

           DISPLAY "QUANTIDADE ATUAL: " HV-QUANTIDADE
           DISPLAY "NOVA QUANTIDADE (ENTER MANTEM): "
           ACCEPT WS-QTD-TEXTO

           IF WS-QTD-TEXTO NOT = SPACES
               COMPUTE HV-QUANTIDADE =
                   FUNCTION NUMVAL(WS-QTD-TEXTO)
           END-IF

           EXEC SQL
               UPDATE produtos
               SET descricao = :HV-DESCRICAO,
                   preco = :HV-PRECO,
                   quantidade = :HV-QUANTIDADE
               WHERE codigo = :HV-CODIGO
           END-EXEC

           IF SQLCODE = 0
               EXEC SQL COMMIT END-EXEC
               DISPLAY "PRODUTO ALTERADO COM SUCESSO!"
           ELSE
               EXEC SQL ROLLBACK END-EXEC
               DISPLAY "ERRO AO ALTERAR PRODUTO."
               DISPLAY "CODIGO SQL: " SQLCODE
           END-IF

           GOBACK.