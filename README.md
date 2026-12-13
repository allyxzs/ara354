<p align="center">
  <img src="assets/logo.svg" alt="Logo do ARA 354" width="180">
</p>

<h1 align="center">ARA 354 — Álgebra Homológica em Scheme</h1>

<p align="center"><em>"A exatidão, medida pela homologia."</em></p>

<p align="center">
  <img src="assets/print.png" alt="Terminal executando o demo do ARA 354" width="820">
</p>

<p align="center">
  <img src="assets/demo.gif" alt="Animação do demo do ARA 354" width="820">
</p>

Agente de **álgebra homológica** da família ARA, de **allyxzs**,
escrito em **Scheme** (CHICKEN 5) com **zero eggs** — só as unidades
do núcleo e FFI direto na libc para os sockets da interface web.

A álgebra homológica mede o quanto uma sequência deixa de ser exata:
num complexo de cadeias `... -> C_2 --d2--> C_1 --d1--> C_0` com
`d∘d = 0`, a homologia `H_k = ker d_k / im d_{k+1}` é exatamente o
defeito de exatidão no grau `k`. Daí nascem os números de Betti, a
torção (como o `Z/2` escondido no plano projetivo), os funtores
derivados Ext e Tor e as sequências exatas longas.

## O que ele calcula

- **Aritmética exata**: racionais próprios (pares normalizados) sobre
  os inteiros exatos do CHICKEN; posto por eliminação gaussiana
  sobre `Q` e sobre `GF(p)`; fatores invariantes da forma normal de
  Smith via gcd dos menores — tudo sem ponto flutuante.
- **Complexos de cadeias** com `d² = 0` conferido matricialmente:
  esfera `S²` como fronteira do tetraedro (dims 4, 6, 4, matrizes de
  incidência construídas das faces), círculo `S¹`, toro `T²` (CW
  mínima), plano projetivo `RP²` com `d2 = [2]`, complexo acíclico e
  complexo de Koszul de `(a, b)`.
- **Homologia e cohomologia**: `H(Q)` da esfera `(1, 0, 1)`, do toro
  `(1, 2, 1)`; no `RP²`, `H(Q) = (1, 0, 0)` mas `H(GF(2)) = (1, 1, 1)`
  — a **torção** `H1 = Z/2` some sobre `Q` e vive mod 2. Koszul de
  `(2, 3)` é exato; o de `(2, 4)` tem torção `Z/2` em `H0` e `H1`.
- **Euler e Poincaré**: `χ = Σ (-1)^k dim C_k = Σ (-1)^k b_k`
  conferido em todo o catálogo; `P(t) = 1 + 2t + t^2` para o toro.
- **Ext e Tor sobre Z**: da resolução livre
  `0 -> Z --n--> Z -> Z/n -> 0` saem `Ext^1(Z/n, Z) = Z/n` e
  `Tor_1(Z/n, Z/m) = Tor_0(Z/n, Z/m) = Z/gcd(n, m)`, conferidos por
  enumeração exata do núcleo e do conúcleo.
- **Sequências**: exatidão de `0 -> Q -> Q² -> Q -> 0` verificada por
  postos e composição nula; Mayer-Vietoris da esfera como dois
  discos, com o homomorfismo de conexão `δ: H2(S²) -> H1(S¹)`
  isomorfismo.

Tudo é **determinístico** e exato: nenhum número de ponto flutuante
no núcleo.

<p align="center">
  <img src="assets/grafico.svg" alt="Complexos de cadeias da esfera, do toro e de RP²" width="760">
</p>

## Demonstração

