# DBRegister

![COBOL](https://img.shields.io/badge/Language-GnuCOBOL-00FF00?style=for-the-badge&logo=gnu&logoColor=white&labelColor=000000)
![Version](https://img.shields.io/badge/Version-0.9.1-00FFFF?style=for-the-badge&labelColor=000000)
![Storage](https://img.shields.io/badge/Storage-Indexed_COMP--3-00FF00?style=for-the-badge&labelColor=000000)
![Interface](https://img.shields.io/badge/UI-TUI_IBM_ISPF-00FFFF?style=for-the-badge&labelColor=000000)

> **Sistema modular de controle de estoque em COBOL puro**, projetado com foco em estabilidade, baixa latência, precisão financeira (`COMP-3`) e interface TUI robusta inspirada em painéis **IBM Mainframe 3270/ISPF**.

Desenvolvido por **David Ben — DBLS Enterprise**.

---

## Visão Geral

O **DBRegister** elimina dependências de bancos de dados externos e camadas pesadas ao utilizar o motor nativo de arquivos indexados do **GnuCOBOL** (`ORGANIZATION IS INDEXED`). Cada operação de leitura, escrita, atualização ou exclusão atua diretamente sobre registros binários persistentes em disco, mantendo ordenação automática por chave primária (`ID`) e resposta instantânea.

### Paleta e Interface (TUI Mainframe)
A interface roda sobre `ncurses` nativo com moldura fechada nas 4 bordas, códigos de painel (`PNL:DBL000`, `PNL:DBM001`, `PNL:DBE001–004`, `PNL:DBT005`), linha de comando `OPCAO ===>` no topo e painel lateral de status do ambiente:
- **Fundo:** Preto absoluto (`#000000` forçado via sequências ANSI OSC com restauração automática ao sair)
- **Contornos e Divisores:** Ciano
- **Títulos, Chaves e Menus:** Verde
- **Valores e Entradas:** Branco

---

## Funcionalidades

- **Autenticação Restrita:** Tela de login com validação em arquivo de configuração (`data/auth.cfg`), ocultação de senha (`SECURE`) e limite de 3 tentativas, sem criação aberta de usuários.
- **Gestão Completa de Estoque (CRUD):**
  - `[1]` **Novo Item:** Cadastro com validação prévia de entrada (`TEST-NUMVAL`) para ID, Nome, Quantidade e Valor Unitário.
  - `[2]` **Acessar Estoque:** Listagem paginada em grade com divisórias verticais (`|`), ordenada automaticamente por ID crescente, exibindo `ID`, `NOME`, `QTD`, `VALOR(R$)` e `TOTAL(R$)`.
  - `[3]` **Atualizar Item:** Busca direta por ID com exibição dos dados atuais e atualização seletiva de campos (`ENTER` mantém o valor anterior).
  - `[4]` **Deletar Item:** Busca por ID com confirmação explícita antes da remoção definitiva.
- **Controle de Versões (`[5]`):** Leitura dinâmica do changelog diretamente de `data/versoes.txt`.
- **DBTerminal (`[6]` — Beta: v0.5):** Console administrativo embutido para diagnóstico e comandos rápidos do sistema.

---

## DBTerminal (Beta: v0.5)

Console interativo próprio integrado ao núcleo do sistema:

| Comando | Descrição |
| :--- | :--- |
| `db help` | Lista todos os comandos disponíveis no DBTerminal |
| `db estoque` | Calcula e exibe em tempo real o total de SKUs, unidades e valor financeiro em `data/estoque.dat` |
| `db detalhes` | Exibe informações da versão do núcleo, storage e autoria |
| `limpar` | Limpa a área de saída do console |
| `sair` | Encerra o console e retorna ao menu principal |

---

## Arquitetura do Projeto

O sistema segue separação estrita entre ponto de entrada, dados, regras de negócio e comandos de usuário:

```text
DBRegister/
├── main.cbl                 # Ponto de entrada (Login, Menu Principal ISPF e orquestração)
├── dbregister               # Executável binário gerado pelo cobc (ignorado no Git)
├── data/
│   ├── auth.cfg.example     # Modelo de credenciais de acesso (CHAVE=VALOR)
│   ├── auth.cfg             # Credenciais locais (ignorado no Git)
│   ├── versoes.txt          # Histórico de atualizações do projeto
│   └── estoque.dat          # Banco binário indexado (gerado automaticamente)
├── logic/
│   ├── auth.cbl             # Módulo de autenticação
│   ├── estoque.cbl          # Módulo CRUD, grade de listagem e cálculos financeiros (COMP-3)
│   └── versoes.cbl          # Módulo leitor de changelog
└── comand/
    └── dbterminal.cbl       # Interpretador de comandos do DBTerminal
```

### Decisões Técnicas
- **Persistência Indexada (`estoque.dat`):** Uso de `ORGANIZATION IS INDEXED` com `ACCESS MODE IS DYNAMIC`, garantindo acesso direto por ID (`O(log n)`) e persistência imediata a cada transação.
- **Precisão Decimal (`COMP-3`):** Quantidades e valores monetários armazenados em *Packed Decimal*, evitando erros de arredondamento de ponto flutuante.
- **Configuração Leve (`auth.cfg`):** Leitura sequencial instantânea no formato `CHAVE=VALOR`, sem overhead de drivers externos e protegida via `.gitignore`.

---

## Como Compilar e Executar

### Pré-requisitos
- **GnuCOBOL (`cobc`)** instalado no ambiente Linux ou Windows.

### 1. Configurar Credenciais
Na raiz do projeto (`DBRegister/`), crie o arquivo local `data/auth.cfg` a partir do modelo:

```bash
cp data/auth.cfg.example data/auth.cfg
```

### 2. Compilação
Compile todos os módulos em um único executável estático:

```bash
cobc -x -free main.cbl logic/auth.cbl logic/estoque.cbl logic/versoes.cbl comand/dbterminal.cbl -o dbregister
```

*(No Windows, substitua `-o dbregister` por `-o dbregister.exe`.)*

### 3. Execução
Execute sempre a partir da raiz do projeto para manter o mapeamento relativo da pasta `data/`:

```bash
./dbregister
```

### Credenciais Padrão (`data/auth.cfg.example`)
- **Login:** `admin`
- **Senha:** `admin123`

---

## Histórico de Versões

- **`v0.1.0` (Início do Projeto):** Definição da arquitetura modular (`main`, `data`, `logic`, `comand`), protótipo de registros e testes iniciais de compilação no `cobc`.
- **`v0.1.5` (Testes Iniciais):** Adição do DBTerminal (`Beta: v0.5`), interface TUI padrão IBM, banco binário indexado com `COMP-3` e módulo de autenticação via `data/auth.cfg`.
- **`v0.9.1` (Atual):** Redesenho completo da interface para o padrão fechado IBM Mainframe (ISPF/3270) com códigos de painel e telemetria lateral, fundo 100% preto absoluto via ANSI OSC com restauração automática, tabela de estoque em grade com divisórias e alinhamento exato das colunas, novos comandos no DBTerminal (`db help`, `db estoque`, `db detalhes`) e padronização de credenciais com `data/auth.cfg.example`.

---

## Autor

**David Ben** — *DBLS Enterprise*
