# Sistema de Estoque em COBOL

Sistema de gerenciamento de estoque de um mercado, desenvolvido em COBOL com integração ao PostgreSQL utilizando o OCESQL.

## 1. Funcionalidades

O sistema possui as seguintes funcionalidades:

1. Importar produtos de um arquivo sequencial para o banco de dados.
2. Incluir produtos no banco de dados.
3. Consultar produtos pelo código.
4. Alterar produtos cadastrados.
5. Excluir produtos com confirmação.
6. Exportar os produtos do banco para um arquivo indexado.
7. Listar os produtos do arquivo indexado.
8. Encerrar o sistema.

## 2. Tecnologias utilizadas

- GnuCOBOL 3.1.2
- PostgreSQL 16
- OCESQL 1.4.0
- Ubuntu 24.04
- Windows com WSL2

## 3. Preparando o Windows

O projeto utiliza ferramentas do ambiente Linux. Para executá-lo no Windows, será utilizado o WSL2 com Ubuntu 24.04.

Abra o PowerShell como administrador e execute:

```powershell
wsl --install -d Ubuntu-24.04
```

Após a instalação, reinicie o computador, abra o Ubuntu e crie seu usuário e senha do Linux.

## 4. Instalando as dependências

No terminal do Ubuntu, atualize os pacotes:

```bash
sudo apt update && sudo apt upgrade -y
```

Instale as ferramentas necessárias:

```bash
sudo apt install build-essential git gnucobol postgresql postgresql-contrib libpq-dev -y
```

Confira as instalações:

```bash
cobc --version
psql --version
```

## 5. Instalando o OCESQL 1.4.0

O OCESQL é responsável por pré-compilar os comandos SQL escritos nos programas COBOL.

Baixe a versão 1.4:

```bash
git clone --branch v1.4 --depth 1 https://github.com/opensourcecobol/Open-COBOL-ESQL.git
```

Entre na pasta:

```bash
cd Open-COBOL-ESQL
```

Configure e compile:

```bash
export CPPFLAGS="-I/usr/include/postgresql"
./configure
make
sudo make install
```

Atualize o cache das bibliotecas:

```bash
sudo ldconfig
```

Confira a instalação:

```bash
which ocesql
```

O resultado esperado é:

```text
/usr/local/bin/ocesql
```

Volte para a pasta pessoal:

```bash
cd ~
```

## 6. Baixando o projeto

Clone o repositório:

```bash
git clone https://github.com/Fabio-Vini/SistemaProdutos-COBOL.git
```

Entre na pasta:

```bash
cd SistemaProdutos-COBOL
```

Crie a pasta de compilação:

```bash
mkdir -p build
```

## 7. Configurando o PostgreSQL

Inicie o PostgreSQL:

```bash
sudo service postgresql start
```

Por padrão, o PostgreSQL pode utilizar a porta 5432. Entretanto, os programas COBOL deste projeto estão configurados para utilizar a porta 5433.

Configure a porta:

```bash
sudo -u postgres psql -c "ALTER SYSTEM SET port = '5433';"
```

Reinicie o PostgreSQL:

```bash
sudo service postgresql restart
```

### Criando o usuário e o banco

Acesse o PostgreSQL:

```bash
sudo -u postgres psql
```

Crie o usuário:

```sql
CREATE USER cobol_user WITH PASSWORD 'Cobol2026!';
```

Crie o banco de dados:

```sql
CREATE DATABASE trabalho_cobol OWNER cobol_user;
```

Saia do PostgreSQL:

```sql
\q
```

### Criando a tabela de produtos

Execute:

```bash
psql -h localhost -p 5433 -U cobol_user -d trabalho_cobol
```

Informe a senha:

```text
Cobol2026!
```

Crie a tabela:

```sql
CREATE TABLE produtos (
    codigo INTEGER PRIMARY KEY,
    descricao VARCHAR(20) NOT NULL UNIQUE,
    preco NUMERIC(7,2) NOT NULL,
    quantidade INTEGER NOT NULL
);
```

Saia do banco:

```sql
\q
```

## 8. Compilando o projeto

A compilação é dividida em duas etapas.

### 8.1. Pré-compilação dos programas SQL

Na pasta principal do projeto, execute:

```bash
ocesql --inc=copy src/IMPORTA.cbl build/IMPORTA.cob
ocesql --inc=copy src/INCLUI.cbl build/INCLUI.cob
ocesql --inc=copy src/CONSULTA.cbl build/CONSULTA.cob
ocesql --inc=copy src/ALTERA.cbl build/ALTERA.cob
ocesql --inc=copy src/EXCLUI.cbl build/EXCLUI.cob
ocesql --inc=copy src/EXPORTA.cbl build/EXPORTA.cob
```

### 8.2. Compilação do programa de geração do arquivo sequencial

```bash
cobc -x -o build/GRAVASEQ src/GRAVASEQ.cbl
```

### 8.3. Compilação do sistema completo

Execute o comando:

```bash
COBCPY=/usr/local/share/open-cobol-esql/copy cobc -x -fstatic-call -o build/SISTEMA src/MENU.cbl build/IMPORTA.cob build/INCLUI.cob build/CONSULTA.cob build/ALTERA.cob build/EXCLUI.cob build/EXPORTA.cob src/LISTAIDX.cbl -Q "-Wl,--no-as-needed" -locesql
```

Após a compilação, o executável principal será criado em:

```text
build/SISTEMA
```

## 9. Executando o sistema

Primeiro, gere o arquivo sequencial inicial:

```bash
./build/GRAVASEQ
```

Depois, inicie o sistema:

```bash
./build/SISTEMA
```

O menu principal será apresentado com as opções disponíveis.

## 10. Estrutura do projeto

```text
SistemaProdutos-COBOL/
│
├── build/
│   └── Arquivos compilados
│
├── dados/
│   └── produtos.txt
│
├── sql/
│
├── src/
│   ├── ALTERA.cbl
│   ├── CONSULTA.cbl
│   ├── EXCLUI.cbl
│   ├── EXPORTA.cbl
│   ├── GRAVASEQ.cbl
│   ├── IMPORTA.cbl
│   ├── INCLUI.cbl
│   ├── LISTAIDX.cbl
│   └── MENU.cbl
│
└── .gitignore
```

## 11. Observações importantes

- O arquivo `dados/produtos.txt` contém os registros utilizados na importação inicial.
- O arquivo indexado é criado durante a exportação dos dados do PostgreSQL.
- A pasta `build` contém os executáveis e arquivos intermediários gerados durante a compilação.
- Os arquivos compilados não são enviados ao GitHub.
- O PostgreSQL precisa estar em execução para utilizar as funcionalidades de banco de dados.
- Os programas utilizam as configurações de conexão definidas no próprio código: banco `trabalho_cobol`, usuário `cobol_user`, senha `Cobol2026!` e porta `5433`.
- Os comandos de execução devem ser realizados a partir da pasta principal do projeto.

## 12. Repositório

GitHub:

https://github.com/Fabio-Vini/SistemaProdutos-COBOL
