#import "util.typ": *

#chapter("Calendário de planeamento", l: "anexo-calendario")

O regulamento pede, nas entregas intercalares, um anexo com o calendário de planeamento, para que o júri possa aferir o cumprimento do plano na entrega seguinte @DEISI26. A @tab-calendario detalha as tarefas do diagrama de Gantt (@fig-gantt), com o esforço estimado e as _user stories_ associadas.

#figure(
  tbl((2.4fr, 1.1fr, 1.1fr, 0.8fr, 1.4fr, 0.9fr), ([Tarefa], [Início], [Fim], [Esforço (h)], [Requisitos], [Estado]),
    [Definição do tema e estado da arte], [14/09/2026], [15/11/2026], [60], [--], [concluída],
    [Caderno de encargos e requisitos], [12/10/2026], [22/11/2026], [40], [todos], [concluída],
    [Introdução e apresentação (1.ª sessão)], [09/11/2026], [28/11/2026], [20], [--], [concluída],
    [1.ª entrega intercalar (relatório)], [30/11/2026], [13/12/2026], [30], [--], [em curso],
    [Protótipo do núcleo Rust (ML-KEM, ML-DSA)], [14/12/2026], [31/01/2027], [60], [US-01, US-03, US-11], [planeada],
    [Ligação Rust ↔ React Native (UniFFI)], [11/01/2027], [14/02/2027], [30], [RNF-14, RNF-16], [planeada],
    [Sessão híbrida autenticada (C1)], [01/02/2027], [21/03/2027], [70], [US-10 a US-15], [planeada],
    [Double Ratchet + ratchet PQ (C2)], [01/03/2027], [25/04/2027], [80], [US-16 a US-21], [planeada],
    [Interface, contactos QR, armazenamento], [15/03/2027], [16/05/2027], [70], [US-02 a US-09, US-22 a US-24], [planeada],
    [Verificação formal (ProVerif)], [12/04/2027], [30/05/2027], [40], [RNF-02, RNF-04], [planeada],
    [Testes adversariais e medições], [03/05/2027], [20/06/2027], [50], [T-01 a T-16], [planeada],
    [Relatório final e apresentação], [01/06/2027], [15/07/2027], [60], [--], [planeada],
  ),
  caption: [Calendário de planeamento detalhado.],
) <tab-calendario>

#counter(heading).update(0)
#heading(level: 1, numbering: none, outlined: true)[Glossário]

/ Comprometimento: situação em que um atacante obtém as chaves guardadas num telemóvel.
/ Double Ratchet: algoritmo que deriva uma chave nova para cada mensagem e renova periodicamente o segredo partilhado.
/ Encapsulamento (KEM): operação que gera um segredo aleatório e o «tranca» com a chave pública do destinatário; só este o pode recuperar.
/ Forward secrecy: propriedade que impede que o roubo das chaves atuais permita ler as mensagens anteriores.
/ Impressão digital: resumo SHA-256 de uma chave pública, usado para a verificar.
/ Modelo Dolev-Yao: modelo de atacante que controla totalmente a rede.
/ Negabilidade: propriedade que impede provar a terceiros quem escreveu uma mensagem.
/ Post-compromise security: capacidade de uma conversa voltar a ficar protegida depois de um comprometimento.
/ Pré-chave: chave pública publicada antecipadamente para que outros possam iniciar uma sessão com um utilizador desligado.
/ Reticulado (lattice): estrutura matemática em que assentam o ML-KEM e o ML-DSA.
/ Transcript: conjunto das mensagens trocadas no estabelecimento de sessão, assinado para as autenticar.
