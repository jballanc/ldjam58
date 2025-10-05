(local fennel (require :lib.fennel))
(import-macros {: incf : decf} :macros)

(local scale 20)

(var board {})

(local player (require :player))
(local bob (require :bob))
(local images (require :images))

(var steps 0)
(var chickens-ate 0)

(var question-display nil)
(var message-display nil)
(fn display-message [msg]
  (set message-display msg))

(fn pp [x] (print (fennel.view x)))

(fn distance [a b]
  (math.sqrt (+ (^ (- a.x b.x) 2) (^ (- a.y b.y) 2))))

(fn make-wall []
  {:type :wall
   :impassible true})

(fn draw-rect [x y r g b]
  (love.graphics.setColor r g b)
  (love.graphics.rectangle
   "fill"
   (* (- x 1) scale)
   (* (- y 1) scale)
   scale
   scale))

(fn draw-img [x y image]
  (love.graphics.draw
   image
   (* (- x 1) scale)
   (* (- y 1) scale)))

(fn draw-item [x y item]
  (case item.type
         :wall (draw-img x y images.wall)
         :seed (draw-img x y images.seed)
         :plant (draw-img x y images.plant)
         :water (draw-img x y images.water)
         :puddle (draw-img x y images.puddle)
         :egg (draw-img x y images.egg)
         :chicken (draw-img x y images.chicken)
         _ (do
             (love.graphics.setColor 1 1 1)
             (love.graphics.rectangle "fill" (* (- x 1) scale) (* (- y 1) scale) scale scale))))

(fn draw-board []
  (for [x 1 board.w]
    (for [y 1 board.h]
      (let [item (or (?. board x y) {})]
       (draw-item x y item)))))

(fn draw-stats []
  (let [left (+ (* scale board.w) 5)
        (w _h _flags) (love.window.getMode)
        width (- w left 5)]
    (love.graphics.printf
     (: "Steps:\n%i" :format steps)
     left 15 (* 2 width) :center 0 0.5 0.5)))

(fn draw-message []
  (let [x (* (/ board.w 4) scale)
          y (* (/ board.h 4) scale)
          w (* (/ board.w 2) scale)
          h (* (/ board.h 2) scale)]
      (love.graphics.setColor 0.1 0.1 0.1)
      (love.graphics.rectangle "fill" x y w h)
      (love.graphics.setColor 0.8 0.8 0.8)
      (love.graphics.setLineWidth 5)
      (love.graphics.rectangle "line" x y w h)
      (love.graphics.printf message-display
       (+ x 15) (+ y 15) (* 2 (- w 30)) :center 0 0.5 0.5)
      (love.graphics.printf
       "Press <any> key to continue..."
       (+ x 15) (- (+ y h) 30) (* 2 (- w 30)) :center 0 0.5 0.5)))

(fn move-chickens []
  (for [x 1 board.w]
    (for [y 1 board.h]
      (when (= (?. board x y :type) :chicken)
        (let [chicken (. board x y)
              moves [{:dx (if (< x (- board.w 3)) 1 0) :dy 0}
                     {:dx (if (< 3 x) -1 0) :dy 0}
                     {:dx 0 :dy (if (< y (- board.h 3)) 1 0)}
                     {:dx 0 :dy (if (< 3 y) -1 0)}]
              move (. moves (math.random (length moves)))]
          (tset board x y nil)
          (tset board (+ x move.dx) (+ y move.dy) chicken))))))

;;---- BAG ----

(var bag {})

(fn add-to-bag [item set-mode]
  (tset board question-display.x question-display.y nil)
  (if (= 3 (length bag))
      (if (and (= item.type :seed)
               (= (. bag 1 :type) :seed)
               (= (. bag 2 :type) :seed)
               (= (. bag 3 :type) :seed))
          (do
            (display-message (.. "As you attempt to cram another seed into your bag, "
                                 "your crushing force smashes them all to small bits. "
                                 "Seems like you made some flour..."))
            (tset bag 1 {:type :flour})
            (tset bag 2 nil)
            (tset bag 3 nil))
          (and (= item.type :water)
               (or (= (. bag 1 :type) :flour)
                   (= (. bag 2 :type) :flour)
                   (= (. bag 3 :type) :flour)))
          (do
            (display-message (.. "As you toss the bucket of water into your bag, "
                                 "it gets all over the flour that was already in there. "
                                 "Seems like you've made some sort of dough..."))
            (tset bag 1 {:type :dough})
            (tset bag 2 nil)
            (tset bag 3 nil))
          (and (= item.type :egg)
               (or (= (. bag 1 :type) :dough)
                   (= (. bag 2 :type) :dough)
                   (= (. bag 3 :type) :dough)))
          (set-mode :mode-win)
          (tset bag 3 nil)))
  (table.insert bag 1 question-display.item))

(fn draw-bag []
  (let [left (+ (* scale board.w) 15)
        (w _h _flags) (love.window.getMode)
        width (- w left 15)
        top (* (/ board.h 2) scale)]
    (love.graphics.setLineWidth 8)
    (love.graphics.setColor 0.8 0.8 0.8)
    (love.graphics.printf
     "Bag:"
     left top (* 2 width) :left 0 0.5 0.5)
    (for [i 1 3]
      (let [x left
            y (+ top (* (- i 1) width) 25)]
        (love.graphics.setColor 0.5 0.5 0.5)
        (love.graphics.rectangle "line" x y width width)
        (love.graphics.setColor 1 1 1)
        (love.graphics.rectangle "fill" (+ x 8) (+ y 8) (- width 16) (- width 16))
        (when (. bag i)
          (let [item (. bag i)]
            (love.graphics.draw (. images item.type) (+ x 15) (+ y 15))))))))


