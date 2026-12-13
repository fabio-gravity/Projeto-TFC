#import "util.typ": *

#chapter("Engenharia", l: "engenharia")

Este capítulo especifica o que a aplicação deve fazer. Resulta do caderno de encargos elaborado no 1.º semestre e organiza os requisitos de forma hierárquica, ligando-os aos objetivos, aos casos de uso e aos testes previstos.

== Levantamento e análise dos Requisitos

=== Objetivos, Fatores Críticos de Sucesso e Enumeração Estruturada de Requisitos

*Objetivos.* Os requisitos derivam dos cinco objetivos específicos (O1 a O5) e das duas contribuições (C1 e C2) definidos no @problema.

*Âmbito.* Estão incluídos: conversas de texto entre duas pessoas; adição de contacto por código QR presencialmente, ou por ligação de convite verificada depois; autenticação mútua pós-quântica; _ratchet_ pós-quântico não fragmentado; histórico cifrado guardado apenas no telemóvel; Android e iOS com um núcleo criptográfico partilhado. Ficam fora do âmbito: o sistema de transporte das mensagens (tratado como uma interface abstrata), as conversas de grupo, a sincronização entre vários dispositivos, as chamadas de áudio e vídeo e as notificações _push_.

*Pressupostos sobre o canal.* O canal de transporte é considerado hostil por hipótese (modelo Dolev-Yao): pode ler, apagar, modificar, repetir, reordenar e injetar mensagens, e substituir uma chave pública. Toda a segurança assenta no protocolo da aplicação; a interface de transporte só tem de entregar mensagens opacas de pelo menos 16 KB, eventualmente em diferido, e disponibilizar um pacote de pré-chaves por utilizador.

*Atores.* O *utilizador* cria a sua identidade, adiciona contactos e troca mensagens; o *contacto* é outro utilizador da aplicação; o *canal de transporte* encaminha mensagens cifradas e pré-chaves sem ser fiável; o *atacante ativo* controla o canal; o *atacante quântico futuro* recolhe hoje as mensagens para as decifrar mais tarde.

*Fatores críticos de sucesso.* A @tab-fcs identifica as condições sem as quais o trabalho não atinge os objetivos.

#figure(
  tbl((0.6fr, 2.2fr, 2.2fr), ([ID], [Fator crítico de sucesso], [Como é garantido]),
    [FCS-1], [Correção criptográfica], [Apenas bibliotecas reconhecidas (RNF-08); vetores de teste do NIST em integração contínua],
    [FCS-2], [Prova das contribuições C1 e C2], [Verificação formal em ProVerif e medição da recuperação (T-07, T-11)],
    [FCS-3], [Desempenho aceitável num telemóvel], [Limites de 50 ms e 16 KB por mensagem (RNF-12, RNF-13), medidos em dispositivos reais],
    [FCS-4], [Funcionamento em Android e iOS], [Núcleo Rust único; teste de interoperabilidade (RNF-14)],
    [FCS-5], [Usabilidade da adição de contacto], [Cartão QR ≤ 500 bytes; adição em menos de 30 s (RNF-06, RNF-15)],
    [FCS-6], [Cumprimento do calendário], [Núcleo criptográfico antes da interface; riscos acompanhados (@planeamento)],
  ),
  caption: [Fatores críticos de sucesso.],
) <tab-fcs>

*Enumeração estruturada.* Os requisitos funcionais estão descritos como _user stories_ (US-01 a US-24) e os não funcionais como RNF-01 a RNF-16. A prioridade segue o método MoSCoW (M = _Must_, S = _Should_, C = _Could_). A @tab-rnf enumera os requisitos não funcionais; as _user stories_ são enumeradas na @user-stories.

