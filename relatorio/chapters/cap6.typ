#import "util.typ": *

#chapter("Plano de testes e validação", l: "testes")

Este capítulo não é obrigatório na 1.ª entrega. Apresenta-se uma versão preliminar, para mostrar desde já como serão validados os requisitos e as duas contribuições. Será desenvolvido na 2.ª entrega.

== Cenários e casos de teste

A @tab-testes enumera os casos de teste previstos, ligados aos requisitos pela matriz de rastreio (@tab-rastreio).

#figure(
  tbl((0.5fr, 2.6fr, 1fr), ([ID], [Cenário e resultado esperado], [Requisitos]),
    [T-01], [Primeiro arranque sem rede: identidade Ed25519 + ML-DSA-65 criada, nenhuma chamada de rede], [US-01, US-02],
    [T-02], [Cartão de contacto: ≤ 500 bytes, lido à primeira; impressões digitais coincidem nos dois telemóveis], [US-03, US-05, US-07, RNF-06],
    [T-03], [Canal substitui a chave ML-DSA do Bob: adição recusada e alerta mostrado], [US-08, RNF-05],
    [T-04], [Estabelecimento de sessão: as duas partes obtêm o mesmo segredo; vetores NIST aprovados], [US-10, US-11, RNF-01, RNF-07],
    [T-05], [Mensagem inicial repetida pelo canal: rejeitada], [US-12],
    [T-06], [Assinatura ML-DSA do _transcript_ alterada: sessão recusada, mesmo com a assinatura Ed25519 válida], [US-13, RNF-02],
    [T-07], [Modelo ProVerif: sigilo, _forward secrecy_ e autenticação mútua perante adversário quântico provados], [US-13, RNF-02, RNF-04],
    [T-08], [Comparação das duas variantes de autenticação: custo em bytes e negabilidade documentados], [US-14, US-15],
    [T-09], [Um byte da mensagem cifrada alterado: mensagem rejeitada sem detalhe de erro], [US-16, RNF-11],
    [T-10], [Chave da mensagem n roubada: mensagens anteriores continuam ilegíveis], [US-17],
    [T-11], [Estado de sessão comprometido: atacante perde o acesso após uma ida e volta com reinjeção ML-KEM], [US-18, RNF-03],
    [T-12], [Medições para N = 1, 10, 50: tamanho < 16 KB e < 50 ms por mensagem], [US-19, RNF-12, RNF-13],
    [T-13], [Mensagens fora de ordem, duplicadas e perdidas: apresentação correta], [US-20, US-21],
    [T-14], [Base de dados extraída do telemóvel: ilegível; nenhuma chave nos logs], [US-22, US-23, RNF-09, RNF-10],
    [T-15], [Conversa entre um Android e um iPhone], [RNF-14],
    [T-16], [Teste de usabilidade: adição de contacto em menos de 30 s por utilizadores sem formação], [US-05, RNF-15],
  ),
  caption: [Casos de teste previstos.],
) <tab-testes>

== Desenho de teste (TDD)

O núcleo criptográfico será desenvolvido em TDD: cada propriedade é primeiro escrita como teste automático e só depois implementada. A @lst-tdd mostra o teste do caso T-09, escrito antes da implementação.

#figure(
```rust
#[test]
fn mensagem_alterada_e_rejeitada() {
    let (mut alice, mut bob) = sessao_de_teste();
    let mut cifrada = alice.cifrar(b"Olá, Bob").unwrap();
    cifrada.corpo[10] ^= 0x01;            // o canal altera um bit
    assert!(bob.decifrar(&cifrada).is_err()); // rejeição silenciosa
}
```,
  caption: [Teste unitário em Rust para o caso T-09 (TDD).],
) <lst-tdd>

== Testes de comportamento (BDD)

Os critérios de aceitação das _user stories_ serão escritos em Gherkin, para servir de especificação executável. A @lst-bdd descreve o caso T-03 (US-08).

#figure(
```gherkin
Funcionalidade: Alerta de mudança de chave (US-08)
  Cenário: o canal substitui a chave de um contacto verificado
    Dado que a Alice adicionou o Bob por código QR
    E que o contacto Bob está marcado como verificado
    Quando a Alice recebe uma chave ML-DSA diferente para o Bob
    Então o envio de mensagens para o Bob fica bloqueado
    E a Alice vê o alerta "A chave deste contacto mudou"
```,
  caption: [Cenário BDD em Gherkin para o caso T-03.],
) <lst-bdd>
