#import "util.typ": *

#chapter("Solução Proposta", l: "solucao")

== Introdução

A solução é uma aplicação móvel de mensagens de texto para Android e iOS, cifrada de ponta a ponta com algoritmos pós-quânticos normalizados. Não exige conta nem número de telefone: a identidade de cada utilizador é um par de chaves gerado no próprio telemóvel, e os contactos são adicionados presencialmente por código QR. Face às soluções do @benchmarking, distingue-se pela autenticação pós-quântica (C1) e pela recuperação numa única ida e volta (C2).

Nesta fase, os elementos disponíveis são os seguintes:
- Repositório Git: #link("https://github.com/fabio-gravity/Projeto-TFC")[https://github.com/fabio-gravity/Projeto-TFC];
- Vídeo demonstrativo: não aplicável nesta entrega (previsto para a entrega final);
- Solução funcional: não aplicável nesta entrega.

As secções seguintes apresentam a arquitetura, os modelos de funcionamento, os _mockups_, as tecnologias, os ambientes de teste e de produção e as unidades curriculares mobilizadas.

== Arquitetura

A arquitetura (@fig-arq) separa três camadas. A interface, em React Native, é comum às duas plataformas. Toda a criptografia está num núcleo único em Rust, partilhado entre Android e iOS e exposto à interface através do UniFFI. O transporte fica atrás de uma interface abstrata que só recebe mensagens já cifradas e autenticadas (RNF-11), o que permite substituí-lo sem tocar no núcleo.

#figure(image("../figures/arch.png", width: 68%), caption: [Arquitetura da solução.]) <fig-arq>

O núcleo tem quatro componentes: a *identidade* (pares Ed25519 e ML-DSA-65), o *estabelecimento de sessão* híbrido e autenticado (C1), o *Double Ratchet* com reinjeção pós-quântica não fragmentada (C2) e o *armazenamento seguro*. Esta separação concentra a parte crítica num único código, testável isoladamente (RNF-16).

== Modelos relevantes

*Chaves de cada utilizador.* Cada utilizador tem uma identidade clássica (Ed25519) e uma identidade pós-quântica (ML-DSA-65) de longa duração, pré-chaves de troca X25519 + ML-KEM-768 renovadas periodicamente e chaves de _ratchet_ efémeras. As primitivas simétricas (ChaCha20-Poly1305, SHA-256, HKDF-SHA256) com chaves de 256 bits mantêm 128 bits de segurança face ao algoritmo de Grover.

*Adição de contacto.* Como as chaves pós-quânticas completas não cabem num código QR, o cartão de contacto transporta a chave Ed25519, as impressões digitais SHA-256 das chaves ML-DSA e ML-KEM e o pseudónimo, num total de cerca de 150 bytes. As chaves completas são obtidas depois pelo canal e validadas contra essas impressões digitais.

*Estabelecimento de sessão e recuperação.* A @fig-seq descreve a troca que concretiza as duas contribuições. A Alice obtém as pré-chaves do Bob, verifica-as contra as impressões digitais, combina um segredo X25519 com um segredo ML-KEM por HKDF sobre o _transcript_ e assina o _transcript_ com Ed25519 e ML-DSA-65 (C1). A assinatura ML-DSA é limitada ao estabelecimento de sessão: aplicada a cada mensagem, custaria 3 309 bytes por envio e destruiria a negabilidade. Depois, cada mensagem é cifrada com ChaCha20-Poly1305 com uma chave própria, apagada após uso, e a cada N mensagens uma chave ML-KEM-768 inteira é enviada e encapsulada na resposta, o que renova o segredo numa só ida e volta (C2). Qualquer falha de decifra leva a uma rejeição silenciosa.

#figure(image("../figures/seq.png", width: 92%), caption: [Diagrama de sequência do estabelecimento de sessão e da reinjeção pós-quântica.]) <fig-seq>

== Mockups e Story Boards

A @fig-mock apresenta os _mockups_ de baixa fidelidade dos três ecrãs principais: a lista de conversas, com o estado de verificação de cada contacto; a conversa, com um indicador discreto de proteção pós-quântica; e a adição de contacto, que mostra o código QR e a impressão digital do utilizador e permite ler o código de outra pessoa.