#figure(
  tbl((0.8fr, 1fr, 2fr, 2.4fr, 0.5fr), ([ID], [Tipo], [Requisito], [Critério de aceitação], [Prio.]),
    [RNF-01], [Segurança], [Nível NIST 3, no mínimo], [ML-KEM-768 e ML-DSA-65], [M],
    [RNF-02], [Segurança], [Autenticação resistente a um adversário quântico ativo (C1)], [Nenhuma propriedade de autenticação depende só do logaritmo discreto; provado em ProVerif], [M],
    [RNF-03], [Segurança], [Recuperação rápida após comprometimento (C2)], [Segredo PQ renovado numa ida e volta, sem fragmentação], [M],
    [RNF-04], [Privacidade], [Negabilidade documentada, nunca presumida], [Alcance da negabilidade definido e verificado formalmente], [S],
    [RNF-05], [Segurança], [Adição de contacto resistente à substituição de chave], [Chaves validadas contra a impressão digital lida; chave substituída rejeitada], [M],
    [RNF-06], [Usabilidade], [Cartão de contacto num QR fiável], [≤ 500 bytes; leitura à primeira com iluminação normal], [M],
    [RNF-07], [Segurança], [Modo híbrido clássico + PQ], [Segredo depende de X25519 e de ML-KEM], [M],
    [RNF-08], [Segurança], [Nenhuma primitiva programada à mão], [Revisão de código: apenas bibliotecas reconhecidas], [M],
    [RNF-09], [Segurança], [Chaves privadas nunca em claro], [Cifradas por chave do Android Keystore / Keychain do iOS], [M],
    [RNF-10], [Segurança], [Nada sensível nos logs], [Auditoria dos logs em debug e release], [M],
    [RNF-11], [Segurança], [Segurança independente do canal], [Mensagem cifrada e autenticada antes do transporte], [M],
    [RNF-12], [Desempenho], [Cifra fluida], [< 50 ms acrescentados por mensagem], [M],
    [RNF-13], [Desempenho], [Tamanho das mensagens limitado], [< 16 KB, incluindo a reinjeção PQ], [M],
    [RNF-14], [Compatibilidade], [Android e iOS recentes], [Android 10+ e iOS 16+; interoperabilidade testada], [M],
    [RNF-15], [Usabilidade], [Adição de contacto simples], [< 30 s por leitura de QR], [S],
    [RNF-16], [Manutenibilidade], [Camadas isoladas e testadas], [Transporte substituível; cobertura ≥ 80 % do núcleo], [S],
  ),
  caption: [Requisitos não funcionais.],
) <tab-rnf>

=== Estruturação hierárquica de requisitos: Macro, Mezzo e Micro

Os requisitos funcionais estão organizados em três níveis: 7 épicos (nível *macro*), 30 funcionalidades (nível *mezzo*) e 24 _user stories_ (nível *micro*). A @tab-hier apresenta a hierarquia completa.

#figure(
  tbl((1.4fr, 2.6fr, 1.3fr), ([Macro (épico)], [Mezzo (funcionalidades)], [Micro (_user stories_)]),
    [E1 Identidade e chaves (M)], [F1.1 Criação de identidade; F1.2 Impressão digital; F1.3 Cópia de segurança], [US-01 a US-04],
    [E2 Contactos e confiança (M)], [F2.1 Adição por QR; F2.2 Verificação; F2.3 Mudança de chave; F2.4 Gestão], [US-05 a US-09],
    [E3 Handshake PQ assíncrono (M) -- C1], [F3.1 Pré-chaves assinadas; F3.2 Troca híbrida; F3.3 Antirrepetição; F3.4 Autenticação PQ; F3.5 Controlo da negabilidade; F3.6 Limitação dos danos], [US-10 a US-15],
    [E4 Mensagens cifradas (M) -- C2], [F4.1 Cifra; F4.2 Double Ratchet; F4.3 Ratchet PQ não fragmentado; F4.4 Cadência configurável; F4.5 Fora de ordem; F4.6 Confirmações], [US-16 a US-21],
    [E5 Armazenamento seguro (M)], [F5.1 Cofre de chaves; F5.2 Histórico cifrado; F5.3 Apagamento], [US-22 a US-24],
    [E6 Experiência do utilizador (S)], [F6.1 Indicadores de segurança; F6.2 Onboarding; F6.3 Bloqueio biométrico], [apoia-se em US-07, US-21, US-22],
    [E7 Avaliação e verificação (M)], [F7.1 Verificação formal; F7.2 Medição da recuperação; F7.3 Banco de medições; F7.4 Testes adversariais; F7.5 Conformidade NIST], [requisitos técnicos (@testes)],
  ),
  caption: [Hierarquia de requisitos: épicos, funcionalidades e _user stories_.],
) <tab-hier>

