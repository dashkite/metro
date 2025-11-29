import * as M from "mathjs"

blockDiagonal = ( A ) ->
  [ m, n ] = A.size()
  B = M.zeros ( m * n ), ( n * n )
  for i in [ 0...( m * n )] by m
    do ({ row, column, index } = {}) ->
      row = {}
      column = {}
      row.start = i
      row.end = row.start + m
      column.start = i/m * n
      column.end = column.start + n
      row.range = M.range row.start, row.end
      column.range = M.range column.start, column.end
      index = M.index row.range, column.range
      B.subset index, A
  B

export { blockDiagonal }
