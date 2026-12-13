#import "util.typ": *

#chapter("Viabilidade e Pertinência", l: "viabilidade")

Este capítulo demonstra que o problema identificado é relevante e que a solução proposta pode ser implementada e continuada para além do TFC.

== Pertinência

A pertinência do trabalho assenta em três factos documentados. Primeiro, a ameaça quântica sobre a criptografia de chave pública está estabelecida desde o algoritmo de Shor @Shor97, e as estimativas dos recursos necessários para a concretizar têm vindo a baixar: em 2025, Gidney estimou que uma chave RSA de 2048 bits poderia ser fatorizada em menos de uma semana com menos de um milhão de qubits ruidosos @Gidney25, quando estimativas anteriores apontavam para cerca de vinte milhões.

Segundo, as autoridades de normalização já fixaram prazos. O NIST publicou as normas ML-KEM e ML-DSA em 2024 @FIPS203 @FIPS204 e o calendário de transição que torna os algoritmos clássicos obsoletos depois de 2030 e proibidos depois de 2035 @NISTIR8547. Qualquer aplicação que proteja comunicações com valor a longo prazo tem, portanto, de migrar.

Terceiro, os próprios fabricantes reconhecem o problema e estão a reagir: o Signal, a Apple, a SimpleX e a Threema anunciaram ou implementaram mecanismos pós-quânticos entre 2023 e 2026 (@benchmarking). Nenhuma destas soluções, porém, oferece ao mesmo tempo autenticação pós-quântica e recuperação pós-comprometimento numa única ida e volta, o que deixa espaço para a contribuição deste trabalho.

O impacto esperado dirige-se, em primeiro lugar, às pessoas cujas conversas têm de permanecer confidenciais durante muitos anos: jornalistas e as suas fontes, advogados, profissionais de saúde, ativistas e empresas que trocam informação estratégica. Para validar esta perceção junto de terceiros, está previsto um inquérito de pertinência a potenciais utilizadores no início do 2.º semestre; o questionário e os resultados serão incluídos em anexo na 2.ª entrega.

== Viabilidade

=== Viabilidade técnica

Os blocos criptográficos necessários já existem em bibliotecas reconhecidas e não terão de ser programados à mão (RNF-08). Em Rust, a biblioteca libcrux oferece uma implementação do ML-KEM verificada formalmente @libcrux, e o projeto RustCrypto oferece o ML-DSA, o X25519, o Ed25519 e o ChaCha20-Poly1305. O próprio ecossistema móvel começa a suportar estes algoritmos: desde o iOS 26, o Apple CryptoKit disponibiliza o ML-KEM-768 e o ML-DSA-65 aos programadores @AppleQS. O tamanho dos objetos pós-quânticos é fixado pelas normas e é compatível com mensagens de alguns kilobytes (@tab-tamanhos).

#figure(
  tbl((2fr, 1fr, 1fr), ([Objeto], [Algoritmo], [Tamanho]),
    [Chave pública de encapsulamento], [ML-KEM-768], [1 184 bytes],
    [Texto cifrado (encapsulamento)], [ML-KEM-768], [1 088 bytes],
    [Chave pública de verificação], [ML-DSA-65], [1 952 bytes],
    [Assinatura], [ML-DSA-65], [3 309 bytes],
  ),
  caption: [Tamanho dos objetos pós-quânticos usados (FIPS 203 e FIPS 204).],
) <tab-tamanhos>

Estes tamanhos confirmam que uma reinjeção ML-KEM completa (cerca de 2,3 KB por ida e volta) cabe numa mensagem de 16 KB (RNF-13), o que torna a contribuição C2 exequível. Também justificam a decisão de não assinar cada mensagem com o ML-DSA, mas apenas o estabelecimento de sessão.

=== Investigação em curso sobre a segurança do ML-KEM e do ML-DSA <investigacao-seguranca>

O ML-KEM e o ML-DSA são normas recentes e continuam a ser objeto de investigação ativa pela comunidade científica. Os trabalhos publicados até à data não põem em causa os problemas matemáticos em que estes algoritmos assentam (_Module Learning With Errors_); incidem sobretudo sobre as suas *implementações*:

