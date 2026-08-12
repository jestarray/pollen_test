#lang racket
(require pollen/decode txexpr)
(require pollen/setup)
(require pollen/core)
(require pollen/pagetree)

(provide (all-defined-out)) ;make everything global in this file

;(define command-char #\◊)
(module setup racket/base
  (provide (all-defined-out))
  (require pollen/setup)
  (define project-server-port 1111)
  (define publish-directory (path->complete-path (build-path 'up "publish")))
  (define current-project-root (current-directory))
  (define block-tags (append (list 'summary) default-block-tags))) ;tags that aren't wrapped in p

(define (root . elements)
  (txexpr 'root empty (decode-elements elements
                                       #:exclude-tags (list 'code 'pre 'a 'table 'figure 'figcaption) ; do not do smartquotes or dashes in code blocks or tables
                                       #:txexpr-elements-proc (compose1 decode-paragraphs)
                                       #:string-proc (compose1 smart-quotes smart-dashes))))

;String -> txexpr
;returns hashlink id of an h2
(define (h2 s)
  (define slug (string-downcase (string-replace s " " "_")))
  (txexpr
   'h2
   `((id ,slug))
   (list
    (txexpr 'a
            `((class "anchor") (href ,(string-append "#" slug)))
            '("#"))
    s)))

(define (h3 s)
  (define slug (string-downcase (string-replace s " " "_")))
  (txexpr
   'h3
   `((id ,slug))
   (list
    (txexpr 'a
            `((class "anchor") (href ,(string-append "#" slug)))
            '("#"))
    s)))
; takes a pollen ptree pageroot
(define (generate-toc root)
  ; List<Symbols> -> List<(String List<txexpr> Symbol)
  ; returns: (list h1 (list h2s...) 'filename.html)
  (define (get-headings path)
    (define imp (dynamic-require (string-append (symbol->string path) ".pm") 'doc))
    (define hd (select 'h1 imp))
    (define subs (select* 'h2 imp))
    (cond [(string? hd) (list hd (if (list? subs) subs null) path)]
          [else (raise-user-error (string-append "there was no h1 on: " (symbol->string path))) ""]))

  (define (wrap j)
    (define heading (first j))
    (define filename (symbol->string (last j)))
    (define subs (second j))
    (define h2s
      (map (lambda (anc title)
             (define attrs (get-attrs anc))
             (define hashed-url (second (second attrs)))
             (define updated-url (string-append filename hashed-url))
             (define updated-attrs (list (cons 'href (list updated-url))))
             ; (println updated-attrs)
             ; (println anc)
             (define updated-anc (txexpr (get-tag anc) updated-attrs (list title)))
             ; (println updated-anc)
             (txexpr 'li empty (list updated-anc)))
           (filter-not string? subs) (filter string? subs)))
    (txexpr 'li empty
            (list (txexpr 'a (list (cons 'href (list filename)))
                          (list heading
                                (txexpr 'ul empty h2s))))))

  ; List<Symbol> -> txexpr
  ; '(intro.html)
  (define (section items)
    (define headings (map get-headings items))
    (define section-heading (first (first headings)))
    (txexpr 'li empty (list (h2 section-heading) (txexpr 'ol '((start "0")) (map wrap headings)))))
  (txexpr 'ol '((start "0")) (map section (cdr root))))

(define ptree-example '((introduction.html learning_stages.html installation.html) (expressions.html exercise_pythag.html strings.html images.html rtfm.html variables.html functions.html parens_error.html stepper.html)))
