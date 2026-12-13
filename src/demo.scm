;;; demo.scm — demonstração determinística do ARA 354.
;;; Todas as linhas são calculadas na hora pelo núcleo exato.

(define (linha-complexo c)
  (string-append
   "  " (complexo-nome c)
   ": dims " (lista->texto (complexo-dims c))
   ", H(Q) = " (lista->texto (betti-q c))
   ", χ = " (number->string (euler-complexo c))))

(define (demo-texto)
  (let ((esfera (complexo-esfera))
        (circulo (complexo-circulo))
        (toro (complexo-toro))
        (rp2 (complexo-rp2))
        (aciclico (complexo-aciclico))
        (koszul23 (complexo-koszul 2 3))
        (koszul24 (complexo-koszul 2 4))
        (koszul00 (complexo-koszul 0 0)))
    (string-append
     "ARA 354 — Álgebra Homológica em Scheme\n"
     "\"A exatidão, medida pela homologia.\"\n"
     "\n"
     "== Complexos de cadeias (d∘d = 0 conferido) ==\n"
     (linha-complexo esfera) "\n"
     (linha-complexo circulo) "\n"
     (linha-complexo toro)
     ", P(t) = " (poincare-texto (betti-q toro)) "\n"
     "  " (complexo-nome aciclico)
     ": H(Q) = " (lista->texto (betti-q aciclico))
     " — exato em todo grau\n"
     "\n"
     "== RP²: a torção aparece ==\n"
     "  d2 = [2]: H(Q) = " (lista->texto (betti-q rp2))
     ", H(GF(2)) = " (lista->texto (betti-gf rp2 2))
     ", H(GF(3)) = " (lista->texto (betti-gf rp2 3)) "\n"
     "  Smith de [2]: fator invariante "
     (number->string (car (fatores-invariantes '((2)))))
     " -> H1 = Z/2 (some sobre Q, vive mod 2)\n"
     "\n"
     "== Complexo de Koszul 0 -> Z -> Z² -> Z -> 0 ==\n"
     "  (2, 3): H(Q) = " (lista->texto (betti-q koszul23))
     " — sequência regular, exato\n"
     "  (2, 4): H(Q) = " (lista->texto (betti-q koszul24))
     ", torção Z/2 em H0 e H1 sobre Z\n"
     "  (0, 0): H(Q) = " (lista->texto (betti-q koszul00)) "\n"
     "\n"
     "== Ext e Tor sobre Z ==\n"
     "  resolução livre: 0 -> Z --6--> Z -> Z/6 -> 0\n"
     "  Ext^1(Z/6, Z) = Z/"
     (number->string (car (ext1-zn 6))) "; Ext^0(Z/6, Z) = 0\n"
     "  Tor_1(Z/6, Z/4) = Z/" (number->string (tor-ordem 6 4))
     "; Tor_0(Z/6, Z/4) = Z/" (number->string (coker-ordem 6 4))
     " (gcd(6, 4) = " (number->string (gcd 6 4)) ")\n"
     "\n"
     "== Sequências ==\n"
     "  0 -> Q -> Q² -> Q -> 0 exata: "
     (if (ses-exata?) "sim" "não") " (p∘i = 0, postos 1 e 1)\n"
     "  Mayer-Vietoris: δ: H2(S²) -> H1(S¹) isomorfismo, posto "
     (number->string (cdr (assoc 'posto-delta (mayer-vietoris-esfera))))
     "\n")))
