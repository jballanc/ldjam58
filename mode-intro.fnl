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
          "Collect, or ...?" 0 (- (/ h 3) 15) w :center)
         (love.graphics.printf
          "Press <space> to start"
          0 (- (/ h 2) 15) w :center))

(fn keypressed [key set-mode]
               (match key
                 :space (set-mode :mode-prolog)))

{: activate : draw : keypressed}
