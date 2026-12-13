;;; web.scm — servidor HTTP mínimo do ARA 354.
;;; Sockets POSIX via FFI (foreign-declare) direto na libc:
;;; zero eggs, só o núcleo do CHICKEN. Ouve só em 127.0.0.1.

(foreign-declare "
#include <sys/socket.h>
#include <netinet/in.h>
#include <arpa/inet.h>
#include <unistd.h>
#include <string.h>

static int ara354_listen(int porta) {
  int fd = socket(AF_INET, SOCK_STREAM, 0);
  if (fd < 0) return -1;
  int sim = 1;
  setsockopt(fd, SOL_SOCKET, SO_REUSEADDR, &sim, sizeof(sim));
  struct sockaddr_in end;
  memset(&end, 0, sizeof(end));
  end.sin_family = AF_INET;
  end.sin_port = htons((unsigned short)porta);
  end.sin_addr.s_addr = htonl(0x7f000001); /* 127.0.0.1 */
  if (bind(fd, (struct sockaddr *)&end, sizeof(end)) < 0) {
    close(fd); return -2;
  }
  if (listen(fd, 16) < 0) { close(fd); return -3; }
  return fd;
}
static int ara354_accept(int srv) { return accept(srv, 0, 0); }
static char ara354_buf[8192];
static int ara354_read(int fd) {
  int total = 0;
  while (total < (int)sizeof(ara354_buf) - 1) {
    int n = (int)read(fd, ara354_buf + total,
                      (int)sizeof(ara354_buf) - 1 - total);
    if (n <= 0) break;
    total += n;
    ara354_buf[total] = 0;
    if (strstr(ara354_buf, \"\\r\\n\\r\\n\") ||
        strstr(ara354_buf, \"\\n\\n\")) break;
  }
  ara354_buf[total] = 0;
  return total;
}
static const char *ara354_buffer(void) { return ara354_buf; }
static int ara354_write(int fd, const char *buf, int tamanho) {
  int feito = 0;
  while (feito < tamanho) {
    int n = (int)write(fd, buf + feito, tamanho - feito);
    if (n <= 0) return -1;
    feito += n;
  }
  return feito;
}
static void ara354_close(int fd) { close(fd); }
")

(define ara-listen (foreign-lambda int "ara354_listen" int))
(define ara-accept (foreign-lambda int "ara354_accept" int))
(define ara-read (foreign-lambda int "ara354_read" int))
(define ara-buffer (foreign-lambda c-string "ara354_buffer"))
(define ara-write (foreign-lambda int "ara354_write" int c-string int))
(define ara-close (foreign-lambda void "ara354_close" int))

;; ---------- utilidades de texto ----------

(define (divide-string s separador)
  (let loop ((inicio 0) (acc '()))
    (let ((pos (string-index s separador inicio)))
      (if pos
          (loop (+ pos 1) (cons (substring s inicio pos) acc))
          (reverse (cons (substring s inicio) acc))))))

(define (string-index s ch . inicio)
  (let ((n (string-length s))
        (i0 (if (pair? inicio) (car inicio) 0)))
    (let loop ((i i0))
      (cond ((>= i n) #f)
            ((char=? (string-ref s i) ch) i)
            (else (loop (+ i 1)))))))

(define (parametros query)
  (if (or (not query) (equal? query ""))
      '()
      (map (lambda (par)
             (let ((pos (string-index par #\=)))
               (if pos
                   (cons (substring par 0 pos) (substring par (+ pos 1)))
                   (cons par ""))))
           (divide-string query #\&))))

(define (parametro params nome)
  (let ((par (assoc nome params)))
    (and par (cdr par))))

(define (inteiro-de texto)
  (and texto
       (let ((n (string->number texto)))
         (and n (integer? n) (exact? n) n))))

;; ---------- JSON à mão ----------

(define (json-lista-numeros lst)
  (string-append "[" (string-join (map number->string lst) ",") "]"))

(define (json-complexo c)
  (string-append
   "{\"nome\":\"" (complexo-nome c) "\""
   ",\"dims\":" (json-lista-numeros (complexo-dims c))
   ",\"bettiQ\":" (json-lista-numeros (betti-q c))
   ",\"bettiGF2\":" (json-lista-numeros (betti-gf c 2))
   ",\"cohomologiaQ\":" (json-lista-numeros (betti-cohomologia-q c))
   ",\"euler\":" (number->string (euler-complexo c))
   ",\"poincare\":\"" (poincare-texto (betti-q c)) "\""
   ",\"d2zero\":" (if (complexo-valido? c) "true" "false")
   "}\n"))

(define (json-erro mensagem)
  (string-append "{\"erro\":\"" mensagem "\"}\n"))

(define (pagina-inicial)
  (string-append
   "<!DOCTYPE html>\n"
   "<html lang=\"pt-BR\">\n"
   "<head><meta charset=\"utf-8\">"
   "<title>ARA 354 — Álgebra Homológica</title></head>\n"
   "<body style=\"background:#0d1117;color:#e6edf3;"
   "font-family:monospace;text-align:center\">\n"
   "<h1>ARA 354 — Álgebra Homológica em Scheme</h1>\n"
   "<p><em>\"A exatidão, medida pela homologia.\"</em></p>\n"
   "<img src=\"/api/grafico.svg\" alt=\"Complexos de cadeias\" "
   "width=\"760\">\n"
   "<p>API: /api/complexo?nome=esfera · /api/complexo?nome=rp2 · "
   "/api/ext?n=6&amp;m=4</p>\n"
   "</body></html>\n"))

;; ---------- roteamento ----------

;; Devolve (codigo tipo corpo).
(define (trata-requisicao metodo caminho query)
  (cond
   ((not (equal? metodo "GET"))
    (list 405 "application/json; charset=utf-8"
          (json-erro "método não permitido")))
   ((equal? caminho "/")
    (list 200 "text/html; charset=utf-8" (pagina-inicial)))
   ((equal? caminho "/api/grafico.svg")
    (list 200 "image/svg+xml; charset=utf-8" (grafico-svg)))
   ((equal? caminho "/api/complexo")
    (let* ((params (parametros query))
           (nome (parametro params "nome"))
           (c (and nome (complexo-por-nome nome))))
      (if c
          (list 200 "application/json; charset=utf-8" (json-complexo c))
          (list 400 "application/json; charset=utf-8"
                (json-erro
                 "nome inválido (use esfera, circulo, toro, rp2, aciclico, koszul)")))))
   ((equal? caminho "/api/ext")
    (let* ((params (parametros query))
           (n (inteiro-de (parametro params "n")))
           (m (inteiro-de (parametro params "m"))))
      (if (and n m (>= n 1) (<= n 1000) (>= m 1) (<= m 1000))
          (list 200 "application/json; charset=utf-8"
                (string-append
                 "{\"n\":" (number->string n)
                 ",\"m\":" (number->string m)
                 ",\"ext1\":\"Z/" (number->string n) "\""
                 ",\"tor1\":\"Z/" (number->string (tor-ordem n m)) "\""
                 ",\"tor0\":\"Z/" (number->string (coker-ordem n m)) "\""
                 ",\"gcd\":" (number->string (gcd n m)) "}\n"))
          (list 400 "application/json; charset=utf-8"
                (json-erro "parâmetros: n e m inteiros entre 1 e 1000")))))
   (else
    (list 404 "application/json; charset=utf-8"
          (json-erro (string-append "rota não encontrada: " caminho))))))

(define (resposta-http codigo tipo corpo)
  (let ((razao (cond ((= codigo 200) "OK")
                     ((= codigo 400) "Bad Request")
                     ((= codigo 404) "Not Found")
                     ((= codigo 405) "Method Not Allowed")
                     (else "Erro"))))
    (string-append
     "HTTP/1.1 " (number->string codigo) " " razao "\r\n"
     "Content-Type: " tipo "\r\n"
     "Content-Length: " (number->string (string-length corpo)) "\r\n"
     "Connection: close\r\n"
     "\r\n"
     corpo)))

(define (serve porta)
  (let ((srv (ara-listen porta)))
    (when (< srv 0)
      (fprintf (current-error-port)
               "Erro: não consegui ouvir em 127.0.0.1:~a (código ~a)\n"
               porta srv)
      (exit 1))
    (printf "ARA 354 ouvindo em http://127.0.0.1:~a/ (Ctrl+C para parar)\n"
            porta)
    (flush-output)
    (let loop ()
      (let ((fd (ara-accept srv)))
        (when (>= fd 0)
          (let* ((n (ara-read fd))
                 (requisicao (if (> n 0) (ara-buffer) ""))
                 (primeira-linha
                  (let ((pos (string-index requisicao #\newline)))
                    (if pos (substring requisicao 0 pos) requisicao)))
                 (partes (divide-string primeira-linha #\space))
                 (metodo (if (pair? partes) (car partes) ""))
                 (alvo (if (and (pair? partes) (pair? (cdr partes)))
                           (cadr partes)
                           "/"))
                 (qpos (string-index alvo #\?))
                 (caminho (if qpos (substring alvo 0 qpos) alvo))
                 (query (if qpos (substring alvo (+ qpos 1)) #f))
                 (resposta (trata-requisicao metodo caminho query))
                 (texto (resposta-http (car resposta) (cadr resposta)
                                       (caddr resposta))))
            (ara-write fd texto (string-length texto))
            (ara-close fd))))
      (loop))))
