(local images (require :images))

(var pos {:x nil :y nil})

(fn activate [board]
  (set pos.x 2)
  (set pos.y 2))

(fn draw [scale]
  (love.graphics.draw images.player (* (- pos.x 1) scale) (* (- pos.y 1) scale)))

(fn move [{: x : y} board collect-item]
  (let [new-x (+ pos.x x)
        new-y (+ pos.y y)]
    (when (not (-?> board (. new-x) (. new-y) (. :impassible)))
      (set pos.x new-x)
      (set pos.y new-y))
    (when (-?> board (. new-x) (. new-y) (. :collectable))
      (collect-item (. board new-x new-y) new-x new-y))))

{: pos : activate : draw : move}
