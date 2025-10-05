(import-macros {: incf} :macros)

(local countdown-time 30)
(var counter 0)
(var time 0)

(love.graphics.setNewFont 30)

(local (major minor revision) (love.getVersion))
(local fennel (require :lib.fennel))
(fn pp [x] (print (fennel.view x)))

(fn activate [])

(local story
       (.. "As you come to, you blink your eyes to clear your bleary vision. "
           "Looking around, you see that you are in a large room. "
           "Slung over your shoulder is a canvas sack. "
           "As you stand up, you have a vague recollection that there "
           "was something you needed to do... "))

(local cta
       (.. "Suddenly, across the room, you see a large, "
           "angry looking monster glaring in your direction.\n\nOh crap!"))

(fn draw []
         (local (w h _flags) (love.window.getMode))
         (love.graphics.printf
          story 15 10 (- w 30) :center)
         (love.graphics.printf
          cta 15 (- (/ h 2) 15) (- w 30) :center)
         (love.graphics.printf
          "Use the arrow keys to move.\nPress <any key> to continue..."
          15 (- (* 5 (/ h 6)) 15) (- w 30) :center))

(fn keypressed [key set-mode]
               (set-mode :mode-game))

{: activate : draw : keypressed}
