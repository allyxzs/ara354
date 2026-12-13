;;; matrizes.scm — aritmética exata do ARA 354.
;;; Racionais próprios (par numerador . denominador, normalizados):
;;; pares normalizados sobre os inteiros exatos (bignums) do
;;; CHICKEN, para controle total da normalização. Matrizes são listas
;;; de linhas; posto por eliminação gaussiana exata sobre Q e
;;; sobre GF(p); fatores invariantes (Smith) via gcd dos menores.

;; ---------- racionais exatos ----------

(define (rat n . d)
  (let ((den (if (pair? d) (car d) 1)))
    (cond ((zero? den) (error "denominador zero"))
          ((zero? n) (cons 0 1))
          (else
           (let* ((g (gcd (abs n) (abs den)))
                  (sinal (if (negative? den) -1 1)))
             (cons (* sinal (quotient n g))
                   (* sinal (quotient den g))))))))

(define (inteiro->rat n) (cons n 1))
(define (rat-num r) (car r))
(define (rat-den r) (cdr r))
(define rat-zero (cons 0 1))
(define rat-um (cons 1 1))

(define (rat+ a b)
  (rat (+ (* (rat-num a) (rat-den b)) (* (rat-num b) (rat-den a)))
       (* (rat-den a) (rat-den b))))
(define (rat- a b)
  (rat (- (* (rat-num a) (rat-den b)) (* (rat-num b) (rat-den a)))
       (* (rat-den a) (rat-den b))))
(define (rat* a b)
  (rat (* (rat-num a) (rat-num b)) (* (rat-den a) (rat-den b))))
(define (rat/ a b)
  (if (zero? (rat-num b))
      (error "divisão por zero")
      (rat (* (rat-num a) (rat-den b)) (* (rat-den a) (rat-num b)))))
(define (rat-neg a) (cons (- (rat-num a)) (rat-den a)))
(define (rat-zero? a) (zero? (rat-num a)))
(define (rat=? a b) (and (= (rat-num a) (rat-num b))
                         (= (rat-den a) (rat-den b))))

(define (rat->string r)
  (if (= (rat-den r) 1)
      (number->string (rat-num r))
      (string-append (number->string (rat-num r)) "/"
                     (number->string (rat-den r)))))

;; ---------- matrizes (listas de linhas de racionais) ----------

(define (mat-linhas m) (length m))
(define (mat-colunas m) (if (null? m) 0 (length (car m))))
(define (mat-ref m i j) (list-ref (list-ref m i) j))

