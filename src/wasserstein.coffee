import * as M from "mathjs"
import GLPK from "glpk.js"
import { blockDiagonal } from "./block-diagonal"
import { 
  fill
  hcat
  vcat
  repeat
} from "./helpers"

glpk = GLPK()

# specialized for arrays and p = 2
distance = ( A, B ) ->
  [ m, n ] = A.size()
  _A = A.toArray()
  _B = B.toArray()
  M.matrix (
    for ai in [ 0...m ]
      for bi in [ 0...m ]
        z = 0
        for j in [ 0...n ]
          x = _A[ ai ][ j ]
          y = _B[ bi ][ j ]
          z += ( y - x ) ** 2
        z ** 0.5
  )

normalizeWeights = ( W, n ) ->
  M.flatten if W?
    W.divide M.sum W 
  else
    fill 1, n, 1/n

unsafeWasserstein = ( P, Q, wP = null, wQ = null ) ->

  [ m, n ] = Q.size()

  C = distance P, Q
  [ mC, nC ] = C.size()

  # we can use m here for both because
  # P and Q must be the same size
  wP = normalizeWeights wP, m
  wQ = normalizeWeights wQ, m
  
  lp = {
    name: 'wasserstein',
    objective: {
      direction: glpk.GLP_MAX,
      name: 'obj',
      vars: [
        ( wP.toArray().map (( coef, i ) -> { name: "x#{ i }", coef }))...
        ( wQ.toArray().map (( coef, i ) -> { name: "y#{ i }", coef }))...
      ]
    },
    subjectTo: do ->
      result = []
      for i in [ 0...mC ]
        for j in [ 0...nC ]
          result.push
            name: "c_#{ i }_#{ j }"
            bnds:
              type: glpk.GLP_UP
              ub: C.get [ i, j ]
              lb: -Infinity
            vars: [
              { name: "x#{ i }", coef: 1 }
              { name: "y#{ j }", coef: 1 }
            ]
      result
    bounds: [
      ( Array.from length: m, 
        (( _, i ) -> 
          name: "x#{ i }", type: glpk.GLP_FR ))...
      ( Array.from length: m, 
        (( _, i ) -> 
          name: "y#{ i }", type: glpk.GLP_FR ))...
    ]
  }

  { status, result } = glpk.solve lp,
    msglev: glpk.GLP_MSG_OFF
    presol: true,

  if ( status != glpk.OPTIMAL )
    raise "No optimal solution exists"
  result.z

wasserstein = ( P, Q, wP = null, wQ = null ) ->

  P = M.matrix P
  Q = M.matrix Q

  sizeP = P.size()
  sizeQ = Q.size()

  # The scipy version allows for either 1 or 2 dimensions
  # but for now we're only concerned with matrices (2 dimensions)
  if !(( sizeP.length == 2 ) && ( sizeQ.length == 2 ))
    throw fail "Invalid input values.
      The inputs must have two dimensions."

  if !( M.deepEqual sizeP, sizeQ )
    throw new Error "Invalid input values. 
      Dimensions of inputs must be equal."

  flatP = M.flatten P
  flatQ = M.flatten Q

  infiniteP = !( flatP.toArray().every (( x ) -> Number.isFinite x ))
  infiniteQ = !( flatQ.toArray().every (( x ) -> Number.isFinite x ))

  # if data contains infinity, return infinity or not-a-number

  # if one but not both, the work is infinite, 
  # otherwise the comparison is impossible (NaN)
  if infiniteP ^ infiniteQ
    return Infinity
  else if infiniteP && infiniteQ
    return NaN

  unsafeWasserstein P, Q, wP, wQ

export { unsafeWasserstein, wasserstein }

