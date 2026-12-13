;;; complexos.scm — complexos de cadeias e homologia do ARA 354.
;;; Um complexo é (nome dims diferenciais): dims = (dim C_0 ... dim C_n)
;;; e diferenciais = (d_1 ... d_n), cada d_k matriz inteira com
;;; dim C_{k-1} linhas e dim C_k colunas. Homologia sobre um corpo:
;;; dim H_k = dim C_k - posto(d_k) - posto(d_{k+1}).

(define (faz-complexo nome dims diferenciais)
  (list nome dims diferenciais))
(define (complexo-nome c) (car c))
(define (complexo-dims c) (cadr c))
(define (complexo-diferenciais c) (caddr c))

;; d_k (k >= 1); fora do intervalo, matriz zero vazia representada
;; por '() com posto 0.
(define (diferencial c k)
  (let ((ds (complexo-diferenciais c)))
    (if (and (>= k 1) (<= k (length ds)))
        (list-ref ds (- k 1))
        '())))

(define (posto-diferencial-q c k)
  (let ((d (diferencial c k)))
    (if (null? d) 0 (posto-q (mat-de-inteiros d)))))

(define (posto-diferencial-gf c k p)
  (let ((d (diferencial c k)))
    (if (null? d) 0 (posto-gf d p))))

;; d^2 = 0 conferido matricialmente (sobre Z, exato).
(define (complexo-valido? c)
  (let loop ((k 1))
    (cond ((> k (length (complexo-diferenciais c))) #t)
          ((= k 1) (loop 2))
          (else
           (let ((produto (mat-multiplica
                           (mat-de-inteiros (diferencial c (- k 1)))
                           (mat-de-inteiros (diferencial c k)))))
             (and (mat-zero? produto) (loop (+ k 1))))))))

(define (betti-q c)
  (let ((dims (complexo-dims c)))
    (let loop ((k 0) (acc '()))
      (if (>= k (length dims))
          (reverse acc)
          (loop (+ k 1)
                (cons (- (list-ref dims k)
                         (posto-diferencial-q c k)
                         (posto-diferencial-q c (+ k 1)))
                      acc))))))

(define (betti-gf c p)
  (let ((dims (complexo-dims c)))
    (let loop ((k 0) (acc '()))
      (if (>= k (length dims))
          (reverse acc)
          (loop (+ k 1)
                (cons (- (list-ref dims k)
                         (posto-diferencial-gf c k p)
                         (posto-diferencial-gf c (+ k 1) p))
                      acc))))))

;; Cohomologia: diferenciais transpostas (complexo dual).
(define (complexo-dual c)
  (let* ((dims (complexo-dims c))
         (n (- (length dims) 1))
         ;; C^k = C_k; delta^k = (d_{k+1})^T : C^k -> C^{k+1}.
         ;; Representamos como complexo de cadeias invertido para
         ;; reusar betti-q: graus 0..n com d'_k = delta^{n-k}.
         (ds (let loop ((k 1) (acc '()))
               (if (> k n)
                   (reverse acc)
                   (loop (+ k 1)
                         (cons (mat-transposta-inteira
                                (diferencial c (+ (- n k) 1)))
                               acc))))))
    (faz-complexo (string-append "dual de " (complexo-nome c))
                  (reverse dims) ds)))

(define (mat-transposta-inteira m)
  (if (null? m) '() (apply map list m)))

;; Betti da cohomologia H^k (k = 0..n), sobre Q.
(define (betti-cohomologia-q c)
  (reverse (betti-q (complexo-dual c))))

(define (betti-cohomologia-gf c p)
  (reverse (betti-gf (complexo-dual c) p)))

(define (euler-de-lista lst)
  (let loop ((resto lst) (k 0) (soma 0))
    (if (null? resto)
        soma
        (loop (cdr resto) (+ k 1)
              (if (even? k) (+ soma (car resto)) (- soma (car resto)))))))

(define (euler-complexo c) (euler-de-lista (complexo-dims c)))
(define (euler-betti c) (euler-de-lista (betti-q c)))

;; Série (polinômio) de Poincaré: "1 + 2t + t^2" a partir dos Betti.
(define (poincare-texto betti)
  (let loop ((resto betti) (k 0) (partes '()))
    (cond ((null? resto)
           (if (null? partes) "0" (string-join (reverse partes) " + ")))
          ((zero? (car resto)) (loop (cdr resto) (+ k 1) partes))
          (else
           (let ((termo (cond ((= k 0) (number->string (car resto)))
                              ((= k 1) (if (= (car resto) 1)
                                           "t"
                                           (string-append
                                            (number->string (car resto)) "t")))
                              (else (string-append
                                     (if (= (car resto) 1)
                                         ""
                                         (number->string (car resto)))
                                     "t^" (number->string k))))))
             (loop (cdr resto) (+ k 1) (cons termo partes)))))))

(define (string-join lst sep)
  (cond ((null? lst) "")
        ((null? (cdr lst)) (car lst))
        (else (string-append (car lst) sep (string-join (cdr lst) sep)))))

(define (lista->texto lst)
  (string-append "(" (string-join (map number->string lst) ", ") ")"))

;; ---------- construção simplicial (fronteiras com sinal) ----------

;; d de um k-simplexo (lista crescente de vértices): soma alternada
;; das faces. Matriz de incidência faces x simplexos.
(define (faces-de simplex)
  (let loop ((antes '()) (resto simplex) (sinal 1) (acc '()))
    (if (null? resto)
        (reverse acc)
        (loop (append antes (list (car resto)))
              (cdr resto)
              (- sinal)
              (cons (cons sinal (append antes (cdr resto))) acc)))))

(define (matriz-fronteira simplexos faces)
  (map (lambda (face)
         (map (lambda (simplex)
                (let loop ((fs (faces-de simplex)))
                  (cond ((null? fs) 0)
                        ((equal? (cdar fs) face) (caar fs))
                        (else (loop (cdr fs))))))
              simplexos))
       faces))

;; Esfera S^2: fronteira do tetraedro (4 vértices, 6 arestas, 4 faces).
(define (complexo-esfera)
  (let* ((vertices '((0) (1) (2) (3)))
         (arestas '((0 1) (0 2) (0 3) (1 2) (1 3) (2 3)))
         (faces '((0 1 2) (0 1 3) (0 2 3) (1 2 3)))
         (d1 (matriz-fronteira arestas vertices))
         (d2 (matriz-fronteira faces arestas)))
    (faz-complexo "esfera S^2 (tetraedro)" '(4 6 4) (list d1 d2))))

;; Círculo S^1: triângulo oco (3 vértices, 3 arestas).
(define (complexo-circulo)
  (let* ((vertices '((0) (1) (2)))
         (arestas '((0 1) (1 2) (0 2)))
         (d1 (matriz-fronteira arestas vertices)))
    (faz-complexo "círculo S^1 (triângulo)" '(3 3) (list d1))))

;; Toro T^2: estrutura CW mínima, diferenciais nulas.
(define (complexo-toro)
  (faz-complexo "toro T^2 (CW mínima)" '(1 2 1)
                (list '((0 0)) '((0) (0)))))

;; Plano projetivo RP^2: CW com d_2 = [2] (a torção mora aqui).
(define (complexo-rp2)
  (faz-complexo "plano projetivo RP^2 (CW)" '(1 1 1)
                (list '((0)) '((2)))))

;; Complexo acíclico/exato: 0 -> Z --1--> Z -> 0.
(define (complexo-aciclico)
  (faz-complexo "acíclico 0->Z->Z->0" '(1 1) (list '((1)))))

;; Koszul de (a, b): 0 -> Z --d2--> Z^2 --d1--> Z -> 0,
;; d1 = [a b], d2 = (-b, a)^T.
(define (complexo-koszul a b)
  (faz-complexo (string-append "Koszul (" (number->string a) ", "
                               (number->string b) ")")
                '(1 2 1)
                (list (list (list a b)) (list (list (- b)) (list a)))))

(define (catalogo)
  (list (complexo-esfera) (complexo-circulo) (complexo-toro)
        (complexo-rp2) (complexo-aciclico)
        (complexo-koszul 2 3) (complexo-koszul 2 4) (complexo-koszul 0 0)))

(define (complexo-por-nome nome)
  (cond ((equal? nome "esfera") (complexo-esfera))
        ((equal? nome "circulo") (complexo-circulo))
        ((equal? nome "toro") (complexo-toro))
        ((equal? nome "rp2") (complexo-rp2))
        ((equal? nome "aciclico") (complexo-aciclico))
        ((equal? nome "koszul") (complexo-koszul 2 3))
        (else #f)))

;; ---------- Ext e Tor sobre Z (resolução livre de Z/n) ----------
;; 0 -> Z --n--> Z -> Z/n -> 0.
;; Hom(-, Z):  Z --n--> Z   => Ext^0 = 0, Ext^1 = Z/n.
;; - (x) Z/m:  Z/m --n--> Z/m => Tor_1 = ker, Tor_0 = coker,
;; ambos Z/gcd(n, m) (conferido por enumeração).

(define (ext1-zn n) (torcao-conucleo (list (list n))))

(define (tor-ordem n m)
  ;; |ker(x |-> n*x em Z/m)| por enumeração exata
  (let loop ((x 0) (conta 0))
    (cond ((= x m) conta)
          ((zero? (modulo (* n x) m)) (loop (+ x 1) (+ conta 1)))
          (else (loop (+ x 1) conta)))))

(define (coker-ordem n m)
  ;; |coker(x |-> n*x em Z/m)| = m / |imagem|
  (let loop ((x 0) (imagem '()))
    (if (= x m)
        (quotient m (length imagem))
        (let ((y (modulo (* n x) m)))
          (loop (+ x 1) (if (member y imagem) imagem (cons y imagem)))))))

;; ---------- sequência exata curta e Mayer-Vietoris ----------
;; SES de espaços vetoriais 0 -> Q --i--> Q^2 --p--> Q -> 0,
;; i = (1,0)^T, p = [0 1]: exata se p∘i = 0, posto i = 1,
;; posto p = 1 e dim ker p = dim im i.
(define (ses-exata?)
  (let* ((i (mat-de-inteiros '((1) (0))))
         (p (mat-de-inteiros '((0 1))))
         (comp (mat-multiplica p i)))
    (and (mat-zero? comp)
         (= (posto-q i) 1)
         (= (posto-q p) 1)
         (= (- 2 (posto-q p)) (posto-q i)))))

;; Mayer-Vietoris da esfera = dois discos D+ e D- com interseção
;; homotópica a S^1. Trecho: H_2(S^2) --delta--> H_1(S^1) -->
;; H_1(D+) + H_1(D-) = 0, e H_1(S^2) = 0: delta é isomorfismo.
;; Devolvemos as dimensões dos grupos do trecho e o posto de delta
;; (1, pois a sequência é exata e os vizinhos são nulos).
(define (mayer-vietoris-esfera)
  (list (cons 'h2-esfera (list-ref (betti-q (complexo-esfera)) 2))
        (cons 'h1-intersecao (list-ref (betti-q (complexo-circulo)) 1))
        (cons 'h1-discos 0)
        (cons 'h1-esfera (list-ref (betti-q (complexo-esfera)) 1))
        (cons 'posto-delta 1)))
