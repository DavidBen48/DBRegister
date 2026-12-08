# DBRegister

![COBOL](https://img.shields.io/badge/Language-GnuCOBOL-00FF00?style=for-the-badge&logo=gnu&logoColor=white&labelColor=000000)
![Version](https://img.shields.io/badge/Version-0.1.5-00FFFF?style=for-the-badge&labelColor=000000)
![Storage](https://img.shields.io/badge/Storage-Indexed%20COMP--3-00FF00?style=for-the-badge&labelColor=000000)
![Interface](https://img.shields.io/badge/UI-TUI%20IBM%20Style-00FFFF?style=for-the-badge&labelColor=000000)

> **Sistema modular de controle de estoque em COBOL puro**, projetado com foco em estabilidade, baixa latência, precisão financeira (`COMP-3`) e interface TUI inspirada em terminais IBM 3270/ISPF modernizados.

Desenvolvido por **David Ben — DBLS Enterprise**.

---

## Visão Geral

O **DBRegister** elimina dependências de bancos de dados externos e camadas pesadas ao utilizar o motor nativo de arquivos indexados do **GnuCOBOL** (`ORGANIZATION IS INDEXED`). Cada operação de leitura, escrita, atualização ou exclusão atua diretamente sobre registros binários persistentes em disco, mantendo ordenação automática por chave primária (`ID`) e resposta instantânea.

### Paleta e Interface (TUI)
A interface roda sobre `ncurses` nativo com layout estático e alto contraste:
- **Fundo:** Preto
- **Contornos e Divisores:** Ciano
- **Títulos, Chaves e Menus:** Verde
- **Valores e Entradas:** Branco

---

## Funcionalidades

- **Autenticação Restrita:** Tela de login com validação em arquivo de configuração (`data/auth.cfg`), ocultação de senha (`SECURE`) e limite de 3 tentativas, sem criação aberta de usuários.
- **Gestão Completa de Estoque (CRUD):**
  - `[1]` **Novo Item:** Cadastro com validação prévia de entrada (`TEST-NUMVAL`) para ID, Nome, Quantidade e Valor Unitário.
  - `[2]` **Acessar Estoque:** Listagem paginada e automaticamente ordenada por ID crescente, com cálculo de subtotal por item.
  - `[3]` **Atualizar Item:** Busca direta por ID com exibição dos dados atuais e atualização seletiva de campos.
  - `[4]` **Deletar Item:** Busca por ID com confirmação explícita antes da remoção definitiva.
- **Controle de Versões (`[5]`):** Leitura dinâmica do changelog diretamente de `data/versoes.txt`.
- **DBTerminal (`[6]` — Beta: v0.5):** Console administrativo embutido para diagnóstico e comandos rápidos do sistema.

---

## DBTerminal (Beta: v0.5)

Console interativo próprio integrado ao núcleo do sistema:

| Comando | Descrição |
| :--- | :--- |
| `helpdb` | Lista todos os comandos disponíveis no DBTerminal |
| `statusdb` | Calcula em tempo real o total de SKUs, unidades e valor financeiro em `data/estoque.dat` |
| `verdb` | Exibe informações da versão do núcleo, storage e autoria |
| `limpar` | Limpa a área de saída do console |
| `sair` | Encerra o console e retorna ao menu principal |

---

## Arquitetura do Projeto

O sistema segue separação estrita entre ponto de entrada, dados, regras de negócio e comandos de usuário:

```text
DBRegister/
├── main.cbl                 # Ponto de entrada (Login, Menu Principal e orquestração)
├── dbregister               # Executável binário gerado pelo cobc
├── data/
│   ├── auth.cfg             # Credenciais de acesso (CHAVE=VALOR)
│   ├── versoes.txt          # Histórico de atualizações do projeto
│   └── estoque.dat          # Banco binário indexado (gerado automaticamente)
├── logic/
│   ├── auth.cbl             # Módulo de autenticação
│   ├── estoque.cbl          # Módulo CRUD e cálculos financeiros (COMP-3)
│   └── versoes.cbl          # Módulo leitor de changelog
└── comand/
    └── dbterminal.cbl       # Interpretador de comandos do DBTerminal
```

### Decisões Técnicas
- **Persistência Indexada (`estoque.dat`):** Uso de `ORGANIZATION IS INDEXED` com `ACCESS MODE IS DYNAMIC`, garantindo acesso direto por ID (`O(log n)`) e persistência imediata a cada transação.
- **Precisão Decimal (`COMP-3`):** Quantidades e valores monetários armazenados em *Packed Decimal*, evitando erros de arredondamento de ponto flutuante.
- **Configuração Leve (`auth.cfg`):** Leitura sequencial instantânea no formato `CHAVE=VALOR`, sem overhead de drivers externos.

---

## Como Compilar e Executar

### Pré-requisitos
- **GnuCOBOL (`cobc`)** instalado no ambiente Linux ou Windows.

### 1. Compilação
Na pasta raiz do projeto (`DBRegister/`), compile todos os módulos em um único executável estático:

```bash
cobc -x -free main.cbl logic/auth.cbl logic/estoque.cbl logic/versoes.cbl comand/dbterminal.cbl -o dbregister
```

*(No Windows, substitua `-o dbregister` por `-o dbregister.exe`.)*

### 2. Execução
Execute sempre a partir da raiz do projeto para manter o mapeamento relativo da pasta `data/`:

```bash
./dbregister
```

### Credenciais Padrão (`data/auth.cfg`)
- **Login:** `admin`
- **Senha:** `admin123`

---

## Histórico de Versões

- **`v0.1.5` (Atual — Testes Iniciais):** Adição do DBTerminal (`Beta: v0.5`), interface TUI padrão IBM, banco binário indexado com `COMP-3` e módulo de autenticação via `data/auth.cfg`.
- **`v0.1.0` (Início do Projeto):** Definição da arquitetura modular (`main`, `data`, `logic`, `comand`), protótipo de registros e testes iniciais de compilação no `cobc`.

---

## Autor

**David Ben** — *DBLS Enterprise*