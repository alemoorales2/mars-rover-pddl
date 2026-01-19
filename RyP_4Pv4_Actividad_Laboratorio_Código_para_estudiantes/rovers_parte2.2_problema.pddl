(define (problem roverprob_parte2_2) (:domain Rover-battery)
(:objects
    general - Lander
    colour high_res low_res - Mode
    rover0 rover1 - Rover
    rover0store rover1store - Store
    waypoint0 waypoint1 waypoint2 waypoint3 - Waypoint
    camera0 - Camera
    objective0 objective1 - Objective
    b0 b1 b2 b3 b4 b5 - Blevel
    bat0 bat1 - Battery
    )
(:init
    (visible waypoint1 waypoint0)
    (visible waypoint0 waypoint1)
    (visible waypoint2 waypoint0)
    (visible waypoint0 waypoint2)
    (visible waypoint2 waypoint1)
    (visible waypoint1 waypoint2)
    (visible waypoint3 waypoint0)
    (visible waypoint0 waypoint3)
    (visible waypoint3 waypoint1)
    (visible waypoint1 waypoint3)
    (visible waypoint3 waypoint2)
    (visible waypoint2 waypoint3)
    (at_soil_sample waypoint0)
    (at_rock_sample waypoint1)
    (at_soil_sample waypoint2)
    (at_rock_sample waypoint2)
    (at_soil_sample waypoint3)
    (at_rock_sample waypoint3)
    (at_lander general waypoint0)
    (channel_free general)
    ; posiciones iniciales de los rovers
    (at rover0 waypoint3)
    (at rover1 waypoint0)
    (available rover0)
    (available rover1)
    ; stores para ambos rovers
    (store_of rover0store rover0)
    (store_of rover1store rover1)
    (empty rover0store)
    (empty rover1store)
    ; capacidades de ambos rovers
    (equipped_for_soil_analysis rover0)
    (equipped_for_rock_analysis rover0)
    (equipped_for_imaging rover0)
    (equipped_for_soil_analysis rover1)
    (equipped_for_rock_analysis rover1)
    ; movilidad: aristas (simetricas) para ambos rovers
    (can_traverse rover0 waypoint3 waypoint0)
    (can_traverse rover0 waypoint0 waypoint3)
    (can_traverse rover0 waypoint3 waypoint1)
    (can_traverse rover0 waypoint1 waypoint3)
    (can_traverse rover0 waypoint1 waypoint2)
    (can_traverse rover0 waypoint2 waypoint1)
    (can_traverse rover1 waypoint3 waypoint0)
    (can_traverse rover1 waypoint0 waypoint3)
    (can_traverse rover1 waypoint3 waypoint1)
    (can_traverse rover1 waypoint1 waypoint3)
    (can_traverse rover1 waypoint1 waypoint2)
    (can_traverse rover1 waypoint2 waypoint1)
    ; camara en rover0
    (on_board camera0 rover0)
    ; permitir calibrar la camara para ambos objetivos
    (calibration_target camera0 objective1)
    (calibration_target camera0 objective0)
    (supports camera0 colour)
    (supports camera0 high_res)
    ; Baterias instaladas inicialmente en ambos rovers con nivel b4
    (battery_installed rover0 bat0 b4 b4)
    (battery_installed rover1 bat1 b4 b4)
    ; Niveles de bateria
    (lower b0 b1) (lower b1 b2) (lower b2 b3) (lower b3 b4) (lower b4 b5)
    ; Visibilidad de objetivos (como en el original)
    (visible_from objective0 waypoint0)
    (visible_from objective0 waypoint1)
    (visible_from objective0 waypoint2)
    (visible_from objective0 waypoint3)
    (visible_from objective1 waypoint0)
    (visible_from objective1 waypoint1)
    (visible_from objective1 waypoint2)
)

(:goal (and
   ; comunicar los datos de todas las muestras de suelo
   (communicated_soil_data waypoint0)
   (communicated_soil_data waypoint2)
   (communicated_soil_data waypoint3)
   ; comunicar los datos de todas las muestras de roca
   (communicated_rock_data waypoint1)
   (communicated_rock_data waypoint2)
   (communicated_rock_data waypoint3)
    ; se saquen las fotografias de todos los objetivos en ambos modos (colour y high_res)
   (have_image rover0 objective0 colour)
   (have_image rover0 objective0 high_res)
   (have_image rover0 objective1 colour)
   (have_image rover0 objective1 high_res)
   )
)
)
