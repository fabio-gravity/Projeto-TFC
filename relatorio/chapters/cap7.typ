#import "util.typ": *

#chapter("Método e planeamento", l: "planeamento")

== Método de trabalho

O trabalho segue um método iterativo e incremental. O caderno de encargos define um _backlog_ priorizado (@engenharia), desenvolvido por incrementos que entregam sempre uma parte funcional e testada, começando pelas funcionalidades _Must_ e pelas duas contribuições. O núcleo criptográfico é desenvolvido e testado antes da interface, porque é a parte de maior risco.

O código é gerido em Git, com integração contínua que executa os testes unitários e os vetores do NIST a cada alteração. O trabalho é acompanhado em reuniões regulares com o orientador, Rui Ribeiro, nas quais são validados o âmbito, as decisões técnicas e o avanço face ao planeamento.

== Planeamento inicial

A @fig-gantt apresenta o diagrama de Gantt. As tarefas do 1.º semestre, a escuro, correspondem à análise e à especificação; as do 2.º semestre, tracejadas, correspondem ao desenvolvimento, à validação e à escrita do relatório final. O calendário detalhado, com o esforço estimado por tarefa e as _user stories_ associadas, consta do Anexo A.

#figure(image("../figures/gantt.png", width: 100%), caption: [Diagrama de Gantt.]) <fig-gantt>

#figure(
  tbl((3fr, 1.4fr), ([Marco], [Data prevista]),
    [Tema validado e caderno de encargos concluído], [novembro de 2026],
    [Introdução e apresentação da 1.ª sessão], [novembro de 2026],
    [1.ª entrega intercalar], [13 de dezembro de 2026],
    [Núcleo Rust com ML-KEM e ML-DSA ligado à interface], [fevereiro de 2027],
    [Contribuição C1 implementada (sessão autenticada)], [março de 2027],
    [Contribuição C2 implementada (ratchet PQ numa ida e volta)], [abril de 2027],
    [Verificação formal e medições concluídas], [junho de 2027],
    [Relatório final e apresentação], [julho de 2027],
  ),
  caption: [Marcos principais.],
) <tab-marcos>

== Estado do trabalho e riscos

No 1.º semestre, o tema passou por várias versões antes de ser validado. A primeira proposta, uma mensageria cifrada sem servidor, foi recusada por não trazer novidade face às aplicações existentes; o tema final concentra-se nas duas contribuições face ao Signal. O âmbito foi depois reduzido: o sistema de transporte das mensagens passou a ser tratado como uma interface abstrata e não fiável, para concentrar o trabalho na parte criptográfica.

Estão concluídos o estudo do estado da arte, o caderno de encargos, a escolha da _stack_ técnica e a introdução apresentada na 1.ª sessão. A @tab-riscos resume os riscos que mais podem afetar o planeamento do 2.º semestre.

#figure(
  tbl((2fr, 0.7fr, 2.6fr), ([Risco], [Impacto], [Mitigação]),
    [Custo do multiplataforma num projeto de um ano], [Elevado], [Toda a criptografia num único núcleo Rust; recurso a Android apenas, se necessário],
    [Ligação Rust ↔ React Native pouco madura], [Médio], [Protótipo da ligação feito primeiro; API do núcleo mínima],
    [Erro subtil no Double Ratchet], [Elevado], [Testes com mensagens fora de ordem, perdidas e duplicadas (T-13)],
    [Má combinação dos segredos híbridos], [Elevado], [Seguir o PQXDH e o combinador X-Wing; verificação formal (T-07)],
    [Perda de negabilidade não controlada (C1)], [Elevado], [Assinatura limitada ao estabelecimento de sessão; duas variantes comparadas (T-08)],
    [Restrições do iOS (assinatura, App Store)], [Médio], [Android primeiro; iOS validado em dispositivo real, sem publicação],
    [Atraso na verificação formal], [Médio], [Modelar primeiro apenas o estabelecimento de sessão],
    [Nova vulnerabilidade publicada no ML-KEM ou no ML-DSA], [Médio], [Acompanhamento da investigação; bibliotecas atualizadas; modo híbrido; HQC como alternativa (@investigacao-seguranca)],
  ),
  caption: [Principais riscos e mitigações.],
) <tab-riscos>
