#import "util.typ": *

#chapter("Benchmarking", l: "benchmarking")

Este capítulo compara a solução proposta com as aplicações de mensagens que já integram, ou anunciaram, criptografia pós-quântica.

== Soluções existentes

*Signal.* É a referência da área e o seu protocolo é também usado por outras aplicações. Desde 2023, o PQXDH combina o X25519 com o ML-KEM no estabelecimento de sessão, mas a autenticação continua clássica, como reconhece a especificação @PQXDH. Em 2025, o SPQR acrescentou um _ratchet_ pós-quântico; para manter as mensagens pequenas, o segredo é fragmentado e enviado ao longo de várias mensagens @SPQR @Auerbach25.

*iMessage (Apple PQ3).* Lançado em 2024, o PQ3 usa o Kyber-1024 no estabelecimento de chaves e o Kyber-768 num _ratchet_ pós-quântico periódico, executado cerca de uma vez a cada 50 mensagens e pelo menos uma vez a cada 7 dias. As mensagens são assinadas com ECDSA P-256, um algoritmo clássico; a Apple argumenta que a autenticação não pode ser atacada retroativamente @PQ3. O protocolo é fechado e exclusivo do ecossistema Apple.

*SimpleX Chat.* Desde a versão 5.6 (2024), acrescenta ao _double ratchet_ um mecanismo de encapsulamento baseado no sntrup761, executado em paralelo pelas duas partes, o que torna a recuperação após comprometimento resistente ao quântico. Não descreve autenticação pós-quântica @SimpleX24.

*Threema.* Anunciou em 2026 uma parceria com a IBM Research para integrar criptografia pós-quântica; à data deste relatório, não há calendário nem implementação pública @Threema26.

A @tab-bench resume a comparação. Um «x» indica que a solução tem a característica.

#figure(
  tbl((2.4fr, 1fr, 1fr, 1fr, 1fr, 1.2fr), ([Característica], [Signal], [iMessage PQ3], [SimpleX], [Threema], [Este trabalho]),
    [Estabelecimento de chaves pós-quântico], [x], [x], [x], [anunciado], [x],
    [Ratchet pós-quântico (recuperação)], [x (fragmentado)], [x (\~50 msg)], [x], [], [x],
    [Recuperação numa única ida e volta], [], [], [], [], [x (C2)],
    [Autenticação pós-quântica], [], [], [], [], [x (C1)],
    [Algoritmos normalizados pelo NIST (ML-KEM)], [x], [], [], [anunciado], [x],
    [Código aberto], [x], [], [x], [parcial], [x],
    [Sem conta nem número de telefone], [], [], [x], [x], [x],
    [Conversas de grupo e vários dispositivos], [x], [x], [x], [x], [],
  ),
  caption: [Comparação das soluções existentes com a solução proposta.],
) <tab-bench>

A comparação mostra que nenhuma solução existente combina autenticação pós-quântica com uma recuperação numa única ida e volta. A última linha lembra que o objetivo não é competir com estas aplicações em maturidade, mas demonstrar estas duas propriedades num protótipo funcional e medi-las.

== Proposta de inovação e mais-valias

A inovação está nas duas contribuições definidas no @problema. A *contribuição C1* acrescenta a autenticação pós-quântica que o PQXDH e o PQ3 deixam clássica, assinando o _transcript_ do estabelecimento de sessão com Ed25519 e ML-DSA-65; o custo em bytes e o efeito sobre a negabilidade serão medidos e documentados. A *contribuição C2* injeta um segredo ML-KEM completo numa só ida e volta, com uma cadência N configurável, o que permite medir o compromisso entre o tamanho das mensagens e a velocidade de recuperação.

Como mais-valias secundárias, a aplicação não exige conta nem número de telefone, a confiança entre contactos estabelece-se presencialmente por código QR e o núcleo criptográfico é partilhado entre Android e iOS, o que evita duas implementações diferentes da parte mais sensível.

== Identificação de oportunidade de negócio <negocio>

O mercado alvo são organizações com requisitos de confidencialidade a longo prazo (escritórios de advogados, redações, clínicas, administração pública) que terão de cumprir o calendário de transição do NIST até 2030--2035 @NISTIR8547. O modelo previsto é o de código aberto: a aplicação e o núcleo criptográfico são gratuitos, e o valor está na integração do núcleo Rust em produtos de terceiros, em auditorias e em versões empresariais com gestão centralizada de contactos. Esta análise será aprofundada na 2.ª entrega, com os resultados do inquérito.
