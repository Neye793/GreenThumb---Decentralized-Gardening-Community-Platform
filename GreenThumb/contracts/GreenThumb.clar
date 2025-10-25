;; GreenThumb - Digital Gardening Community Platform
;; A blockchain-based platform for garden logs, harvest records,
;; and gardener community rewards

;; Contract constants
(define-constant platform-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-input (err u104))

;; Token constants
(define-constant token-name "GreenThumb Garden Token")
(define-constant token-symbol "GTT")
(define-constant token-decimals u6)
(define-constant token-max-supply u42000000000) ;; 42k tokens with 6 decimals

;; Reward amounts (in micro-tokens)
(define-constant reward-harvest u1700000) ;; 1.7 GTT
(define-constant reward-garden u2300000) ;; 2.3 GTT
(define-constant reward-badge u8200000) ;; 8.2 GTT

;; Data variables
(define-data-var token-supply uint u0)
(define-data-var garden-id-seq uint u1)
(define-data-var harvest-id-seq uint u1)

;; Token balances
(define-map gardener-balances principal uint)

;; Gardener profiles
(define-map gardener-profiles
  principal
  {
    nickname: (string-ascii 24),
    garden-method: (string-ascii 12), ;; "organic", "hydroponic", "permaculture", "container", "traditional"
    harvests-logged: uint,
    gardens-created: uint,
    largest-yield: uint, ;; grams
    skill-rating: uint, ;; 1-5
    registered-at: uint
  }
)

;; Garden plots
(define-map garden-plots
  uint
  {
    plot-title: (string-ascii 36),
    plot-location: (string-ascii 32),
    environment-type: (string-ascii 12), ;; "indoor", "outdoor", "greenhouse", "balcony", "rooftop"
    main-crop: (string-ascii 24),
    maintenance-level: (string-ascii 8), ;; "low", "medium", "high"
    creator: principal,
    harvest-count: uint,
    success-rating: uint
  }
)

;; Harvest records
(define-map harvest-records
  uint
  {
    garden-ref: uint,
    gardener: principal,
    crop-type: (string-ascii 20),
    yield-amount: uint, ;; grams
    growth-technique: (string-ascii 16), ;; "seed", "transplant", "cutting", "division"
    harvest-notes: (string-ascii 96),
    harvest-timestamp: uint,
    organic-grown: bool
  }
)

;; Garden reviews
(define-map garden-reviews
  { garden-ref: uint, reviewer: principal }
  {
    score: uint, ;; 1-10
    feedback-text: (string-ascii 160),
    productivity-level: (string-ascii 8), ;; "excellent", "good", "fair"
    review-timestamp: uint,
    helpful-votes: uint
  }
)

;; Gardener badges
(define-map gardener-badges
  { gardener: principal, badge-type: (string-ascii 12) }
  {
    earned-at: uint,
    harvest-total: uint
  }
)

;; Helper function to get or create profile
(define-private (get-or-create-profile (gardener principal))
  (match (map-get? gardener-profiles gardener)
    existing existing
    {
      nickname: "",
      garden-method: "organic",
      harvests-logged: u0,
      gardens-created: u0,
      largest-yield: u0,
      skill-rating: u1,
      registered-at: stacks-block-height
    }
  )
)

;; Token functions
(define-read-only (get-name)
  (ok token-name)
)

(define-read-only (get-symbol)
  (ok token-symbol)
)

(define-read-only (get-decimals)
  (ok token-decimals)
)

(define-read-only (get-balance (account principal))
  (ok (default-to u0 (map-get? gardener-balances account)))
)

(define-private (mint-tokens (recipient principal) (quantity uint))
  (let (
    (current-bal (default-to u0 (map-get? gardener-balances recipient)))
    (new-bal (+ current-bal quantity))
    (new-supply (+ (var-get token-supply) quantity))
  )
    (asserts! (<= new-supply token-max-supply) err-invalid-input)
    (map-set gardener-balances recipient new-bal)
    (var-set token-supply new-supply)
    (ok quantity)
  )
)

