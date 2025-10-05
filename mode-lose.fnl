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
          "As the monster grabs you in a giant bear-hug, the world slowly fades to black..."
          100 (- (/ h 3) 15) (- w 200) :center)
         (love.graphics.printf
          "Try again? [y/n]"
          15 (- (* 5 (/ h 6)) 15) (- w 30) :center))

(fn keypressed [key set-mode]
  (match key
    "y" (set-mode :mode-prolog)
    "Y" (set-mode :mode-prolog)
    "n" (love.event.quit)
    "N" (love.event.quit)))

{: activate : draw : keypressed}