#figure(image("../figures/mock.png", width: 95%), caption: [_Mockups_: conversas, conversa e adição de contacto.]) <fig-mock>

A @fig-story apresenta o mapa aplicacional e a sequência de utilização típica (_storyboard_), desde o primeiro arranque até à primeira conversa. A criptografia fica invisível: o utilizador só vê o estado de verificação dos contactos e, quando necessário, o alerta de mudança de chave.

#figure(image("../figures/story.png", width: 85%), caption: [Mapa aplicacional e _storyboard_ da primeira utilização.]) <fig-story>

== Tecnologias e Ferramentas Utilizadas

A @tab-tec apresenta as tecnologias escolhidas e as alternativas consideradas.

#figure(
  tbl((1.2fr, 2fr, 1.5fr), ([Camada], [Escolha], [Alternativa considerada]),
    [Interface], [React Native (Android e iOS)], [Flutter; Kotlin e Swift nativos],
    [Núcleo criptográfico], [Rust, partilhado entre plataformas], [C com liboqs],
    [Ligação núcleo ↔ interface], [UniFFI (uniffi-bindgen-react-native)], [Interface C num módulo nativo],
    [Pós-quântico], [libcrux (ML-KEM verificado formalmente) e RustCrypto ml-dsa], [liboqs (crate oqs)],
    [Clássico], [RustCrypto: x25519-dalek, ed25519-dalek, chacha20poly1305], [libcrux],
    [Double Ratchet], [Implementação própria segundo a especificação do Signal @DoubleRatchet, com ratchet PQ não fragmentado], [libsignal apenas como referência],
    [Apagamento de segredos], [crate zeroize], [--],
    [Armazenamento], [SQLCipher; chave mestra no Android Keystore e no Keychain do iOS], [Armazenamento cifrado pelo núcleo],
    [Código QR], [ML Kit / ZXing (leitura); biblioteca React Native (geração)], [--],
    [Verificação formal], [ProVerif], [Tamarin],
    [Gestão do código], [Git e GitHub; integração contínua com os vetores de teste do NIST], [--],
  ),
  caption: [Tecnologias escolhidas e alternativas.],
) <tab-tec>

O Rust foi preferido ao C por garantir a segurança da memória sem perda de desempenho, o que elimina uma classe inteira de vulnerabilidades num componente crítico, e por permitir apagar os segredos da memória de forma fiável. A libsignal, também escrita em Rust, não é usada como base: o objetivo é construir um protocolo próprio com as duas contribuições, e não reutilizar o do Signal.

== Ambiente de testes e de Produção

*Ambiente de desenvolvimento e de testes.* Computador pessoal com a _toolchain_ Rust, Node.js e React Native, Android Studio (emulador e SDK) e Xcode para a compilação iOS. Os testes do núcleo correm com `cargo test` em integração contínua (GitHub Actions). Os testes de desempenho e de interoperabilidade são feitos em pelo menos um telemóvel Android e um iPhone reais. Um canal de transporte simulado (_mock_) em Rust permite reproduzir os ataques do modelo Dolev-Yao.

*Ambiente de produção.* A aplicação corre apenas nos telemóveis dos utilizadores: Android 10 (API 29) ou superior e iOS 16 ou superior (RNF-14). Não há servidor próprio a manter. Os recursos necessários são modestos: alguns megabytes de armazenamento para a aplicação e o histórico, e uma ligação à rede capaz de transportar mensagens de até 16 KB. O canal de transporte concreto é uma questão em aberto, a decidir sem alterar os pressupostos de segurança da @engenharia.

== Abrangência

O trabalho mobiliza conhecimentos de várias unidades curriculares da licenciatura:

- *Engenharia de Requisitos:* caderno de encargos, épicos, _user stories_, critérios de aceitação e priorização MoSCoW;
- *Interação Humano-Máquina:* _mockups_ e tornar a segurança compreensível sem exigir conhecimentos de criptografia;
- *Linguagens de Programação:* conceção modular do núcleo e da interface, testes automáticos;
- *Arquitetura de Computadores:* gestão da memória, representação dos dados em bytes e interface entre linguagens (FFI);
- *Matemática:* aritmética modular e álgebra sobre reticulados, na base do ML-KEM e do ML-DSA;
- *Estatística:* planeamento e análise das medições de desempenho (médias, dispersão, comparação entre variantes).