;;---- ITEMS ----

(var item-prob 25)
(var item-rad 10)
(var seed-collected? false)
(var water-collected? false)

(fn spawn-items []
  (when (< (math.random 100) item-prob)
     (let [item (if (not seed-collected?)
                    :seed
                    (not water-collected?)
                    (. [:seed :water] (math.random 2))
                    (. [:seed :water :egg] (math.random 3)))]
       (var item-pos {:x (math.random 2 (- board.w 2)) :y (math.random 2 (- board.h 2))})
       (while (> (distance player.pos item-pos) item-rad)
         (set item-pos {:x (math.random 2 (- board.w 2)) :y (math.random 2 (- board.h 2))}))
       (tset board item-pos.x item-pos.y {:type item :collectable true}))))

(var alt-item-msgs {})

(fn collect-item [item x y]
  (match item.type
    :seed (do
            (set seed-collected? true)
            (set item-prob 20)
            (set item-rad 15)
            (set question-display {:name "Seed"
                                  :alt-action "Plant"
                                  :alt-message "The seed sprouted into a plant, as if by magic!"
                                  :alt-item {:type :plant :monster-delay 1}
                                  :selected :collect
                                  : item : x : y}))
    :water (do
             (set water-collected? true)
             (set item-prob 15)
             (set item-rad 20)
             (set question-display {:name "Bucket of Water"
                                    :alt-action "Spill on the Ground"
                                    :alt-message "Great, you've made a puddle..."
                                    :alt-item {:type :puddle :monster-delay 2}
                                    :selected :collect
                                    : item : x : y}))
    :egg (set question-display {:name "Egg"
                                :alt-action "Lay it Down"
                                :alt-message "The egg begins to crack, and a fully grown chicken emerges. I bet you're glad you didn't hard-boil that one!"
                                :alt-item {:type :chicken :monster-delay 3}
                                :selected :collect
                                : item : x : y})))

(fn draw-question []
  (let [x (* (/ board.w 4) scale)
          y (* (/ board.h 4) scale)
          w (* (/ board.w 2) scale)
          h (* (/ board.h 2) scale)]
      (love.graphics.setColor 0.1 0.1 0.1)
      (love.graphics.rectangle "fill" x y w h)
      (love.graphics.setColor 0.8 0.8 0.8)
      (love.graphics.setLineWidth 5)
      (love.graphics.rectangle "line" x y w h)
      (love.graphics.printf
       (.. "You see here a " question-display.name
           ". Would you like to collect it and put it in your bag? Or...?\n\n"
           (if (= question-display.selected :collect) "-> " "   ") " Collect\n\n-or-\n\n"
           (if (= question-display.selected :alt) "-> " "   ") " " question-display.alt-action)
       (+ x 15) (+ y 15) (* 2 (- w 30)) :center 0 0.5 0.5)
      (love.graphics.printf
       "Press <return> to select"
       (+ x 15) (- (+ y h) 30) (* 2 (- w 30)) :center 0 0.5 0.5)))

;;---- GAME LOOP ----

(fn activate []
  (set board {:x 0 :y 0 :w 32 :h 32})
  (setmetatable board {:__index (fn [t key]
                                  (let [new-tbl {}]
                                    (rawset t key new-tbl)
                                    new-tbl))})
  (set bag {:x (* board.w scale) :y 0 :w 4 :h 10})
  (set steps 0)
  (set chickens-ate 0)
  (set seed-collected? false)
  (set water-collected? false)
  (for [x 1 board.w]
    (tset board x 1 (make-wall))
    (tset board x board.h (make-wall)))
  (for [y 2 (- board.h 1)]
    (tset board 1 y (make-wall))
    (tset board board.w y (make-wall)))
  (player.activate board)
  (bob.activate board))

(fn draw []
  (draw-board)
  (draw-stats)
  (draw-bag)
  (local (w h _flags) (love.window.getMode))
  (player.draw scale)
  (bob.draw scale)
  (when question-display (draw-question))
  (when message-display (draw-message)))

(fn keypressed [key set-mode]
  (if question-display
      (match key
        :up (set question-display.selected :collect)
        :down (set question-display.selected :alt)
        :return (do
                  (if (= question-display.selected :collect)
                      (do
                        (print "Question display:")
                        (pp question-display)
                        (add-to-bag question-display.item set-mode))
                      (do
                        (when (not (. alt-item-msgs question-display.alt-item))
                          (display-message question-display.alt-message)
                          (tset alt-item-msgs question-display.alt-item true))
                        (tset board question-display.x question-display.y question-display.alt-item)))
                  (set question-display nil)))
      message-display
      (do
        (set message-display nil))
      (let [player-move (match key
                          :left {:x -1 :y 0}
                          :right {:x 1 :y 0}
                          :up {:x 0 :y -1}
                          :down {:x 0 :y 1})]
        (when player-move (player.move player-move board collect-item))
        (incf steps)
        (spawn-items)
        (move-chickens)
        (bob.move player board display-message)
        (when (and (= bob.pos.x player.pos.x)
                   (= bob.pos.y player.pos.y))
          (set-mode :mode-lose)))))

{: activate : draw : keypressed}
