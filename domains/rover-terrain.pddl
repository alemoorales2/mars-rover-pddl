(define (domain Rover-battery4)
  (:requirements :typing :strips)

  (:types
    rover waypoint store camera mode lander objective blevel battery
    traction terrain
  )

  (:predicates
    ;; --- State predicates (original) ---
    (at ?x - rover ?y - waypoint)
    (at_lander ?x - lander ?y - waypoint)

    (equipped_for_soil_analysis ?r - rover)
    (equipped_for_rock_analysis ?r - rover)
    (equipped_for_imaging ?r - rover)

    (empty ?s - store)
    (full ?s - store)
    (store_of ?s - store ?r - rover)

    (have_rock_analysis ?r - rover ?w - waypoint)
    (have_soil_analysis ?r - rover ?w - waypoint)

    (calibrated ?c - camera ?r - rover)
    (supports ?c - camera ?m - mode)
    (calibration_target ?i - camera ?o - objective)
    (on_board ?i - camera ?r - rover)

    (available ?r - rover)

    ;; Visibility for communication (line-of-sight)
    (visible ?w - waypoint ?p - waypoint)
    (visible_from ?o - objective ?w - waypoint)

    (have_image ?r - rover ?o - objective ?m - mode)

    (communicated_soil_data ?w - waypoint)
    (communicated_rock_data ?w - waypoint)
    (communicated_image_data ?o - objective ?m - mode)

    (at_soil_sample ?w - waypoint)
    (at_rock_sample ?w - waypoint)

    (channel_free ?l - lander)

    ;; Battery modeling (original)
    (battery_installed ?r - rover ?b - battery ?bmax ?bcur - blevel)
    (lower ?l1 ?l2 - blevel)

    ;; ==========================================================
    ;; PART 4 MODIFICATIONS
    ;; ==========================================================

    ;; A) Rover traction type
    (has_traction ?r - rover ?t - traction)

    ;; B) Road representation with class/type
    ;; path(from,to,terrainClass)
    (path ?from - waypoint ?to - waypoint ?c - terrain)

    ;; C) Compatibility between traction and terrain
    (traction_ok ?t - traction ?c - terrain)
  )

  ;; ==========================================================
  ;; D) Replace movement operator: now checks path+traction_ok
  ;; ==========================================================
  (:action navigate-bat
    :parameters (?r - rover ?from - waypoint ?to - waypoint
                ?t - traction ?c - terrain
                ?b - battery ?bmax ?bcur ?bnext - blevel)
    :precondition (and
      (available ?r)
      (at ?r ?from)

      ;; New movement restriction based on terrain class + traction
      (has_traction ?r ?t)
      (path ?from ?to ?c)
      (traction_ok ?t ?c)

      ;; Battery discrete consumption (no numeric fluents in PDDL 1.2)
      (battery_installed ?r ?b ?bmax ?bcur)
      (lower ?bnext ?bcur)
    )
    :effect (and
      (not (at ?r ?from))
      (at ?r ?to)

      (not (battery_installed ?r ?b ?bmax ?bcur))
      (battery_installed ?r ?b ?bmax ?bnext)
    )
  )

  ;; ==========================================================
  ;; E) New towing movement operator
  ;; - both rovers start and end at same waypoint
  ;; - only towing rover spends battery
  ;; ==========================================================
  (:action tow-navigate-bat
    :parameters (?rtow - rover ?rtowed - rover
                ?from - waypoint ?to - waypoint
                ?t - traction ?c - terrain
                ?b - battery ?bmax ?bcur ?bnext - blevel)
    :precondition (and
      (available ?rtow)
      (available ?rtowed)

      ;; Both start at same point
      (at ?rtow ?from)
      (at ?rtowed ?from)

      ;; Only towing rover must be able to traverse the path
      (has_traction ?rtow ?t)
      (path ?from ?to ?c)
      (traction_ok ?t ?c)

      ;; Only towing rover spends battery
      (battery_installed ?rtow ?b ?bmax ?bcur)
      (lower ?bnext ?bcur)
    )
    :effect (and
      ;; Move both rovers together
      (not (at ?rtow ?from))
      (at ?rtow ?to)
      (not (at ?rtowed ?from))
      (at ?rtowed ?to)

      ;; Battery decreases only for towing rover
      (not (battery_installed ?rtow ?b ?bmax ?bcur))
      (battery_installed ?rtow ?b ?bmax ?bnext)
    )
  )

  ;; ==========================================================
  ;; Rest of actions unchanged (original)
  ;; ==========================================================

  (:action recharge
    :parameters (?r - rover ?l - lander ?w - waypoint ?b - battery ?bmax ?bcur - blevel)
    :precondition (and
      (at ?r ?w)
      (at_lander ?l ?w)
      (battery_installed ?r ?b ?bmax ?bcur)
    )
    :effect (and
      (not (battery_installed ?r ?b ?bmax ?bcur))
      (battery_installed ?r ?b ?bmax ?bmax)
    )
  )

  (:action sample_soil
    :parameters (?r - rover ?s - store ?p - waypoint)
    :precondition (and
      (at ?r ?p)
      (at_soil_sample ?p)
      (equipped_for_soil_analysis ?r)
      (store_of ?s ?r)
      (empty ?s)
    )
    :effect (and
      (not (empty ?s))
      (full ?s)
      (have_soil_analysis ?r ?p)
      (not (at_soil_sample ?p))
    )
  )

  (:action sample_rock
    :parameters (?r - rover ?s - store ?p - waypoint)
    :precondition (and
      (at ?r ?p)
      (at_rock_sample ?p)
      (equipped_for_rock_analysis ?r)
      (store_of ?s ?r)
      (empty ?s)
    )
    :effect (and
      (not (empty ?s))
      (full ?s)
      (have_rock_analysis ?r ?p)
      (not (at_rock_sample ?p))
    )
  )

  (:action drop
    :parameters (?r - rover ?s - store)
    :precondition (and
      (store_of ?s ?r)
      (full ?s)
    )
    :effect (and
      (not (full ?s))
      (empty ?s)
    )
  )

  (:action calibrate
    :parameters (?r - rover ?i - camera ?t - objective ?w - waypoint)
    :precondition (and
      (equipped_for_imaging ?r)
      (calibration_target ?i ?t)
      (at ?r ?w)
      (visible_from ?t ?w)
      (on_board ?i ?r)
    )
    :effect (calibrated ?i ?r)
  )

  (:action take_image
    :parameters (?r - rover ?p - waypoint ?o - objective ?i - camera ?m - mode)
    :precondition (and
      (calibrated ?i ?r)
      (on_board ?i ?r)
      (equipped_for_imaging ?r)
      (supports ?i ?m)
      (visible_from ?o ?p)
      (at ?r ?p)
    )
    :effect (and
      (have_image ?r ?o ?m)
      (not (calibrated ?i ?r))
    )
  )

  (:action communicate_soil_data
    :parameters (?r - rover ?l - lander ?p - waypoint ?x - waypoint ?y - waypoint)
    :precondition (and
      (at ?r ?x)
      (at_lander ?l ?y)
      (have_soil_analysis ?r ?p)
      (visible ?x ?y)
      (available ?r)
      (channel_free ?l)
    )
    :effect (and
      (not (available ?r))
      (not (channel_free ?l))
      (channel_free ?l)
      (communicated_soil_data ?p)
      (available ?r)
    )
  )

  (:action communicate_rock_data
    :parameters (?r - rover ?l - lander ?p - waypoint ?x - waypoint ?y - waypoint)
    :precondition (and
      (at ?r ?x)
      (at_lander ?l ?y)
      (have_rock_analysis ?r ?p)
      (visible ?x ?y)
      (available ?r)
      (channel_free ?l)
    )
    :effect (and
      (not (available ?r))
      (not (channel_free ?l))
      (channel_free ?l)
      (communicated_rock_data ?p)
      (available ?r)
    )
  )

  (:action communicate_image_data
    :parameters (?r - rover ?l - lander ?o - objective ?m - mode ?x - waypoint ?y - waypoint)
    :precondition (and
      (at ?r ?x)
      (at_lander ?l ?y)
      (have_image ?r ?o ?m)
      (visible ?x ?y)
      (available ?r)
      (channel_free ?l)
    )
    :effect (and
      (not (available ?r))
      (not (channel_free ?l))
      (channel_free ?l)
      (communicated_image_data ?o ?m)
      (available ?r)
    )
  )
)
