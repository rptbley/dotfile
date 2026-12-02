;; extends

; IntelliJ Darcula는 , 와 ; 를 키워드색(주황)으로, . 은 기본색으로 칠한다.
; 기본 쿼리는 셋을 모두 @punctuation.delimiter로 묶으므로 , ; 만 따로 잡는다. (colors/darcula-jb.lua)
[
  ","
  ";"
] @punctuation.delimiter.separator
