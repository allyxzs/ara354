;;; main.scm — ponto de entrada do ARA 354.
;;; Linguagem principal: Scheme.
;;; Álgebra Homológica em Scheme (CHICKEN), de allyxzs, família ARA.
;;; "A exatidão, medida pela homologia."
;;; Zero eggs: só unidades do núcleo + FFI na libc para sockets.

(import (chicken base)
        (chicken format)
        (chicken io)
        (chicken process-context)
        (chicken foreign))

(include "src/matrizes.scm")
(include "src/complexos.scm")
(include "src/svg.scm")
(include "src/demo.scm")
(include "src/web.scm")
(include "src/cli.scm")

(exit (executa (command-line-arguments)))
