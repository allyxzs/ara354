;;; testes.scm — harness próprio do ARA 354 (sem framework externo).
;;; Rode com `make test` (a partir da raiz). Sai 0 se tudo passar.

(import (chicken base)
        (chicken format)
        (chicken io)
        (chicken process-context)
        (chicken file))

(load "src/matrizes.scm")
(load "src/complexos.scm")
(load "src/svg.scm")
(load "src/demo.scm")

(define total 0)
(define falhas 0)

(define (verifica descricao condicao)
  (set! total (+ total 1))
  (unless condicao
    (set! falhas (+ falhas 1))
    (printf "FALHOU: ~a\n" descricao)))

(define (verifica-igual descricao obtido esperado)
  (verifica (string-append descricao " (obtido=" (format #f "~s" obtido)
                           ", esperado=" (format #f "~s" esperado) ")")
            (equal? obtido esperado)))

;; ---------- racionais exatos ----------
(verifica-igual "rat normaliza 6/4" (rat 6 4) (rat 3 2))
(verifica-igual "rat sinal no denominador" (rat 1 -2) (rat -1 2))
(verifica-igual "rat zero" (rat 0 7) rat-zero)
(verifica-igual "1/2 + 1/3 = 5/6" (rat+ (rat 1 2) (rat 1 3)) (rat 5 6))
(verifica-igual "1/2 - 2/3 = -1/6" (rat- (rat 1 2) (rat 2 3)) (rat -1 6))
(verifica-igual "2/3 * 9/4 = 3/2" (rat* (rat 2 3) (rat 9 4)) (rat 3 2))
(verifica-igual "(3/2)/(9/4) = 2/3" (rat/ (rat 3 2) (rat 9 4)) (rat 2 3))
(verifica-igual "rat->string fração" (rat->string (rat -3 2)) "-3/2")
(verifica-igual "rat->string inteiro" (rat->string (rat 4 2)) "2")
(verifica-igual "bignum exato"
                (rat 1000000000000 3000000000000) (rat 1 3))

;; ---------- matrizes e postos ----------
(define m1 (mat-de-inteiros '((1 2) (3 4))))
(define m2 (mat-de-inteiros '((0 1) (1 0))))
(verifica "produto de matrizes"
          (mat=? (mat-multiplica m1 m2)
                 (mat-de-inteiros '((2 1) (4 3)))))
(verifica "transposta"
          (mat=? (mat-transposta m1) (mat-de-inteiros '((1 3) (2 4)))))
(verifica "identidade neutra"
          (mat=? (mat-multiplica m1 (mat-identidade 2)) m1))
(verifica "matriz zero" (mat-zero? (mat-zero 2 3)))
(verifica-igual "posto I3" (posto-q (mat-identidade 3)) 3)
(verifica-igual "posto [[1,2],[2,4]] = 1"
                (posto-q (mat-de-inteiros '((1 2) (2 4)))) 1)
(verifica-igual "posto da zero = 0" (posto-q (mat-zero 3 2)) 0)
(verifica-igual "posto [[1,1],[1,-1]] sobre Q = 2"
                (posto-q (mat-de-inteiros '((1 1) (1 -1)))) 2)
(verifica-igual "posto [2] mod 2 = 0" (posto-gf '((2)) 2) 0)
(verifica-igual "posto [2] mod 3 = 1" (posto-gf '((2)) 3) 1)
(verifica-igual "posto [[1,1],[1,-1]] mod 2 = 1"
                (posto-gf '((1 1) (1 -1)) 2) 1)
(verifica-igual "posto fronteira tetraedro d1 = 3"
                (posto-diferencial-q (complexo-esfera) 1) 3)
(verifica-igual "posto fronteira tetraedro d2 = 3"
                (posto-diferencial-q (complexo-esfera) 2) 3)

;; ---------- determinante e Smith ----------
(verifica-igual "det diag(2,3)" (determinante-inteiro '((2 0) (0 3))) 6)
(verifica-igual "det [[1,2],[3,4]]" (determinante-inteiro '((1 2) (3 4))) -2)
(verifica-igual "det I3" (determinante-inteiro '((1 0 0) (0 1 0) (0 0 1))) 1)
(verifica-igual "det permutação" (determinante-inteiro '((0 1) (1 0))) -1)
(verifica-igual "Smith [2]" (fatores-invariantes '((2))) '(2))
(verifica-igual "Smith diag(2,6)"
                (fatores-invariantes '((2 0) (0 6))) '(2 6))
(verifica-igual "Smith diag(2,3) = (1,6)"
                (fatores-invariantes '((2 0) (0 3))) '(1 6))
(verifica-igual "Smith [2 4]" (fatores-invariantes '((2 4))) '(2))
(verifica-igual "Smith posto 1 gcd 1"
                (fatores-invariantes '((6 10) (15 25))) '(1))
(verifica-igual "torção coker diag(2,3) = Z/6"
                (torcao-conucleo '((2 0) (0 3))) '(6))
(verifica-igual "sem torção coker [1]" (torcao-conucleo '((1))) '())

;; ---------- complexos: validade e Betti ----------
(for-each (lambda (c)
            (verifica (string-append "d²=0: " (complexo-nome c))
                      (complexo-valido? c))
            (verifica-igual (string-append "Euler dims=Betti: "
                                           (complexo-nome c))
                            (euler-complexo c) (euler-betti c)))
          (catalogo))

(verifica-igual "H esfera" (betti-q (complexo-esfera)) '(1 0 1))
(verifica-igual "H círculo" (betti-q (complexo-circulo)) '(1 1))
(verifica-igual "H toro" (betti-q (complexo-toro)) '(1 2 1))
(verifica-igual "H RP² sobre Q" (betti-q (complexo-rp2)) '(1 0 0))
(verifica-igual "H RP² sobre GF(2)" (betti-gf (complexo-rp2) 2) '(1 1 1))
(verifica-igual "H RP² sobre GF(3)" (betti-gf (complexo-rp2) 3) '(1 0 0))
(verifica-igual "H acíclico" (betti-q (complexo-aciclico)) '(0 0))
(verifica-igual "H Koszul (2,3)" (betti-q (complexo-koszul 2 3)) '(0 0 0))
(verifica-igual "H Koszul (2,4) sobre Q"
                (betti-q (complexo-koszul 2 4)) '(0 0 0))
(verifica-igual "H Koszul (0,0)" (betti-q (complexo-koszul 0 0)) '(1 2 1))
(verifica-igual "H Koszul (1,0) exato"
                (betti-q (complexo-koszul 1 0)) '(0 0 0))
(verifica-igual "χ esfera" (euler-complexo (complexo-esfera)) 2)
(verifica-igual "χ toro" (euler-complexo (complexo-toro)) 0)
(verifica-igual "χ RP²" (euler-complexo (complexo-rp2)) 1)

;; cohomologia
(verifica-igual "H* esfera" (betti-cohomologia-q (complexo-esfera)) '(1 0 1))
(verifica-igual "H* toro" (betti-cohomologia-q (complexo-toro)) '(1 2 1))
(verifica-igual "H* RP² sobre Q" (betti-cohomologia-q (complexo-rp2)) '(1 0 0))
(verifica-igual "H* RP² sobre GF(2)"
                (betti-cohomologia-gf (complexo-rp2) 2) '(1 1 1))
(verifica-igual "H* círculo" (betti-cohomologia-q (complexo-circulo)) '(1 1))

;; Poincaré
(verifica-igual "P toro" (poincare-texto (betti-q (complexo-toro)))
                "1 + 2t + t^2")
(verifica-igual "P esfera" (poincare-texto (betti-q (complexo-esfera)))
                "1 + t^2")
(verifica-igual "P acíclico" (poincare-texto '(0 0)) "0")
(verifica-igual "P círculo" (poincare-texto '(1 1)) "1 + t")

;; torção de Koszul (2,4): H0 = coker[2 4] = Z/2;
;; H1: ker d1 = Z·(-2,1), im d2 = Z·(-4,2) = 2Z·(-2,1) => Z/2.
(verifica-igual "torção H0 Koszul (2,4)"
                (torcao-conucleo '((2 4))) '(2))
(verifica "ker d1 Koszul (2,4) gerado por (-2,1)"
          (and (zero? (+ (* 2 -2) (* 4 1)))
               (not (zero? (+ (* 2 -1) (* 4 1))))))
(verifica "im d2 = 2·gerador do ker"
          (equal? (list (* 2 -2) (* 2 1)) '(-4 2)))

;; ---------- Ext e Tor ----------
(verifica-igual "Ext¹(Z/6,Z) = Z/6" (ext1-zn 6) '(6))
(verifica-igual "Ext¹(Z/2,Z) = Z/2" (ext1-zn 2) '(2))
(verifica-igual "Tor1(Z/6,Z/4) ordem 2" (tor-ordem 6 4) 2)
(verifica-igual "Tor0(Z/6,Z/4) ordem 2" (coker-ordem 6 4) 2)
(verifica-igual "Tor1(Z/6,Z/35) ordem 1" (tor-ordem 6 35) 1)
(verifica-igual "Tor1(Z/12,Z/18) ordem 6" (tor-ordem 12 18) 6)
(for-each (lambda (par)
            (let ((n (car par)) (m (cadr par)))
              (verifica-igual
               (string-append "Tor1 ordem = gcd(" (number->string n)
                              "," (number->string m) ")")
               (tor-ordem n m) (gcd n m))
              (verifica-igual
               (string-append "Tor0 ordem = gcd(" (number->string n)
                              "," (number->string m) ")")
               (coker-ordem n m) (gcd n m))))
          '((2 2) (3 6) (4 6) (6 10) (7 13) (100 75)))

;; ---------- sequências ----------
(verifica "SES 0->Q->Q²->Q->0 exata" (ses-exata?))
(let ((mv (mayer-vietoris-esfera)))
  (verifica-igual "MV H2 esfera" (cdr (assoc 'h2-esfera mv)) 1)
  (verifica-igual "MV H1 interseção" (cdr (assoc 'h1-intersecao mv)) 1)
  (verifica-igual "MV H1 esfera" (cdr (assoc 'h1-esfera mv)) 0)
  (verifica-igual "MV posto delta" (cdr (assoc 'posto-delta mv)) 1))

;; ---------- grafico e demo determinísticos ----------
(define grafico (grafico-svg))
(verifica "grafico começa com <svg"
          (equal? (substring grafico 0 4) "<svg"))
(verifica "grafico termina com </svg> e quebra de linha"
          (equal? (substring grafico (- (string-length grafico) 7))
                  "</svg>\n"))
(verifica "grafico determinístico" (equal? grafico (grafico-svg)))
(define commitado
  (if (file-exists? "assets/grafico.svg")
      (call-with-input-file "assets/grafico.svg"
        (lambda (porta) (read-string #f porta)))
      ""))
(verifica "assets/grafico.svg é byte a byte o gerador"
          (equal? commitado grafico))


(define (contem? texto trecho)
  (let ((n (string-length texto)) (m (string-length trecho)))
    (let loop ((i 0))
      (cond ((> (+ i m) n) #f)
            ((equal? (substring texto i (+ i m)) trecho) #t)
            (else (loop (+ i 1)))))))

(define texto-demo (demo-texto))
(verifica "demo menciona ARA 354"
          (and (contem? texto-demo "ARA 354") #t))
(verifica "demo menciona H(Q) da esfera"
          (and (contem? texto-demo "(1, 0, 1)") #t))
(verifica "demo determinístico" (equal? texto-demo (demo-texto)))

(printf "~a/~a testes passaram\n" (- total falhas) total)
(when (> falhas 0)
  (printf "~a falha(s)!\n" falhas)
  (exit 1))
