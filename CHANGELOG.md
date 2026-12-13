# Changelog

## 1.0.0 — 2026-12-12

- Lançamento inicial do ARA 354, agente de álgebra homológica em
  Scheme (CHICKEN, zero eggs).
- Racionais exatos próprios sobre os bignums do CHICKEN; posto por
  eliminação gaussiana sobre Q e sobre GF(p); fatores invariantes
  de Smith via gcd dos menores.
- Complexos de cadeias com d² = 0 conferido: esfera S² (tetraedro),
  círculo S¹, toro T², RP² (torção Z/2), complexo acíclico e
  complexo de Koszul.
- Homologia e cohomologia sobre Q e GF(2)/GF(3), característica de
  Euler e polinômio de Poincaré.
- Ext¹(Z/n, Z) = Z/n e Tor(Z/n, Z/m) = Z/gcd(n, m) via resolução
  livre explícita, conferidos por enumeração.
- Sequência exata curta, lema da serpente (contexto) e
  Mayer-Vietoris da esfera.
- CLI, demo determinístico, interface web local (sockets POSIX via
  FFI) e API JSON.