- *Ataques temporais em software.* Em 2024, a vulnerabilidade KyberSlash mostrou que várias implementações do Kyber, incluindo o código de referência oficial, faziam divisões cujo tempo de execução dependia de dados secretos, o que permitia recuperar a chave secreta. As bibliotecas afetadas foram rapidamente corrigidas. A falha foi detetada, em parte, durante o desenvolvimento de uma implementação em Rust verificada formalmente @KyberSlash, a mesma família de bibliotecas escolhida para este trabalho @libcrux.
- *Ataques físicos (canais laterais).* Medindo o consumo de energia ou as emissões eletromagnéticas de um circuito, foram demonstradas recuperações da chave em aceleradores de _hardware_ do ML-KEM @AdamsBridge26 e em implementações do ML-DSA, mesmo protegidas por mascaramento @MLDSAFusion26. Estes ataques exigem acesso físico ao dispositivo e equipamento de medição.
- *Diversificação das normas.* Em março de 2025, o NIST selecionou o HQC, baseado em códigos corretores de erros e não em reticulados, como algoritmo de reserva caso venha a ser descoberta uma fraqueza no ML-KEM; o ML-KEM continua a ser a escolha recomendada @HQC25.

*Impacto no trabalho atual.* Nenhum destes resultados afeta o trabalho desenvolvido nesta fase, por três razões. Primeiro, a 1.ª entrega cobre a especificação e a modelação, e não uma implementação. Segundo, a solução já prevê as medidas que respondem a estes riscos: apenas bibliotecas reconhecidas e mantidas, sem primitivas programadas à mão (RNF-08), e o modo híbrido X25519 + ML-KEM e Ed25519 + ML-DSA (RNF-07), em que um atacante teria de quebrar os dois algoritmos. Terceiro, os ataques físicos visam sobretudo circuitos dedicados e sistemas embarcados acessíveis ao atacante, e não o modelo de ameaça definido na @engenharia, centrado no canal de comunicação.

*Evolução prevista.* Esta investigação será acompanhada ao longo do TFC. Qualquer melhoria que dela resulte poderá ser integrada na fase seguinte, nomeadamente: atualização das bibliotecas criptográficas, testes automáticos de tempo constante sobre o núcleo Rust e avaliação do HQC como terceira componente do modo híbrido.

=== Viabilidade económica

O projeto não requer investimento: todas as bibliotecas e ferramentas são de código aberto, o desenvolvimento faz-se num computador pessoal e os testes usam telemóveis Android e iOS já disponíveis. A aplicação não depende de nenhum servidor próprio, pelo que não há custos de alojamento a suportar depois do TFC. A continuidade do projeto é discutida na @negocio.

=== Viabilidade social

A aceitação da solução depende sobretudo da facilidade de uso: a criptografia tem de ser invisível, e a única ação pedida ao utilizador é a leitura de um código QR para adicionar um contacto (RNF-15). A aplicação não exige conta nem número de telefone, o que responde a uma preocupação frequente de quem procura privacidade. A aceitação será avaliada pelo inquérito previsto e, na fase de testes, por testes de usabilidade com utilizadores (@testes).

=== Alinhamento com os Objetivos de Desenvolvimento Sustentável

O projeto alinha-se com dois Objetivos de Desenvolvimento Sustentável das Nações Unidas @ODS:

- *ODS 9 -- Indústria, inovação e infraestruturas:* contribui para a transição das comunicações digitais para algoritmos resistentes ao quântico, reforçando a resiliência de uma infraestrutura de uso diário;
- *ODS 16 -- Paz, justiça e instituições eficazes (meta 16.10):* protege a confidencialidade das comunicações de jornalistas, advogados e ativistas, contribuindo para a proteção das liberdades fundamentais.

=== Continuidade após o TFC

O núcleo criptográfico em Rust é independente da interface e pode ser reutilizado como biblioteca por outras aplicações. Publicado em código aberto, pode ser continuado pela comunidade, auditado por terceiros e evoluir para conversas de grupo ou vários dispositivos, que ficam fora do âmbito deste TFC.
