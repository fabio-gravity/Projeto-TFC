# Aplicação móvel de comunicação cifrada com algoritmos pós-quânticos

Trabalho Final de Curso (TFC) · Licenciatura em Engenharia Informática · DEISI, Universidade Lusófona · 2026/27

- **Autor:** Fabio Farhat (a22407696)
- **Orientador:** Rui Ribeiro

## Sobre o projeto

Aplicação móvel de mensagens de texto, para Android e iOS, cifrada de ponta a ponta com algoritmos pós-quânticos normalizados pelo NIST:

- **ML-KEM-768** (FIPS 203), para estabelecer chaves;
- **ML-DSA-65** (FIPS 204), para autenticar os utilizadores.

Os computadores quânticos vão quebrar a criptografia de chave pública usada hoje pelas aplicações de mensagens (RSA, curvas elípticas). Um atacante já pode recolher mensagens cifradas hoje e decifrá-las mais tarde («harvest now, decrypt later»).

A aplicação não exige conta nem número de telefone. A identidade de cada utilizador é um par de chaves gerado no próprio telemóvel, e os contactos são adicionados presencialmente por código QR.

## Contribuições

As aplicações mais avançadas (Signal, iMessage PQ3) já protegem o conteúdo das mensagens contra o quântico, mas de forma parcial. Este trabalho reivindica duas contribuições:

| | Contribuição | Limitação atual |
| --- | --- | --- |
| **C1** | **Autenticação pós-quântica**: o estabelecimento de sessão é assinado com Ed25519 **e** ML-DSA-65 | No PQXDH do Signal, a autenticação continua clássica |
| **C2** | **Recuperação após comprometimento numa única ida e volta**: uma chave ML-KEM-768 inteira é reinjetada no *ratchet* | O SPQR do Signal fragmenta o novo segredo por várias mensagens |

## Arquitetura

```
┌─────────────────────────────────────────────┐
│  Interface React Native (Android e iOS)     │
├─────────────────────────────────────────────┤
│  Ligação UniFFI                             │
├─────────────────────────────────────────────┤
│  Núcleo criptográfico em Rust               │
│  · Identidade: Ed25519 + ML-DSA-65          │
│  · Sessão híbrida: X25519 + ML-KEM-768 (C1) │
│  · Double Ratchet + ratchet PQ (C2)         │
│  · Armazenamento: SQLCipher + Keystore      │
├─────────────────────────────────────────────┤
│  Interface de transporte abstrata           │
└─────────────────────────────────────────────┘
               ▲  mensagens já cifradas
               ▼
     Canal não fiável (modelo Dolev-Yao)
```

O canal de transporte é considerado hostil: toda a segurança assenta no protocolo da aplicação.

## Tecnologias

| Camada | Tecnologia |
| --- | --- |
| Interface | React Native |
| Núcleo criptográfico | Rust |
| Ligação núcleo ↔ interface | UniFFI (uniffi-bindgen-react-native) |
| Pós-quântico | libcrux (ML-KEM), RustCrypto `ml-dsa` |
| Clássico | RustCrypto: `x25519-dalek`, `ed25519-dalek`, `chacha20poly1305` |
| Armazenamento | SQLCipher, Android Keystore, Keychain do iOS |
| Verificação formal | ProVerif |

## Estado

| Fase | Estado |
| --- | --- |
| Tema, estado da arte e caderno de encargos | Concluído |
| 1.ª entrega intercalar (especificação e modelação) | Concluído (dezembro de 2026) |
| Núcleo Rust (ML-KEM, ML-DSA) | Previsto: dezembro de 2026 a janeiro de 2027 |
| Contribuição C1 | Previsto: fevereiro a março de 2027 |
| Contribuição C2 | Previsto: março a abril de 2027 |
| Interface, verificação formal, testes e medições | Previsto: março a junho de 2027 |
| Relatório final | Previsto: julho de 2027 |

## Estrutura do repositório

```
docs/
  relatorio/          Relatório do TFC (Typst)
```

As pastas do código (núcleo Rust e aplicação React Native) serão acrescentadas no 2.º semestre.

## Compilar o relatório

O relatório está escrito em [Typst](https://typst.app), com o modelo `mkuipers-ulusofona` (incluído na pasta `template/`).

**No VS Code:** instalar a extensão *Tinymist Typst*, abrir `main.typ` e executar *Typst: Pin the Main File to the Currently Opened Document*. A pré-visualização abre-se com `Ctrl+K V`.

**Na linha de comandos:**

```bash
cd docs/relatorio
typst compile main.typ
```

## Ligações

- Repositório original: https://github.com/fabio-gravity/Projeto-TFC
- Fork na organização DEISI: *a acrescentar*
- Vídeo de demonstração: *a acrescentar*