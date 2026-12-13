from __future__ import annotations

import hashlib
import os
import time
from dataclasses import dataclass, field

from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey, Ed25519PublicKey
from cryptography.hazmat.primitives.asymmetric.x25519 import X25519PrivateKey, X25519PublicKey
from cryptography.hazmat.primitives.ciphers.aead import ChaCha20Poly1305
from cryptography.hazmat.primitives.kdf.hkdf import HKDF

_BRUTO = (serialization.Encoding.Raw, serialization.PublicFormat.Raw)


def _impressao_digital(chave_publica: bytes) -> str:
    return hashlib.sha256(chave_publica).hexdigest()[:16]


@dataclass
class Contacto:
    nome: str
    chave_publica_assinatura: bytes
    chave_publica_troca: bytes
    verificado: bool = False
    bloqueado: bool = False
    adicionado_em: float = field(default_factory=time.time)

    @property
    def identificador(self) -> str:
        return _impressao_digital(self.chave_publica_assinatura)


@dataclass
class Mensagem:
    remetente: str
    destinatario: str
    conteudo_cifrado: bytes
    assinatura: bytes
    data_hora: float = field(default_factory=time.time)


class Utilizador:
    def __init__(self, nome: str):
        self.nome = nome
        self._chave_privada_assinatura = Ed25519PrivateKey.generate()
        self._chave_privada_troca = X25519PrivateKey.generate()
        self.chave_publica_assinatura = self._chave_privada_assinatura.public_key().public_bytes(*_BRUTO)
        self.chave_publica_troca = self._chave_privada_troca.public_key().public_bytes(*_BRUTO)
        self.contactos: list[Contacto] = []
        self.historico: dict[str, list[Mensagem]] = {}
        self.criado_em = time.time()

    def __repr__(self) -> str:
        return f"Utilizador(nome={self.nome!r}, identificador={self.identificador!r}, contactos={len(self.contactos)})"

    @property
    def identificador(self) -> str:
        return _impressao_digital(self.chave_publica_assinatura)

    def cartao_de_contacto(self) -> dict[str, str]:
        return {
            "nome": self.nome,
            "chave_publica_assinatura": self.chave_publica_assinatura.hex(),
            "chave_publica_troca": self.chave_publica_troca.hex(),
        }

    def adicionar_contacto(self, cartao: dict[str, str]) -> Contacto:
        contacto = Contacto(
            nome=cartao["nome"],
            chave_publica_assinatura=bytes.fromhex(cartao["chave_publica_assinatura"]),
            chave_publica_troca=bytes.fromhex(cartao["chave_publica_troca"]),
        )
        if contacto.identificador == self.identificador:
            raise ValueError("Não é possível adicionar-se a si próprio")
        if self.encontrar_contacto(contacto.identificador) is not None:
            raise ValueError(f"Contacto já existente: {contacto.nome}")
        self.contactos.append(contacto)
        self.historico[contacto.identificador] = []
        return contacto

    def encontrar_contacto(self, identificador: str) -> Contacto | None:
        return next((c for c in self.contactos if c.identificador == identificador), None)

    def remover_contacto(self, identificador: str) -> None:
        self.contactos.remove(self._contacto(identificador))
        self.historico.pop(identificador, None)

    def verificar_contacto(self, identificador: str) -> None:
        self._contacto(identificador).verificado = True

    def bloquear_contacto(self, identificador: str, bloqueado: bool = True) -> None:
        self._contacto(identificador).bloqueado = bloqueado

    def enviar(self, identificador: str, texto: str) -> Mensagem:
        contacto = self._contacto(identificador)
        if contacto.bloqueado:
            raise PermissionError(f"Contacto bloqueado: {contacto.nome}")
        cabecalho = (self.identificador + contacto.identificador).encode()
        nonce = os.urandom(12)
        cifrado = nonce + ChaCha20Poly1305(self._chave_de_sessao(contacto)).encrypt(nonce, texto.encode(), cabecalho)
        mensagem = Mensagem(
            remetente=self.identificador,
            destinatario=contacto.identificador,
            conteudo_cifrado=cifrado,
            assinatura=self._chave_privada_assinatura.sign(cabecalho + cifrado),
        )
        self.historico[contacto.identificador].append(mensagem)
        return mensagem

    def receber(self, mensagem: Mensagem) -> str:
        if mensagem.destinatario != self.identificador:
            raise ValueError("Mensagem destinada a outro utilizador")
        contacto = self._contacto(mensagem.remetente)
        if contacto.bloqueado:
            raise PermissionError(f"Contacto bloqueado: {contacto.nome}")
        cabecalho = (mensagem.remetente + mensagem.destinatario).encode()
        Ed25519PublicKey.from_public_bytes(contacto.chave_publica_assinatura).verify(
            mensagem.assinatura, cabecalho + mensagem.conteudo_cifrado
        )
        nonce, cifrado = mensagem.conteudo_cifrado[:12], mensagem.conteudo_cifrado[12:]
        texto = ChaCha20Poly1305(self._chave_de_sessao(contacto)).decrypt(nonce, cifrado, cabecalho).decode()
        self.historico[contacto.identificador].append(mensagem)
        return texto

    def _contacto(self, identificador: str) -> Contacto:
        contacto = self.encontrar_contacto(identificador)
        if contacto is None:
            raise KeyError(f"Contacto desconhecido: {identificador}")
        return contacto

    def _chave_de_sessao(self, contacto: Contacto) -> bytes:
        segredo = self._chave_privada_troca.exchange(X25519PublicKey.from_public_bytes(contacto.chave_publica_troca))
        return HKDF(algorithm=hashes.SHA256(), length=32, salt=None, info=b"sessao-p2p").derive(segredo)
