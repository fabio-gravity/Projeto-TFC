#import "util.typ": *

#chapter("Identificação do Problema", l: "problema")

Este capítulo apresenta o contexto do trabalho, a motivação e o problema identificado, os objetivos propostos e a organização do presente documento.

== Enquadramento

As aplicações de mensagens instantâneas são hoje o principal meio de comunicação pessoal e profissional. Por elas passam conversas privadas, dados de saúde, informação financeira e decisões de trabalho. Para proteger este conteúdo, as aplicações mais usadas aplicam cifragem ponto a ponto: a mensagem é cifrada no telemóvel do remetente e só pode ser decifrada no telemóvel do destinatário.

Esta proteção assenta em criptografia de chave pública, cuja segurança depende de problemas matemáticos difíceis, como a fatorização de grandes números ou o logaritmo discreto. Em 1994, Peter Shor demonstrou que um computador quântico suficientemente potente resolveria estes dois problemas em tempo polinomial @Shor97. Os algoritmos RSA e de curvas elípticas, usados em praticamente todas as aplicações de mensagens, ficariam assim quebrados.

Para responder a esta ameaça, surgiu a criptografia pós-quântica: algoritmos que correm em computadores e telemóveis comuns, mas que assentam em problemas que nem um computador quântico consegue resolver de forma eficiente. Em agosto de 2024, o NIST (National Institute of Standards and Technology) publicou as primeiras normas deste tipo: o ML-KEM, para o estabelecimento de chaves @FIPS203, e o ML-DSA, para assinaturas digitais @FIPS204, ambos baseados em reticulados (_lattices_). Em outubro de 2026, o NIST publicou o plano de transição, que torna obsoletos os algoritmos vulneráveis ao quântico, como o RSA e as curvas elípticas, depois de 2030 e os proíbe depois de 2035 @NISTIR8547.

== Motivação e Identificação do Problema

Os computadores quânticos capazes de quebrar a criptografia atual ainda não existem, mas a ameaça já é real. Um atacante pode recolher hoje mensagens cifradas e guardá-las até dispor de um computador quântico capaz de as decifrar, um cenário conhecido como «recolher agora, decifrar depois» (_harvest now, decrypt later_). Conversas que devem permanecer confidenciais durante anos ficam, por isso, expostas desde já. O NIST lembra ainda que as transições criptográficas anteriores demoraram entre 10 e 20 anos @NISTIR8547, o que deixa pouca margem de espera. O tema reflete também o interesse do autor pela computação quântica e pela segurança informática.

As principais aplicações de mensagens começaram a integrar criptografia pós-quântica, mas de forma parcial. O caso mais avançado é o do Signal, cujo protocolo é também usado por outras aplicações. Em 2023, o Signal introduziu o protocolo PQXDH, que protege o estabelecimento do segredo partilhado com um mecanismo pós-quântico. A própria especificação reconhece, no entanto, que a autenticação mútua continua a depender do problema do logaritmo discreto @PQXDH, ou seja, de criptografia clássica. Um atacante com um computador quântico poderia, no futuro, falsificar a identidade de um utilizador e fazer-se passar por ele.

Um segundo problema diz respeito à recuperação após um comprometimento (_post-compromise security_). Se um atacante obtiver as chaves de um telemóvel, a conversa só volta a ficar protegida quando for introduzido um novo segredo que ele não conheça. Em outubro de 2025, o Signal acrescentou um _ratchet_ pós-quântico, o SPQR, para garantir esta propriedade @SPQR. Como as chaves pós-quânticas são muito maiores do que as clássicas, o SPQR divide cada novo segredo em fragmentos enviados ao longo de várias mensagens @Auerbach25. Durante esse intervalo, um atacante que tenha comprometido o telemóvel continua a conseguir ler a conversa.

O problema abordado neste trabalho resume-se assim numa pergunta: é possível construir uma aplicação móvel de mensagens em que o conteúdo e a identidade dos interlocutores estejam ambos protegidos contra computadores quânticos, e em que a conversa recupere de um comprometimento numa única troca de mensagens?

== Objetivos

O objetivo geral deste trabalho é desenvolver uma aplicação móvel de mensagens, para Android e iOS, cuja segurança resista a ataques de computadores quânticos, sem que o utilizador tenha de se preocupar com a criptografia. Este objetivo divide-se nos seguintes objetivos específicos:

- *O1* -- Estabelecer um segredo partilhado entre dois utilizadores com o ML-KEM;
- *O2* -- Autenticar a identidade dos utilizadores com assinaturas pós-quânticas ML-DSA;
- *O3* -- Cifrar cada mensagem com uma chave própria, renovada continuamente por um mecanismo de _ratchet_, de modo que o roubo de uma chave não exponha as mensagens anteriores;
- *O4* -- Desenvolver uma interface simples, comum a Android e iOS;
- *O5* -- Validar a solução quanto ao funcionamento entre dois telemóveis, ao desempenho em dispositivos reais (tempo de cifragem e tamanho das mensagens) e às garantias de segurança face às aplicações existentes.

Face às soluções existentes, o trabalho reivindica duas contribuições, que respondem diretamente aos dois problemas identificados:

- *C1 -- Autenticação pós-quântica:* ao contrário do PQXDH, a identidade dos interlocutores é também protegida contra computadores quânticos, através do ML-DSA;
- *C2 -- Recuperação pós-comprometimento numa única ida e volta:* um novo segredo ML-KEM completo é injetado no _ratchet_ numa só troca de mensagens, em vez de ser fragmentado por várias, o que reduz o tempo durante o qual um atacante pode ler a conversa.

== Repositório do Projeto

O código-fonte, a documentação e os elementos complementares deste trabalho são disponibilizados no repositório Git do projeto, associado à conta institucional do DEISI @DEISI26: #link("https://github.com/fabio-gravity/Projeto-TFC")[https://github.com/fabio-gravity/Projeto-TFC].

== Estrutura do Documento

O presente documento segue a estrutura definida no regulamento do TFC @DEISI26 e está organizado da seguinte forma:

- No @viabilidade é analisada a viabilidade e a pertinência do trabalho;
- No @benchmarking são apresentadas as soluções existentes, a proposta de inovação e a oportunidade de negócio;
- No @engenharia são levantados e estruturados os requisitos e apresentados os modelos (casos de uso, _user stories_, matriz de rastreio e arquitetura de dados);
- No @solucao é descrita a solução proposta: arquitetura, modelos, _mockups_, tecnologias, ambientes e abrangência;
- No @testes é apresentada uma versão preliminar do plano de testes e validação;
- No @planeamento são descritos o método de trabalho e o planeamento inicial;
- No Anexo A é apresentado o calendário de planeamento detalhado.

Os capítulos de Resultados e de Conclusão serão incluídos nas entregas seguintes, conforme o quadro de entregáveis do regulamento.
