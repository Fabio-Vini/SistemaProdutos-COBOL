
       >>SOURCE FORMAT FREE
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MENU.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-OPCAO PIC 9 VALUE ZERO.

       PROCEDURE DIVISION.
       INICIO.

           PERFORM UNTIL WS-OPCAO = 8

               DISPLAY " "
               DISPLAY "=================================="
               DISPLAY "       SISTEMA DE ESTOQUE"
               DISPLAY "=================================="
               DISPLAY "1 - IMPORTAR ARQUIVO SEQUENCIAL"
               DISPLAY "2 - INCLUIR PRODUTO NO BANCO"
               DISPLAY "3 - CONSULTAR PRODUTO"
               DISPLAY "4 - ALTERAR PRODUTO"
               DISPLAY "5 - EXCLUIR PRODUTO"
               DISPLAY "6 - EXPORTAR ARQUIVO INDEXADO"
               DISPLAY "7 - LISTAR ARQUIVO INDEXADO"
               DISPLAY "8 - ENCERRAR"
               DISPLAY "=================================="
               DISPLAY "ESCOLHA UMA OPCAO: "

               ACCEPT WS-OPCAO

               EVALUATE WS-OPCAO

                   WHEN 1
                       CALL "IMPORTA"
                       CANCEL "IMPORTA"

                   WHEN 2
                       CALL "INCLUI"
                       CANCEL "INCLUI"

                   WHEN 3
                       CALL "CONSULTA"
                       CANCEL "CONSULTA"

                   WHEN 4
                       CALL "ALTERA"
                       CANCEL "ALTERA"

                   WHEN 5
                       CALL "EXCLUI"
                       CANCEL "EXCLUI"

                   WHEN 6
                       CALL "EXPORTA"
                       CANCEL "EXPORTA"

                   WHEN 7
                       CALL "LISTAIDX"
                       CANCEL "LISTAIDX"

                   WHEN 8
                       DISPLAY "SISTEMA ENCERRADO."

                   WHEN OTHER
                       DISPLAY "OPCAO INVALIDA!"

               END-EVALUATE

           END-PERFORM

           STOP RUN.