=== Critérios de aceitação

Cada _user story_ tem critérios de aceitação verificáveis, que serão validados pelos casos de teste do @testes (@tab-criterios). Os critérios dos requisitos não funcionais constam da @tab-rnf.

#figure(
  tbl((0.6fr, 3fr), ([ID], [Critérios de aceitação]),
    [US-01], [Pares Ed25519 + ML-DSA-65 gerados localmente; nenhuma chamada de rede],
    [US-02], [Pseudónimo de 3 a 30 caracteres, editável],
    [US-03], [Impressão digital SHA-256 mostrada em grupos de algarismos e em código QR],
    [US-04], [Ficheiro cifrado (Argon2id + ChaCha20-Poly1305); restauro testado],
    [US-05], [QR com chave Ed25519, impressões digitais PQ e pseudónimo (\~150 bytes); chaves completas validadas contra as impressões digitais; adição em < 30 s],
    [US-06], [Pedido de contacto cifrado; contacto registado nos dois telemóveis após aceitação],
    [US-07], [Impressões digitais comparadas por QR; distintivo «verificado» visível],
    [US-08], [Envio bloqueado e alerta mostrado até à aceitação das novas chaves],
    [US-09], [Chaves e sessões apagadas; mensagens do contacto ignoradas],
    [US-10], [Pré-chaves ML-KEM-768 + X25519 assinadas em Ed25519 + ML-DSA-65; rotação periódica; pré-chave de último recurso],
    [US-11], [Segredo derivado por HKDF sobre o _transcript_; testes com os vetores do NIST],
    [US-12], [Pré-chaves de uso único apagadas após uso; identificadores de sessão únicos; mensagem repetida rejeitada],
    [US-13], [_Transcript_ autenticado por Ed25519 *e* ML-DSA-65; sessão recusada se uma das verificações falhar],
    [US-14], [Duas variantes comparadas (assinatura de identidade vs. autenticação negável por KEM); custo em bytes medido],
    [US-15], [Chaves efémeras de uso único; alcance do comprometimento de uma pré-chave documentado e testado],
    [US-16], [Cifra ChaCha20-Poly1305; mensagem modificada rejeitada],
    [US-17], [Nova chave por mensagem; chaves antigas apagadas],
    [US-18], [Chave ML-KEM-768 e encapsulamento transmitidos inteiros; recuperação numa ida e volta],
    [US-19], [Parâmetro N configurável; tamanho e tempo medidos para vários valores de N],
    [US-20], [Chaves saltadas guardadas (máx. 1 000); duplicados ignorados; ordem correta],
    [US-21], [Confirmação cifrada como uma mensagem; estado «recebida» mostrado],
    [US-22], [Chaves cifradas por chave do Keystore / Keychain; desbloqueio biométrico ou por código],
    [US-23], [Base de dados SQLCipher; ficheiro ilegível se extraído],
    [US-24], [Dados e chaves associados apagados; ação confirmada],
  ),
  caption: [Critérios de aceitação das _user stories_.],
) <tab-criterios>

== Modelos relevantes

=== Use Cases

A @fig-uc apresenta os casos de uso da aplicação. O utilizador é o único ator humano; o canal de transporte intervém na adição de contacto e na troca de mensagens.

#figure(image("../figures/uc.png", width: 72%), caption: [Diagrama de casos de uso.]) <fig-uc>

Os dois casos de uso centrais são descritos em detalhe:

