(import-macros {: incf} :macros)

(local countdown-time 30)
(var counter 0)
(var time 0)

(love.graphics.setNewFont 30)

(local (major minor revision) (love.getVersion))
(local fennel (require :lib.fennel))
(fn pp [x] (print (fennel.view x)))

(fn activate [])

(fn draw []
         (local (w h _flags) (love.window.getMode))
         (love.graphics.printf
          "As you shove the last egg into your bag, it combines with the dough already in there and the messy mix turns into a batter. Under the harsh sunlight, the batter rises up and forms itself into a fully baked cake! As it does, Bob (who's not actually a monster) rushes over. \"Thank you!\" he exclaims, \"I knew you'd remember it's my birthday.\""
          100 (- (/ h 3) 15) (- w 200) :center)
         (love.graphics.printf
          "Play again? [y/n]"
          15 (- (* 5 (/ h 6)) 15) (- w 30) :center))

(fn keypressed [key set-mode]
  (match key
    "y" (set-mode :mode-prolog)
    "Y" (set-mode :mode-prolog)
    "n" (love.event.quit)
    "N" (love.event.quit)))

{: activate : draw : keypressed}
