(define (problem roverprob_parte4)
  (:domain Rover-battery4)

  (:objects
    general - lander

    colour high_res - mode

    rover0 rover1 - rover
    rover0store rover1store - store

    waypoint0 waypoint1 waypoint2 waypoint3 - waypoint

    camera0 - camera
    objective0 objective1 - objective

    b0 b1 b2 b3 b4 b5 - blevel
    bat0 bat1 - battery

    ;; PART 4 objects
    wheels tracks legs - traction
    flat rocky sandy steep - terrain
  )

  (:init
    ;; ==========================================================
    ;; Road map (PART 4): path(from,to,terrain)
    ;; ==========================================================

    ;; From waypoint3 to waypoint1 is flat (both rovers can do it)
    (path waypoint3 waypoint1 flat)
    (path waypoint1 waypoint3 flat)

    ;; From waypoint1 to waypoint0 is sandy (wheels cannot, tracks can)
    (path waypoint1 waypoint0 sandy)
    (path waypoint0 waypoint1 sandy)

    ;; Extra roads (not strictly required, but realistic)
    (path waypoint1 waypoint2 rocky)
    (path waypoint2 waypoint1 rocky)
    (path waypoint2 waypoint3 flat)
    (path waypoint3 waypoint2 flat)

    ;; ==========================================================
    ;; Visibility for communications (line-of-sight)
    ;; ==========================================================
    (visible waypoint1 waypoint0)
    (visible waypoint0 waypoint1)
    (visible waypoint3 waypoint1)
    (visible waypoint1 waypoint3)
    (visible waypoint2 waypoint1)
    (visible waypoint1 waypoint2)

    ;; ==========================================================
    ;; Samples
    ;; ==========================================================
    (at_soil_sample waypoint0)
    (at_rock_sample waypoint0)

    ;; Lander
    (at_lander general waypoint0)
    (channel_free general)

    ;; Initial rover positions
    (at rover0 waypoint3)
    (at rover1 waypoint3)
    (available rover0)
    (available rover1)

    ;; Stores
    (store_of rover0store rover0)
    (empty rover0store)
    (store_of rover1store rover1)
    (empty rover1store)

    ;; Equipment:
    ;; rover1 is the one that can do science + images
    (equipped_for_soil_analysis rover1)
    (equipped_for_rock_analysis rover1)
    (equipped_for_imaging rover1)

    ;; ==========================================================
    ;; PART 4: traction and compatibility
    ;; ==========================================================
    (has_traction rover0 tracks)
    (has_traction rover1 wheels)

    ;; wheels works on flat and rocky, but NOT sandy
    (traction_ok wheels flat)
    (traction_ok wheels rocky)

    ;; tracks works on flat, rocky and sandy
    (traction_ok tracks flat)
    (traction_ok tracks rocky)
    (traction_ok tracks sandy)

    ;; legs example (not used)
    (traction_ok legs flat)
    (traction_ok legs rocky)
    (traction_ok legs steep)

    ;; Camera setup (on rover1)
    (on_board camera0 rover1)
    (calibration_target camera0 objective1)
    (supports camera0 colour)
    (supports camera0 high_res)

    ;; Battery levels (discrete)
    (battery_installed rover0 bat0 b4 b4)
    (battery_installed rover1 bat1 b4 b2)

    ;; Battery ordering
    (lower b0 b1)
    (lower b1 b2)
    (lower b2 b3)
    (lower b3 b4)
    (lower b4 b5)

    ;; Objective visibility:
    ;; objective1 is only visible from waypoint1 (forces rover1 to go back to waypoint1)
    (visible_from objective1 waypoint1)
    (visible_from objective0 waypoint2)
  )

  (:goal (and
    ;; Must send both analyses from waypoint0
    (communicated_soil_data waypoint0)
    (communicated_rock_data waypoint0)

    ;; Must send an image (taken at waypoint1)
    (communicated_image_data objective1 high_res)
  ))
)
