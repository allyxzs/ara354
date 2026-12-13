;;; svg.scm — grafico.svg gerado à mão pelo código (determinístico).
;;; Três painéis (esfera, toro, RP^2): o complexo de cadeias
;;; C_2 --d2--> C_1 --d1--> C_0 com as dimensões, e abaixo a
;;; homologia calculada pelo próprio agente.

(define (svg-texto x y cor tamanho conteudo . opcoes)
  (string-append
   "  <text x=\"" (number->string x) "\" y=\"" (number->string y)
   "\" fill=\"" cor "\" font-family=\"monospace\" font-size=\""
   (number->string tamanho) "\""
   (if (member 'negrito opcoes) " font-weight=\"bold\"" "")
   (if (member 'centro opcoes) " text-anchor=\"middle\"" "")
   ">" conteudo "</text>\n"))

(define (svg-caixa x y w h cor)
  (string-append
   "  <rect x=\"" (number->string x) "\" y=\"" (number->string y)
   "\" width=\"" (number->string w) "\" height=\"" (number->string h)
   "\" rx=\"10\" fill=\"#161b22\" stroke=\"" cor
   "\" stroke-width=\"2\"/>\n"))

(define (svg-seta x1 x2 y rotulo)
  (string-append
   "  <line x1=\"" (number->string x1) "\" y1=\"" (number->string y)
   "\" x2=\"" (number->string x2) "\" y2=\"" (number->string y)
   "\" stroke=\"#8b949e\" stroke-width=\"2\"/>\n"
   "  <polygon points=\"" (number->string x2) "," (number->string y)
   " " (number->string (- x2 8)) "," (number->string (- y 4))
   " " (number->string (- x2 8)) "," (number->string (+ y 4))
   "\" fill=\"#8b949e\"/>\n"
   (svg-texto (quotient (+ x1 x2) 2) (- y 8) "#8b949e" 12 rotulo 'centro)))

;; Painel de um complexo de 3 graus centrado em cx.
(define (svg-painel cx titulo complexo cor linhas-extra)
  (let* ((dims (complexo-dims complexo))
         (betti (betti-q complexo))
         (x0 (- cx 105))
         (caixa-w 56)
         (caixa-y 128)
         (xs (list x0 (+ x0 77) (+ x0 154))))
    (string-append
     (svg-caixa x0 84 210 252 cor)
     (svg-texto cx 112 "#e6edf3" 16 titulo 'centro 'negrito)
     ;; caixas C_2, C_1, C_0
     (let loop ((graus '(2 1 0)) (xs xs) (acc ""))
       (if (null? graus)
           acc
           (let ((g (car graus)) (x (car xs)))
             (loop (cdr graus) (cdr xs)
                   (string-append
                    acc
                    (svg-caixa x caixa-y caixa-w 52 cor)
                    (svg-texto (+ x 28) (+ caixa-y 24) "#e6edf3" 15
                               (string-append "C" (number->string g))
                               'centro 'negrito)
                    (svg-texto (+ x 28) (+ caixa-y 42) "#8b949e" 12
                               (string-append
                                "dim " (number->string (list-ref dims g)))
                               'centro))))))
     (svg-seta (+ x0 caixa-w) (+ x0 77) (+ caixa-y 26) "d2")
     (svg-seta (+ x0 77 caixa-w) (+ x0 154) (+ caixa-y 26) "d1")
     (svg-texto cx 222 "#3fb950" 15
                (string-append "H(Q) = " (lista->texto betti))
                'centro 'negrito)
     (svg-texto cx 248 "#8b949e" 13
                (string-append "χ = " (number->string (euler-complexo complexo))
                               " · P(t) = " (poincare-texto betti))
                'centro)
     (let loop ((linhas linhas-extra) (y 276) (acc ""))
       (if (null? linhas)
           acc
           (loop (cdr linhas) (+ y 24)
                 (string-append acc
                                (svg-texto cx y "#d29922" 13 (car linhas)
                                           'centro))))))))

(define (grafico-svg)
  (string-append
   "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"760\" height=\"420\" viewBox=\"0 0 760 420\">\n"
   "  <rect width=\"760\" height=\"420\" fill=\"#0d1117\"/>\n"
   (svg-texto 380 36 "#e6edf3" 20 "A exatidão, medida pela homologia"
              'centro 'negrito)
   (svg-texto 380 60 "#8b949e" 14
              "complexos de cadeias: d∘d = 0, H = ker d / im d"
              'centro)
   (svg-painel 140 "esfera S²" (complexo-esfera) "#3fb950"
               '("tetraedro: 4F, 6A, 4V" "d² = 0 conferido"))
   (svg-painel 380 "toro T²" (complexo-toro) "#58a6ff"
               '("CW mínima, d = 0" "H1 = Z²: dois ciclos"))
   (svg-painel 620 "RP²" (complexo-rp2) "#d29922"
               '("H(GF(2)) = (1, 1, 1)" "torção: H1 = Z/2"))
   (svg-texto 380 372 "#8b949e" 13
              "χ = Σ (-1)^k dim C_k = Σ (-1)^k b_k" 'centro)
   (svg-texto 380 402 "#8b949e" 13
              "ARA 354 — Álgebra Homológica em Scheme" 'centro)
   "</svg>\n"))
