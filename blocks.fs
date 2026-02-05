: words latest @ begin 3 - dup over 2+ c@ $7f and
  dup >r - r> type spc> @ dup 0 = until ;
: >r? r> r> rot >r >r >r ;  ( a R: b -- R: a b )
: r>? r> r> r> nrot >r >r ; ( R: a b -- a R: b )
: dump ( a n -- ) >r begin nl> ':' emit dup .x spc>
  4 >r begin dup c@ dup .x >r? 1+ dup c@ dup .x >r? 1+ spc> next
  8 >r begin r>? next 8 >r begin dup $20 < if drop '.' then emit
  next next drop ;
