import * as M from "mathjs"
import Generic from "@dashkite/generic"
import { isNumber } from "@dashkite/joy/type"

isAny = -> true

fill = do ->

  ( Generic.make "fill" )

    .define [ isNumber, isNumber, isAny ], ( m, n, value ) ->
      fill ( M.matrix().resize [ m, n ]), value

    .define [ M.Matrix, isAny ], ( A, value ) ->
      do ({ m, n, i, j } = {}) ->
        [ m, n ] = A.size()
        for i in [ 0...m ]
          for j in [ 0...n ]
            A.set [ i, j ], value
        A
    
    .define [ M.Matrix, Function ], ( A, f ) ->
      do ({ m, n, i, j } = {}) ->
        [ m, n ] = A.size()
        for i in [ 0...m ]
          for j in [ 0...n ]
            A.set [ i, j ], ( f i, j )
        A
    
    .define [ Array, isAny ], ([ m, n ], value ) ->
      fill m, n, value

random = ( m, n ) -> 
  fill m, n, -> Math.random()

repeat = ( A, n ) ->
  A.clone() for i in [ 1..n ]

hcat = ( mx ) -> M.concat mx...

vcat = ( mx ) -> M.concat mx..., 0

export {
  fill
  random
  repeat
  hcat
  vcat
}