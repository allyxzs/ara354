;;; gerar-svg.scm — regenera assets/grafico.svg a partir do código.
;;; Rode com `make grafico` (ou ./bin/ara354 --csi -s tools/gerar-svg.scm
;;; a partir da raiz); o CI regenera e confere com git diff.

(import (chicken base)
        (chicken format)
        (chicken process-context))

(load "src/matrizes.scm")
(load "src/complexos.scm")
(load "src/svg.scm")

(let ((destino (let ((raiz (get-environment-variable "ARA354_HOME")))
                 (if raiz
                     (string-append raiz "/assets/grafico.svg")
                     "assets/grafico.svg"))))
  (call-with-output-file destino
    (lambda (porta) (display (grafico-svg) porta)))
  (printf "assets/grafico.svg regenerado.\n"))
