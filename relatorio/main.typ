// Relatório Intercalar (1.ª entrega) — TFC DEISI 2026/27
// Modelo: mkuipers-ulusofona 0.3.3 (cópia local em template/), estrutura do Anexo A do regulamento 2026/27.
#import "template/lib.typ": *

#show: ulthesis.with(
  title: "Aplicação móvel de comunicação cifrada com algoritmos pós-quânticos",
  type: "Trabalho Final de Curso",
  subtype: "Relatório Intercalar – 1.ª Entrega",
  date: "Dezembro 2026",
  authors: (
    (name: "Fabio Farhat", number: "a22407696", course: "LEI"),
  ),
  supervisors: ("Rui Ribeiro",),
  lang: "pt",
  toc-depth: 2,
  glossary-data: yaml("glossary.yaml"),
  glossary-unused: true,
  abstract-pt: [
    Os computadores quânticos ameaçam a criptografia de chave pública que protege as aplicações de mensagens atuais: mensagens recolhidas hoje poderão ser decifradas no futuro. As aplicações mais avançadas começaram a integrar criptografia pós-quântica, mas a autenticação dos utilizadores continua a ser clássica e a recuperação após um comprometimento é repartida por várias mensagens.

    Este trabalho propõe uma aplicação móvel de mensagens, para Android e iOS, que usa os algoritmos pós-quânticos normalizados pelo NIST: o ML-KEM, para estabelecer chaves, e o ML-DSA, para autenticar os utilizadores. Cada mensagem é cifrada com uma chave própria, renovada continuamente por um mecanismo de _ratchet_.

    O trabalho reivindica duas contribuições face às soluções existentes: a autenticação pós-quântica da identidade dos interlocutores e a recuperação após um comprometimento numa única ida e volta de mensagens. A solução será validada quanto ao funcionamento, ao desempenho em telemóveis reais e às garantias de segurança.
  ],
  keywords-pt: ("criptografia pós-quântica", "mensagens cifradas", "ML-KEM", "ML-DSA", "aplicação móvel"),
  abstract-en: [
    Quantum computers threaten the public-key cryptography that protects today's messaging apps: messages harvested today could be decrypted in the future. The most advanced apps have started to adopt post-quantum cryptography, but user authentication remains classical and recovery from a compromise is spread over several messages.

    This project proposes a mobile messaging app, for Android and iOS, that uses the post-quantum algorithms standardised by NIST: ML-KEM for key establishment and ML-DSA for user authentication. Each message is encrypted with its own key, continuously renewed by a ratchet mechanism.

    The project claims two contributions over existing solutions: post-quantum authentication of the users' identities and recovery from a compromise in a single message round trip. The solution will be validated for correct operation, performance on real phones and security guarantees.
  ],
  keywords-en: ("post-quantum cryptography", "encrypted messaging", "ML-KEM", "ML-DSA", "mobile app"),
)

#include "chapters/cap1.typ"
#include "chapters/cap2.typ"
#include "chapters/cap3.typ"
#include "chapters/cap4.typ"
#include "chapters/cap5.typ"
#include "chapters/cap6.typ"
#include "chapters/cap7.typ"

#my-bibliography(bibliography("bibliography.yaml", style: "ieee", title: "Bibliografia"))

#show: appendices.with("Anexo")
#include "chapters/anexos.typ"