```
$ ./bin/ara354 demo
ARA 354 — Álgebra Homológica em Scheme
"A exatidão, medida pela homologia."

== Complexos de cadeias (d∘d = 0 conferido) ==
  esfera S^2 (tetraedro): dims (4, 6, 4), H(Q) = (1, 0, 1), χ = 2
  círculo S^1 (triângulo): dims (3, 3), H(Q) = (1, 1), χ = 0
  toro T^2 (CW mínima): dims (1, 2, 1), H(Q) = (1, 2, 1), χ = 0, P(t) = 1 + 2t + t^2
  acíclico 0->Z->Z->0: H(Q) = (0, 0) — exato em todo grau

== RP²: a torção aparece ==
  d2 = [2]: H(Q) = (1, 0, 0), H(GF(2)) = (1, 1, 1), H(GF(3)) = (1, 0, 0)
  Smith de [2]: fator invariante 2 -> H1 = Z/2 (some sobre Q, vive mod 2)

== Complexo de Koszul 0 -> Z -> Z² -> Z -> 0 ==
  (2, 3): H(Q) = (0, 0, 0) — sequência regular, exato
  (2, 4): H(Q) = (0, 0, 0), torção Z/2 em H0 e H1 sobre Z
  (0, 0): H(Q) = (1, 2, 1)

== Ext e Tor sobre Z ==
  resolução livre: 0 -> Z --6--> Z -> Z/6 -> 0
  Ext^1(Z/6, Z) = Z/6; Ext^0(Z/6, Z) = 0
  Tor_1(Z/6, Z/4) = Z/2; Tor_0(Z/6, Z/4) = Z/2 (gcd(6, 4) = 2)

== Sequências ==
  0 -> Q -> Q² -> Q -> 0 exata: sim (p∘i = 0, postos 1 e 1)
  Mayer-Vietoris: δ: H2(S²) -> H1(S¹) isomorfismo, posto 1
```

## Comandos

```
./bin/ara354 --version     # ARA 354 1.0.0
./bin/ara354 demo          # demonstração completa
./bin/ara354 esfera        # homologia da esfera S² (tetraedro)
./bin/ara354 circulo       # homologia do círculo S¹
./bin/ara354 toro          # homologia do toro T²
./bin/ara354 rp2           # RP²: torção, GF(2), cohomologia
./bin/ara354 koszul 2 4    # complexo de Koszul de (a, b)
./bin/ara354 ext 6 4       # Ext^1(Z/6, Z) e Tor(Z/6, Z/4)
./bin/ara354 euler         # característica de Euler do catálogo
./bin/ara354 grafico       # regenera assets/grafico.svg
./bin/ara354 serve         # web local em http://127.0.0.1:3540/
```

## Interface web

`./bin/ara354 serve [--port 3540]` sobe um servidor mínimo (sockets
POSIX via FFI na libc, sem eggs) ouvindo **só em 127.0.0.1**:

- `/` — página inicial com o gráfico;
- `/api/complexo?nome=esfera` — dims, Betti sobre Q e GF(2),
  cohomologia, Euler e Poincaré (também `circulo`, `toro`, `rp2`,
  `aciclico`, `koszul`);
- `/api/ext?n=6&m=4` — Ext¹ e Tor de Z/n com Z/m;
- `/api/grafico.svg` — o gráfico acima.

Parâmetros inválidos respondem **400**, rotas desconhecidas **404**
e métodos diferentes de GET **405**.

## Como rodar

Requer **CHICKEN Scheme 5** (`csc`/`csi`). Zero eggs: nada para
instalar além do próprio CHICKEN. O lançador acha o CHICKEN via
`$CHICKEN_HOME`, `~/chicken` ou PATH, compila o programa uma vez com
`csc` (cache em `~/.cache/ara354`, fora do repositório) e executa o
binário nativo:

```
./bin/ara354 demo
make test      # roda os testes (csi, harness próprio)
make grafico   # regenera assets/grafico.svg
```

Sem CHICKEN no sistema, dá para compilar o tarball oficial em home:

```
curl -O https://code.call-cc.org/releases/5.4.0/chicken-5.4.0.tar.gz
tar xzf chicken-5.4.0.tar.gz && cd chicken-5.4.0
make PLATFORM=linux PREFIX=$HOME/chicken
make PLATFORM=linux PREFIX=$HOME/chicken install
```

## Estrutura

```
bin/ara354            lançador (acha o CHICKEN, compila e executa)
src/main.scm          ponto de entrada
src/matrizes.scm      racionais exatos, postos Q/GF(p), Smith
src/complexos.scm     complexos, homologia, Ext/Tor, sequências
src/svg.scm           grafico.svg gerado à mão pelo código
src/demo.scm          demonstração determinística
src/cli.scm           comandos da linha de comando
src/web.scm           servidor local (FFI) e API JSON
tests/testes.scm      harness próprio de testes
tools/gerar-svg.scm   regenera assets/grafico.svg
tools/make_gifs.py    gera assets/demo.gif e assets/print.png
assets/               logo.svg, grafico.svg, demo.gif, print.png
```

## Licença

MIT — veja [LICENSE](LICENSE). Projeto de **allyxzs**, família ARA.