*UC-03 -- Adicionar contacto por QR.* _Pré-condição:_ os dois utilizadores têm uma identidade criada e estão no mesmo local. _Fluxo principal:_ (1) a Alice abre «Adicionar contacto» e lê o QR do Bob; (2) a aplicação obtém pelo canal as chaves completas do Bob; (3) verifica-as contra as impressões digitais lidas; (4) envia um pedido de contacto cifrado; (5) após aceitação, o contacto fica registado como verificado nos dois telemóveis. _Fluxo alternativo:_ se uma chave não corresponder à impressão digital, a adição é recusada e o utilizador é alertado (RNF-05). _Requisitos:_ US-05, US-06, US-07.

*UC-05 -- Enviar mensagem cifrada.* _Pré-condição:_ contacto adicionado. _Fluxo principal:_ (1) o utilizador escreve a mensagem; (2) se não existir sessão, o núcleo executa o estabelecimento de sessão híbrido e autenticado (@fig-seq); (3) a mensagem é cifrada com a chave seguinte do _ratchet_; (4) a cada N mensagens, o cabeçalho leva uma chave ML-KEM-768 inteira; (5) a mensagem cifrada é entregue à interface de transporte. _Fluxo alternativo:_ se as chaves do contacto tiverem mudado, o envio é bloqueado até o utilizador aceitar as novas chaves (UC-07). _Requisitos:_ US-11, US-13, US-16 a US-19.

=== User Stories <user-stories>

A @tab-us enumera as _user stories_, com a respetiva prioridade. As que concretizam as contribuições estão assinaladas.

#figure(
  tbl((0.6fr, 3.4fr, 0.5fr), ([ID], [User story], [Prio.]),
    [US-01], [Como utilizador, quero que seja gerada uma identidade no primeiro arranque, para poder comunicar sem criar conta], [M],
    [US-02], [Como utilizador, quero escolher um pseudónimo, para que os meus contactos me reconheçam], [M],
    [US-03], [Como utilizador, quero ver a impressão digital da minha chave, para a comparar com um contacto], [M],
    [US-04], [Como utilizador, quero exportar a minha identidade cifrada com uma palavra-passe, para a restaurar num telemóvel novo], [C],
    [US-05], [Como utilizador, quero ler o código QR de um amigo, para o adicionar aos meus contactos], [M],
    [US-06], [Como utilizador, quero que a adição seja mútua, para que possamos escrever-nos um ao outro], [M],
    [US-07], [Como utilizador, quero marcar um contacto como verificado, para saber que as suas chaves são autênticas], [M],
    [US-08], [Como utilizador, quero ser alertado se as chaves de um contacto mudarem, para detetar uma usurpação], [M],
    [US-09], [Como utilizador, quero apagar ou bloquear um contacto, para deixar de receber as suas mensagens], [S],
    [US-10], [Como utilizador, quero disponibilizar pré-chaves assinadas, para que possam iniciar uma conversa comigo quando estou desligado], [M],
    [US-11], [Como utilizador, quero que a chave de sessão combine X25519 e ML-KEM-768, para estar protegido mesmo que um algoritmo seja quebrado], [M],
    [US-12], [Como utilizador, quero que uma mensagem inicial repetida seja rejeitada, para evitar uma sessão falsa], [M],
    [*US-13 (C1)*], [Como utilizador, quero ter a certeza da identidade do meu interlocutor mesmo perante um adversário quântico ativo, para que ninguém possa usurpar um contacto], [M],
    [*US-14 (C1)*], [Como utilizador, quero saber o que a assinatura das minhas mensagens iniciais revela, para conhecer o preço desta proteção], [S],
    [*US-15 (C1)*], [Como utilizador, quero que o comprometimento de uma pré-chave não abra todas as minhas sessões, para conter o incidente], [S],
    [US-16], [Como utilizador, quero enviar uma mensagem de texto cifrada, para que só o meu contacto a possa ler], [M],
    [US-17], [Como utilizador, quero que uma chave roubada não decifre as minhas mensagens antigas, para proteger o meu histórico], [M],
    [*US-18 (C2)*], [Como utilizador, quero que a proteção pós-quântica se renove por completo numa só troca, para que a conversa volte a ser segura o mais depressa possível após um comprometimento], [M],
    [*US-19 (C2)*], [Como avaliador, quero ajustar a frequência da reinjeção pós-quântica, para medir o compromisso entre o tamanho das mensagens e a velocidade de recuperação], [M],
    [US-20], [Como utilizador, quero que as mensagens fora de ordem ou duplicadas sejam bem apresentadas, para não perder nada], [M],
    [US-21], [Como utilizador, quero saber se a minha mensagem foi recebida pelo meu contacto], [S],
    [US-22], [Como utilizador, quero que as minhas chaves estejam protegidas se o telemóvel for roubado, para que ninguém possa usurpar a minha identidade], [M],
    [US-23], [Como utilizador, quero que o meu histórico esteja cifrado no telemóvel, para que fique ilegível fora da aplicação], [M],
    [US-24], [Como utilizador, quero apagar uma conversa ou todos os meus dados, para não deixar rasto], [S],
  ),
  caption: [_User stories_.],
) <tab-us>

