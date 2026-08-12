#lang pollen
◊(require "index.ptree")
◊(define prev-page (previous here))
◊(define next-page (next here))
◊;doc is imported from .ptree
◊(define toc-list (generate-toc doc))

◊h1{Hello World}
◊h3{Subheading}
◊toc-list