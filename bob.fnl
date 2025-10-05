(import-macros {: incf : decf} :macros)

(local images (require :images))

(var pos {:x nil :y nil})
(var delay 0)
(var ate-plant? false)
(var slipped? false)
(var ate-chicken? false)

(fn activate [board]
  (set pos.x (- board.w 1))
  (set pos.y (- board.h 1))
  (set delay 0)
  (set ate-plant? false)
  (set slipped? false)
  (set ate-chicken? false))

(fn distance [a b]
  (math.sqrt (+ (^ (- a.x b.x) 2) (^ (- a.y b.y) 2))))

(fn closest-chicken [board]
  (var nearest {})
  (for [x 1 board.w]
    (for [y 1 board.h]
      (if (= (?. board x y :type) :chicken)
          (let [dist (distance {: x : y} pos)]
            (if (and nearest.dist (< dist nearest.dist))
                (set nearest {: x : y : dist}))))))
  nearest)

(fn draw [scale]
  (love.graphics.draw images.bob (* (- pos.x 1) scale) (* (- pos.y 1) scale)))

(fn move [player board display-message]
  (if (> delay 0)
      (decf delay)
      (let [player-dist (distance player.pos pos)
            chicken (closest-chicken board)
            nearest (if (and chicken.dist (< chicken.dist player-dist)) chicken player.pos)
            dx (- nearest.x pos.x)
            dy (- nearest.y pos.y)]
        (when (or (> (math.abs dx) 0) (> (math.abs dy) 0))
          (if (> (math.abs dx) (math.abs dy))
              (set pos.x (+ pos.x (/ dx (math.abs dx))))
              (set pos.y (+ pos.y (/ dy (math.abs dy))))))
        (when (-?> board (. pos.x) (. pos.y) (. :monster-delay))
          (let [item (. board pos.x pos.y)]
            (when (and (not ate-plant?) (= item.type :plant))
              (display-message (.. "Hmm... The montser is eating the plants. "
                                   "Maybe it's a vegetarian? "
                                   "Looks like this should take it "
                                   item.monster-delay
                                   " turns."))
              (set ate-plant? true))
            (when (and (not slipped?) (= item.type :puddle))
              (display-message (.. "Whoops! The monster seems to have slipped on the puddle. "
                                   "Looks like it'll take "
                                   item.monster-delay
                                   " turns for it to get back up."))
              (set slipped? true))
            (when (and (not ate-chicken?) (= item.type :chicken))
              (display-message (.. "Oh god! The monster just ate that chicken whole! "
                                   "Seems like he made quite a mess. It should take him "
                                   item.monster-delay
                                   " turns to clean up."))
              (set ate-chicken? true))
            (set delay item.monster-delay)
            (tset board pos.x pos.y nil))))))

{: pos : activate : draw : move}
