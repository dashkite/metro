import assert from "@dashkite/assert"
import {test, success} from "@dashkite/amen"
import print from "@dashkite/amen-console"

import * as M from "mathjs"

import { 
  fill
  random
  repeat
  vcat
  hcat
  blockDiagonal
  wasserstein
} from "../src"

epsilon = 1e-6

do ->

  print await test "Metro", [

    test "fill", ->
      A = fill ( M.ones 3, 3 ), 2
      # ( Grid.from A ).render()

    test "block diagonal", ->
      A = M.ones 3, 3
      A.set [ 1, 1 ], 0
      B = blockDiagonal A
      # ( Grid.from A ).render()
      # ( Grid.from B ).render()

      A = blockDiagonal M.ones 1, 3
      # ( Grid.from A ).render()

    test "hcat, vcat", ->
      A = M.identity 3
      B = hcat repeat A, 3
      C = vcat repeat A, 3
      # ( Grid.from B ).render()
      # ( Grid.from C ).render()

    test "subtract", ->
      A = [ 1..5 ]
      B = [ 2..6 ]
      assert M.deepEqual ( M.ones 5 ),
        ( M.matrix M.subtract B, A )

    test "subgrid", ->

      A = M.ones 3, 3
      B = M.zeros 9, 9

      C = B.subset ( M.index ( M.range 6, 9 ), ( M.range 6, 9 ))
      assert.deepEqual ( M.zeros 3, 3 ).valueOf(), C.valueOf()

      B.subset ( M.index ( M.range 6, 9 ), ( M.range 6, 9 )), A

      assert.equal 1, B.get [ 6, 6 ]

    test "wasserstein", [

      # values in these tests are from scipy's
      # wasserstein_distance_nd
      
      test "right shape, wrong color (distilled)", ->

        A = [
          [ 0, 0.75, 0 ],
          [ 0.75, 0, 0.75 ],
          [ 0, 0.75, 0 ]
        ]

        B = [
          [ 0, 1, 0 ],
          [ 1, 0, 1 ],
          [ 0, 1, 0 ],
        ]

        assert ( 0.28451779 - ( wasserstein A, B )) < epsilon
          
      test "right shape, wrong fill (distilled)", ->

        A = [
          [ 0, 1, 0 ],
          [ 1, 0.75, 1 ],
          [ 0, 0.75, 0 ]
        ]

        B = [
          [ 0, 1, 0 ],
          [ 1, 1, 1 ],
          [ 0, 1, 0 ],
        ]

        assert ( 0.166666 - ( wasserstein A, B )) < epsilon

      test "every position wrong (distilled)", ->

        A = [
          [ 1, 0, 1 ],
          [ 0, 1, 0 ],
          [ 1, 0, 1 ]
        ]

        B = [
          [ 0, 1, 0 ],
          [ 1, 0, 1 ],
          [ 0, 1, 0 ],
        ]
        
        assert ( 0.577350 - ( wasserstein A, B )) < epsilon

      test "blank (distilled)", ->

        A = [
          [ 0, 0, 0 ],
          [ 0, 0, 0 ],
          [ 0, 0, 0 ]
        ]

        B = [
          [ 0, 1, 0 ],
          [ 1, 0, 1 ],
          [ 0, 1, 0 ],
        ]

        assert ( 1.138071 - ( wasserstein A, B )) < epsilon

      test "assymetric checkerboard", ->

        A = [
          [ 0, 1, 0 ], [ 1, 0, 1 ],
          [ 0, 1, 0 ], [ 1, 0, 1 ],
          [ 0, 1, 0 ], [ 1, 0, 1 ],
          [ 0, 1, 0 ], [ 1, 0, 1 ],
          [ 0, 1, 0 ]
        ]

        B = [
          [ 0, 1, 0 ], [ 1, 0, 1 ],
          [ 0, 1, 0 ], [ 1, 0, 1 ],
          [ 0, 1, 0 ], [ 1, 0, 1 ],
          [ 0, 1, 0 ], [ 1, 0, 1 ],
          [ 0, 1, 0 ]
        ]     

        assert.equal 0, wasserstein A, B   

      # test "benchmark", ->
      #   A = random 20, 20
      #   B = random 20, 20
      #   measurement = measure "wasserstein", ->
      #     wasserstein A, B
      #   console.log measurement

    ]

    test "reshape", [

      test "add dimension", ->

        A = M.reshape [1..9], [3, 3]
        B = M.reshape A, [ -1, 3, 3 ]
        assert.deepEqual [ 1, 2, 3 ], 
          B[ 0 ][ 0 ]

    ]

  ]




    # ]

  process.exit if success then 0 else 1