;; Create garden plot
(define-public (create-garden-plot (plot-title (string-ascii 36)) (plot-location (string-ascii 32)) (environment-type (string-ascii 12)) (main-crop (string-ascii 24)) (maintenance-level (string-ascii 8)))
  (let (
    (garden-id (var-get garden-id-seq))
    (user-profile (get-or-create-profile tx-sender))
  )
    (asserts! (> (len plot-title) u0) err-invalid-input)
    (asserts! (> (len plot-location) u0) err-invalid-input)
    (asserts! (> (len main-crop) u0) err-invalid-input)
    
    (map-set garden-plots garden-id {
      plot-title: plot-title,
      plot-location: plot-location,
      environment-type: environment-type,
      main-crop: main-crop,
      maintenance-level: maintenance-level,
      creator: tx-sender,
      harvest-count: u0,
      success-rating: u0
    })
    
    ;; Update profile
    (map-set gardener-profiles tx-sender
      (merge user-profile {gardens-created: (+ (get gardens-created user-profile) u1)})
    )
    
    ;; Award garden creation tokens
    (try! (mint-tokens tx-sender reward-garden))
    
    (var-set garden-id-seq (+ garden-id u1))
    (print {event: "garden-plot-created", garden-id: garden-id, creator: tx-sender})
    (ok garden-id)
  )
)

;; Record harvest
(define-public (record-harvest (garden-ref uint) (crop-type (string-ascii 20)) (yield-amount uint) (growth-technique (string-ascii 16)) (harvest-notes (string-ascii 96)) (organic-grown bool))
  (let (
    (harvest-id (var-get harvest-id-seq))
    (garden (unwrap! (map-get? garden-plots garden-ref) err-not-found))
    (user-profile (get-or-create-profile tx-sender))
  )
    (asserts! (> (len crop-type) u0) err-invalid-input)
    (asserts! (> yield-amount u0) err-invalid-input)
    
    (map-set harvest-records harvest-id {
      garden-ref: garden-ref,
      gardener: tx-sender,
      crop-type: crop-type,
      yield-amount: yield-amount,
      growth-technique: growth-technique,
      harvest-notes: harvest-notes,
      harvest-timestamp: stacks-block-height,
      organic-grown: organic-grown
    })
    
    ;; Update garden harvest count
    (map-set garden-plots garden-ref
      (merge garden {harvest-count: (+ (get harvest-count garden) u1)})
    )
    
    ;; Update profile
    (let (
      (new-largest (if (> yield-amount (get largest-yield user-profile)) yield-amount (get largest-yield user-profile)))
    )
      (map-set gardener-profiles tx-sender
        (merge user-profile {
          harvests-logged: (+ (get harvests-logged user-profile) u1),
          largest-yield: new-largest,
          skill-rating: (+ (get skill-rating user-profile) (/ yield-amount u50))
        })
      )
    )
    
    ;; Award harvest tokens with bonus for large yields
    (let (
      (base-tokens reward-harvest)
      (large-yield-bonus (if (> yield-amount u50) u1000000 u0))
    )
      (try! (mint-tokens tx-sender (+ base-tokens large-yield-bonus)))
    )
    
    (var-set harvest-id-seq (+ harvest-id u1))
    (print {event: "harvest-recorded", harvest-id: harvest-id, garden-ref: garden-ref})
    (ok harvest-id)
  )
)

