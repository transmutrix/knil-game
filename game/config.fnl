; A shared table of feature flags, debug options, etc.

(local cfg {

 ; -- debug -----------------------------------------------
 :debug true
 :live-code :frame ; nil, :key, or :frame

 ; -- base systems ----------------------------------------
 :gc-step-size 1024 ; in Kilobytes
 :gc-frame-budget 0.002 ; in seconds
 :gc-max-mem 16 ; in Megabytes

 ; -- feature flags ---------------------------------------

 })

cfg
