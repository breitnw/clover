#lang racket

(require pict)

(define height 500)
(define width 1800)
(define spacing 50)

(define image-paths
  '("clover-theme-sticky-alt2.png"
    "clover-theme-felt.png"
    "clover-theme-fish.png"))

(define images
  (map bitmap image-paths))

(define images-height-scaled
  (map (λ (im) (scale im (/ height (pict-height im)))) images))

(define result
  (pin-over (ghost (rectangle width height))
            0 0
            (apply (curry ht-append spacing) images-height-scaled)))

(send (pict->bitmap result) save-file "carousel.png" 'png)