(define (mat-zero linhas colunas)
  (let loop ((i 0) (acc '()))
    (if (= i linhas)
        (reverse acc)
        (loop (+ i 1)
              (cons (let loop2 ((j 0) (linha '()))
                      (if (= j colunas)
                          (reverse linha)
                          (loop2 (+ j 1) (cons rat-zero linha))))
                    acc)))))

(define (mat-identidade n)
  (let loop ((i 0) (acc '()))
    (if (= i n)
        (reverse acc)
        (loop (+ i 1)
              (cons (let loop2 ((j 0) (linha '()))
                      (if (= j n)
                          (reverse linha)
                          (loop2 (+ j 1)
                                 (cons (if (= i j) rat-um rat-zero)
                                       linha))))
                    acc)))))

;; Constrói matriz racional a partir de listas de inteiros.
(define (mat-de-inteiros linhas)
  (map (lambda (linha) (map inteiro->rat linha)) linhas))

(define (mat-transposta m)
  (if (null? m)
      '()
      (apply map list m)))

(define (mat-multiplica a b)
  (let ((bt (mat-transposta b)))
    (map (lambda (linha)
           (map (lambda (coluna)
                  (dobra-esq rat+ rat-zero (map rat* linha coluna)))
                bt))
         a)))

(define (mat-zero? m)
  (todos (lambda (linha) (todos rat-zero? linha)) m))

(define (mat=? a b)
  (and (= (mat-linhas a) (mat-linhas b))
       (todos (lambda (par)
                (let ((la (car par)) (lb (cdr par)))
                  (and (= (length la) (length lb))
                       (todos (lambda (p) (rat=? (car p) (cdr p)))
                              (map cons la lb)))))
              (map cons a b))))

;; ---------- posto sobre Q (eliminação gaussiana exata) ----------

(define (lista-troca lst i j)
  (let loop ((k 0) (resto lst) (acc '()))
    (cond ((null? resto) (reverse acc))
          ((= k i) (loop (+ k 1) (cdr resto)
                         (cons (list-ref lst j) acc)))
          ((= k j) (loop (+ k 1) (cdr resto)
                         (cons (list-ref lst i) acc)))
          (else (loop (+ k 1) (cdr resto) (cons (car resto) acc))))))

(define (posto-q m)
  (let ((linhas (mat-linhas m)) (colunas (mat-colunas m)))
    (let loop ((mat m) (r 0) (c 0) (posto 0))
      (cond ((or (>= r linhas) (>= c colunas)) posto)
            (else
             ;; procura pivô não nulo na coluna c, linhas >= r
             (let procura ((i r))
               (cond ((>= i linhas) (loop mat r (+ c 1) posto))
                     ((not (rat-zero? (mat-ref mat i c)))
                      (let* ((mat1 (if (= i r) mat (lista-troca mat r i)))
                             (pivo (mat-ref mat1 r c))
                             (mat2
                              (let elimina ((k 0) (acc '()))
                                (if (= k linhas)
                                    (reverse acc)
                                    (let ((linha (list-ref mat1 k)))
                                      (if (or (= k r)
                                              (rat-zero? (list-ref linha c)))
                                          (elimina (+ k 1) (cons linha acc))
                                          (let ((fator (rat/ (list-ref linha c)
                                                             pivo)))
                                            (elimina
                                             (+ k 1)
                                             (cons (map (lambda (x y)
                                                          (rat- x (rat* fator y)))
                                                        linha
                                                        (list-ref mat1 r))
                                                   acc)))))))))
                        (loop mat2 (+ r 1) (+ c 1) (+ posto 1))))
                     (else (procura (+ i 1))))))))))

;; ---------- posto sobre GF(p) (matriz de inteiros) ----------

(define (mod-norm x p) (modulo x p))

(define (mod-inverso a p)
  ;; p primo, a não divisível por p: busca direta (p pequeno)
  (let loop ((x 1))
    (cond ((>= x p) (error "sem inverso modular"))
          ((= (modulo (* a x) p) 1) x)
          (else (loop (+ x 1))))))

(define (posto-gf m p)
  (let* ((mat0 (map (lambda (linha) (map (lambda (x) (mod-norm x p)) linha)) m))
         (linhas (length mat0))
         (colunas (if (null? mat0) 0 (length (car mat0)))))
    (let loop ((mat mat0) (r 0) (c 0) (posto 0))
      (cond ((or (>= r linhas) (>= c colunas)) posto)
            (else
             (let procura ((i r))
               (cond ((>= i linhas) (loop mat r (+ c 1) posto))
                     ((not (zero? (list-ref (list-ref mat i) c)))
                      (let* ((mat1 (if (= i r) mat (lista-troca mat r i)))
                             (pivo (list-ref (list-ref mat1 r) c))
                             (inv (mod-inverso pivo p))
                             (mat2
                              (let elimina ((k 0) (acc '()))
                                (if (= k linhas)
                                    (reverse acc)
                                    (let ((linha (list-ref mat1 k)))
                                      (if (or (= k r)
                                              (zero? (list-ref linha c)))
                                          (elimina (+ k 1) (cons linha acc))
                                          (let ((fator (mod-norm
                                                        (* (list-ref linha c) inv)
                                                        p)))
                                            (elimina
                                             (+ k 1)
                                             (cons (map (lambda (x y)
                                                          (mod-norm
                                                           (- x (* fator y)) p))
                                                        linha
                                                        (list-ref mat1 r))
                                                   acc)))))))))
                        (loop mat2 (+ r 1) (+ c 1) (+ posto 1))))
                     (else (procura (+ i 1))))))))))

;; ---------- determinante inteiro e fatores invariantes ----------

;; Determinante exato de matriz quadrada de inteiros (expansão de
;; Laplace; matrizes aqui são pequenas, no máximo 6x6 nos menores).
(define (determinante-inteiro m)
  (let ((n (length m)))
    (cond ((= n 0) 1)
          ((= n 1) (caar m))
          (else
           (let loop ((j 0) (soma 0))
             (if (= j n)
                 soma
                 (let* ((menor
                         (map (lambda (linha)
                                (let retira ((k 0) (resto linha) (acc '()))
                                  (cond ((null? resto) (reverse acc))
                                        ((= k j) (retira (+ k 1) (cdr resto) acc))
                                        (else (retira (+ k 1) (cdr resto)
                                                      (cons (car resto) acc))))))
                              (cdr m)))
                        (termo (* (list-ref (car m) j)
                                  (determinante-inteiro menor))))
                   (loop (+ j 1)
                         (if (even? j) (+ soma termo) (- soma termo))))))))))

(define (subconjuntos lst k)
  (cond ((= k 0) (list '()))
        ((null? lst) '())
        (else (append (map (lambda (s) (cons (car lst) s))
                           (subconjuntos (cdr lst) (- k 1)))
                      (subconjuntos (cdr lst) k)))))

(define (intervalo n)
  (let loop ((i 0) (acc '()))
    (if (= i n) (reverse acc) (loop (+ i 1) (cons i acc)))))

;; d_k = gcd de todos os menores k x k (0 se todos nulos).
(define (gcd-menores m k)
  (let ((linhas (length m))
        (colunas (if (null? m) 0 (length (car m)))))
    (dobra-esq (lambda (g linhas-escolhidas)
             (dobra-esq (lambda (g2 colunas-escolhidas)
                      (let ((sub (map (lambda (i)
                                        (map (lambda (j)
                                               (list-ref (list-ref m i) j))
                                             colunas-escolhidas))
                                      linhas-escolhidas)))
                        (gcd g2 (abs (determinante-inteiro sub)))))
                    g
                    (subconjuntos (intervalo colunas) k)))
           0
           (subconjuntos (intervalo linhas) k))))

;; Fatores invariantes s_1 | s_2 | ... | s_r da forma normal de
;; Smith de uma matriz inteira, via s_k = d_k / d_{k-1}.
(define (fatores-invariantes m)
  (let* ((limite (min (length m) (if (null? m) 0 (length (car m)))))
         (ds (let loop ((k 1) (acc '()))
               (if (> k limite)
                   (reverse acc)
                   (loop (+ k 1) (cons (gcd-menores m k) acc))))))
    (let loop ((ds ds) (anterior 1) (acc '()))
      (cond ((null? ds) (reverse acc))
            ((zero? (car ds)) (reverse acc))
            (else (loop (cdr ds) (car ds)
                        (cons (quotient (car ds) anterior) acc)))))))

;; Torção do conúcleo de uma matriz inteira: fatores invariantes > 1.
(define (torcao-conucleo m)
  (filtra (lambda (s) (> s 1)) (fatores-invariantes m)))

(define (dobra-esq f ini lst)
  (if (null? lst) ini (dobra-esq f (f ini (car lst)) (cdr lst))))

(define (todos pred lst)
  (or (null? lst) (and (pred (car lst)) (todos pred (cdr lst)))))

(define (filtra pred lst)
  (cond ((null? lst) '())
        ((pred (car lst)) (cons (car lst) (filtra pred (cdr lst))))
        (else (filtra pred (cdr lst)))))