=== Matriz de rastreio (Traceability Matrix)

A @tab-rastreio liga cada requisito ao objetivo ou contribuição de que decorre, ao caso de uso que o concretiza e ao caso de teste que o valida (@testes).

#figure(
  tbl((1.3fr, 0.9fr, 1fr, 1fr, 1fr), ([Requisito], [Épico], [Objetivo], [Caso de uso], [Caso de teste]),
    [US-01, US-02], [E1], [O2, O4], [UC-01], [T-01],
    [US-03, RNF-06], [E1], [O2], [UC-02], [T-02],
    [US-04], [E1], [O4], [UC-09], [--],
    [US-05, US-06, RNF-15], [E2], [O2, O4], [UC-03], [T-02, T-16],
    [US-07], [E2], [O2], [UC-04], [T-02],
    [US-08, RNF-05], [E2], [O2], [UC-07], [T-03],
    [US-09, US-24], [E2, E5], [O4], [UC-08], [--],
    [US-10, US-11, RNF-01, RNF-07], [E3], [O1], [UC-05], [T-04],
    [US-12], [E3], [O1], [UC-05, UC-06], [T-05],
    [US-13, RNF-02], [E3], [O2, C1], [UC-05, UC-06], [T-06, T-07],
    [US-14, US-15, RNF-04], [E3], [C1], [UC-05], [T-07, T-08],
    [US-16, RNF-11], [E4], [O3], [UC-05, UC-06], [T-09],
    [US-17], [E4], [O3], [UC-06], [T-10],
    [US-18, RNF-03], [E4], [O3, C2], [UC-05, UC-06], [T-11],
    [US-19, RNF-12, RNF-13], [E4, E7], [O5, C2], [--], [T-12],
    [US-20, US-21], [E4], [O3], [UC-06], [T-13],
    [US-22, US-23, RNF-09, RNF-10], [E5], [O4], [UC-01, UC-06], [T-14],
    [RNF-14], [--], [O4, O5], [todos], [T-15],
  ),
  caption: [Matriz de rastreio entre requisitos, objetivos, casos de uso e testes.],
) <tab-rastreio>

=== Arquitetura de dados

A aplicação não tem base de dados central: cada telemóvel guarda apenas os seus próprios dados, numa base SQLite cifrada com SQLCipher (US-23). As chaves privadas são guardadas cifradas por uma chave mestra do Android Keystore ou do Keychain do iOS (RNF-09), indicadas pelo sufixo `_cif`. A @fig-er apresenta o modelo entidade-relação, normalizado na 3.ª forma normal.

#figure(image("../figures/er.png", width: 100%), caption: [Modelo entidade-relação da base de dados local.]) <fig-er>

A tabela `identidade_local` tem uma única linha (o utilizador do telemóvel). Cada `contacto` tem no máximo uma `sessao` ativa; a sessão guarda o estado do _Double Ratchet_, incluindo o contador e a cadência N da reinjeção pós-quântica, e as `chave_saltada` necessárias para decifrar mensagens fora de ordem (limite de 1 000). As `pre_chave` de uso único são marcadas como usadas e apagadas depois do estabelecimento de sessão (US-12).