;; Submit garden review
(define-public (submit-garden-review (garden-ref uint) (score uint) (feedback-text (string-ascii 160)) (productivity-level (string-ascii 8)))
  (let (
    (garden (unwrap! (map-get? garden-plots garden-ref) err-not-found))
    (user-profile (get-or-create-profile tx-sender))
  )
    (asserts! (and (>= score u1) (<= score u10)) err-invalid-input)
    (asserts! (> (len feedback-text) u0) err-invalid-input)
    (asserts! (is-none (map-get? garden-reviews {garden-ref: garden-ref, reviewer: tx-sender})) err-already-exists)
    
    (map-set garden-reviews {garden-ref: garden-ref, reviewer: tx-sender} {
      score: score,
      feedback-text: feedback-text,
      productivity-level: productivity-level,
      review-timestamp: stacks-block-height,
      helpful-votes: u0
    })
    
    ;; Update garden success rating (simplified calculation)
    (let (
      (current-rating (get success-rating garden))
      (harvest-count (get harvest-count garden))
      (new-rating (if (> harvest-count u0)
                 (/ (+ (* current-rating harvest-count) score) (+ harvest-count u1))
                 score))
    )
      (map-set garden-plots garden-ref (merge garden {success-rating: new-rating}))
    )
    
    (print {event: "garden-review-submitted", garden-ref: garden-ref, reviewer: tx-sender})
    (ok true)
  )
)

;; Vote review as helpful
(define-public (mark-helpful (garden-ref uint) (reviewer principal))
  (let (
    (review (unwrap! (map-get? garden-reviews {garden-ref: garden-ref, reviewer: reviewer}) err-not-found))
  )
    (asserts! (not (is-eq tx-sender reviewer)) err-unauthorized)
    
    (map-set garden-reviews {garden-ref: garden-ref, reviewer: reviewer}
      (merge review {helpful-votes: (+ (get helpful-votes review) u1)})
    )
    
    (print {event: "review-marked-helpful", garden-ref: garden-ref, reviewer: reviewer})
    (ok true)
  )
)

;; Update gardening method
(define-public (set-garden-method (new-method (string-ascii 12)))
  (let (
    (user-profile (get-or-create-profile tx-sender))
  )
    (asserts! (> (len new-method) u0) err-invalid-input)
    
    (map-set gardener-profiles tx-sender (merge user-profile {garden-method: new-method}))
    
    (print {event: "garden-method-updated", gardener: tx-sender, method: new-method})
    (ok true)
  )
)

;; Claim gardener badge
(define-public (claim-badge (badge-type (string-ascii 12)))
  (let (
    (user-profile (get-or-create-profile tx-sender))
  )
    (asserts! (is-none (map-get? gardener-badges {gardener: tx-sender, badge-type: badge-type})) err-already-exists)
    
    ;; Check badge requirements
    (let (
      (requirements-met
        (if (is-eq badge-type "harvester-30") (>= (get harvests-logged user-profile) u30)
        (if (is-eq badge-type "planner-5") (>= (get gardens-created user-profile) u5)
        false)))
    )
      (asserts! requirements-met err-unauthorized)
      
      ;; Record badge
      (map-set gardener-badges {gardener: tx-sender, badge-type: badge-type} {
        earned-at: stacks-block-height,
        harvest-total: (get harvests-logged user-profile)
      })
      
      ;; Award badge tokens
      (try! (mint-tokens tx-sender reward-badge))
      
      (print {event: "badge-claimed", gardener: tx-sender, badge-type: badge-type})
      (ok true)
    )
  )
)

;; Update nickname
(define-public (set-nickname (new-nickname (string-ascii 24)))
  (let (
    (user-profile (get-or-create-profile tx-sender))
  )
    (asserts! (> (len new-nickname) u0) err-invalid-input)
    (map-set gardener-profiles tx-sender (merge user-profile {nickname: new-nickname}))
    (print {event: "nickname-updated", gardener: tx-sender})
    (ok true)
  )
)

;; Read-only functions
(define-read-only (get-gardener-profile (gardener principal))
  (map-get? gardener-profiles gardener)
)

(define-read-only (get-garden-plot (garden-id uint))
  (map-get? garden-plots garden-id)
)

(define-read-only (get-harvest-record (harvest-id uint))
  (map-get? harvest-records harvest-id)
)

(define-read-only (get-garden-review (garden-ref uint) (reviewer principal))
  (map-get? garden-reviews {garden-ref: garden-ref, reviewer: reviewer})
)

(define-read-only (get-badge (gardener principal) (badge-type (string-ascii 12)))
  (map-get? gardener-badges {gardener: gardener, badge-type: badge-type})
)