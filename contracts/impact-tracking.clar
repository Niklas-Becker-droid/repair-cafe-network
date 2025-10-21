;; Impact Tracking Smart Contract
;; Tracks waste reduction, community engagement, volunteer recognition, and advocacy support
;; for the distributed repair cafe network

;; Error constants
(define-constant ERR_NOT_AUTHORIZED u2001)
(define-constant ERR_ALREADY_EXISTS u2002)
(define-constant ERR_NOT_FOUND u2003)
(define-constant ERR_INVALID_INPUT u2004)
(define-constant ERR_INSUFFICIENT_PERMISSIONS u2005)
(define-constant ERR_REWARD_ALREADY_CLAIMED u2006)

;; Data variables
(define-data-var contract-owner principal tx-sender)
(define-data-var next-repair-record-id uint u1)
(define-data-var next-reward-id uint u1)
(define-data-var next-campaign-id uint u1)
(define-data-var total-items-saved uint u0)
(define-data-var total-co2-reduction uint u0)
(define-data-var total-volunteers uint u0)

;; Repair success records
(define-map repair-records uint {
  repairer: principal,
  item-type: (string-ascii 100),
  item-condition: (string-ascii 50),
  repair-category: (string-ascii 50),
  estimated-lifespan-extension: uint,
  co2-saved-kg: uint,
  cost-savings: uint,
  difficulty-level: uint,
  time-spent-minutes: uint,
  repair-date: uint,
  verified: bool,
  verifier: (optional principal)
})

;; Environmental impact calculations
(define-map item-impact-factors (string-ascii 100) {
  co2-per-year: uint,
  typical-lifespan: uint,
  manufacturing-co2: uint,
  disposal-cost: uint
})

;; Community engagement tracking
(define-map community-metrics uint {
  period-start: uint,
  period-end: uint,
  active-volunteers: uint,
  new-volunteers: uint,
  events-hosted: uint,
  participants-trained: uint,
  knowledge-transfers: uint,
  community-feedback-score: uint
})

;; Volunteer recognition and rewards
(define-map volunteer-achievements principal {
  repairs-completed: uint,
  items-saved: uint,
  co2-reduction: uint,
  mentees-trained: uint,
  tutorials-created: uint,
  events-organized: uint,
  reputation-score: uint,
  badges-earned: (list 20 (string-ascii 50)),
  last-activity: uint
})

;; Reward system
(define-map rewards uint {
  title: (string-ascii 100),
  description: (string-ascii 500),
  criteria-type: (string-ascii 50),
  threshold-value: uint,
  reward-points: uint,
  badge-name: (string-ascii 50),
  active: bool,
  created-at: uint
})

;; Volunteer reward claims
(define-map reward-claims { volunteer: principal, reward-id: uint } {
  claimed-at: uint,
  verified: bool,
  achievement-value: uint
})

;; Advocacy data collection
(define-map advocacy-campaigns uint {
  title: (string-ascii 200),
  focus-area: (string-ascii 100),
  target-policy: (string-ascii 200),
  data-points-needed: (list 10 (string-ascii 100)),
  collected-evidence: uint,
  impact-stories: uint,
  policy-maker-contacts: uint,
  campaign-status: (string-ascii 50),
  created-at: uint
})

;; Policy impact evidence
(define-map policy-evidence uint {
  campaign-id: uint,
  evidence-type: (string-ascii 100),
  data-summary: (string-ascii 1000),
  supporting-metrics: (list 5 uint),
  impact-narrative: (string-ascii 2000),
  contributor: principal,
  submission-date: uint,
  verified: bool
})

;; Public Functions

;; Record a successful repair
(define-public (record-repair
    (item-type (string-ascii 100))
    (item-condition (string-ascii 50))
    (repair-category (string-ascii 50))
    (estimated-lifespan-extension uint)
    (time-spent-minutes uint)
    (difficulty-level uint))
  (let
    (
      (record-id (var-get next-repair-record-id))
      (impact-factor (default-to 
        { co2-per-year: u50, typical-lifespan: u5, manufacturing-co2: u100, disposal-cost: u25 }
        (map-get? item-impact-factors item-type)))
      (co2-saved (/ (* (get co2-per-year impact-factor) estimated-lifespan-extension) u12))
      (cost-saved (* (get disposal-cost impact-factor) u1))
    )
    (begin
      ;; Input validation
      (asserts! (<= difficulty-level u5) (err ERR_INVALID_INPUT))
      (asserts! (> estimated-lifespan-extension u0) (err ERR_INVALID_INPUT))
      
      ;; Record the repair
      (map-set repair-records record-id {
        repairer: tx-sender,
        item-type: item-type,
        item-condition: item-condition,
        repair-category: repair-category,
        estimated-lifespan-extension: estimated-lifespan-extension,
        co2-saved-kg: co2-saved,
        cost-savings: cost-saved,
        difficulty-level: difficulty-level,
        time-spent-minutes: time-spent-minutes,
        repair-date: stacks-block-height,
        verified: false,
        verifier: none
      })
      
      ;; Update global counters
      (var-set total-items-saved (+ (var-get total-items-saved) u1))
      (var-set total-co2-reduction (+ (var-get total-co2-reduction) co2-saved))
      
      ;; Update volunteer achievements
      (unwrap-panic (update-volunteer-achievements tx-sender item-type co2-saved))
      
      (var-set next-repair-record-id (+ record-id u1))
      
      (ok record-id)
    )
  )
)

;; Set environmental impact factors for item types
(define-public (set-impact-factors
    (item-type (string-ascii 100))
    (co2-per-year uint)
    (typical-lifespan uint)
    (manufacturing-co2 uint)
    (disposal-cost uint))
  (begin
    ;; Only contract owner can set impact factors
    (asserts! (is-eq tx-sender (var-get contract-owner)) (err ERR_NOT_AUTHORIZED))
    
    (map-set item-impact-factors item-type {
      co2-per-year: co2-per-year,
      typical-lifespan: typical-lifespan,
      manufacturing-co2: manufacturing-co2,
      disposal-cost: disposal-cost
    })
    
    (ok true)
  )
)

;; Record community engagement metrics
(define-public (record-community-metrics
    (period-start uint)
    (period-end uint)
    (active-volunteers uint)
    (new-volunteers uint)
    (events-hosted uint)
    (participants-trained uint)
    (knowledge-transfers uint)
    (community-feedback-score uint))
  (let
    (
      (metrics-id (/ (+ period-start period-end) u2)) ;; Use average as ID
    )
    (begin
      ;; Basic authorization check
      (asserts! (> period-end period-start) (err ERR_INVALID_INPUT))
      (asserts! (<= community-feedback-score u10) (err ERR_INVALID_INPUT))
      
      (map-set community-metrics metrics-id {
        period-start: period-start,
        period-end: period-end,
        active-volunteers: active-volunteers,
        new-volunteers: new-volunteers,
        events-hosted: events-hosted,
        participants-trained: participants-trained,
        knowledge-transfers: knowledge-transfers,
        community-feedback-score: community-feedback-score
      })
      
      ;; Update total volunteers if this is a new high
      (if (> active-volunteers (var-get total-volunteers))
        (var-set total-volunteers active-volunteers)
        true
      )
      
      (ok true)
    )
  )
)

;; Create a reward for volunteer recognition
(define-public (create-reward
    (title (string-ascii 100))
    (description (string-ascii 500))
    (criteria-type (string-ascii 50))
    (threshold-value uint)
    (reward-points uint)
    (badge-name (string-ascii 50)))
  (let
    (
      (reward-id (var-get next-reward-id))
    )
    (begin
      ;; Only authorized users can create rewards
      (asserts! (is-eq tx-sender (var-get contract-owner)) (err ERR_NOT_AUTHORIZED))
      
      (map-set rewards reward-id {
        title: title,
        description: description,
        criteria-type: criteria-type,
        threshold-value: threshold-value,
        reward-points: reward-points,
        badge-name: badge-name,
        active: true,
        created-at: stacks-block-height
      })
      
      (var-set next-reward-id (+ reward-id u1))
      
      (ok reward-id)
    )
  )
)

;; Claim a reward based on achievements
(define-public (claim-reward (reward-id uint))
  (let
    (
      (reward (unwrap! (map-get? rewards reward-id) (err ERR_NOT_FOUND)))
      (achievements (default-to 
        { repairs-completed: u0, items-saved: u0, co2-reduction: u0, mentees-trained: u0,
          tutorials-created: u0, events-organized: u0, reputation-score: u0,
          badges-earned: (list), last-activity: u0 }
        (map-get? volunteer-achievements tx-sender)))
    )
    (begin
      ;; Check if reward is active
      (asserts! (get active reward) (err ERR_NOT_FOUND))
      
      ;; Check if already claimed
      (asserts! (is-none (map-get? reward-claims { volunteer: tx-sender, reward-id: reward-id }))
                (err ERR_REWARD_ALREADY_CLAIMED))
      
      ;; Check if criteria is met
      (asserts! (>= (get-achievement-value achievements (get criteria-type reward)) 
                   (get threshold-value reward))
                (err ERR_INSUFFICIENT_PERMISSIONS))
      
      ;; Record the claim
      (map-set reward-claims { volunteer: tx-sender, reward-id: reward-id } {
        claimed-at: stacks-block-height,
        verified: true,
        achievement-value: (get-achievement-value achievements (get criteria-type reward))
      })
      
      ;; Add badge to achievements
      (try! (add-badge-to-volunteer tx-sender (get badge-name reward)))
      
      (ok true)
    )
  )
)

;; Create advocacy campaign
(define-public (create-advocacy-campaign
    (title (string-ascii 200))
    (focus-area (string-ascii 100))
    (target-policy (string-ascii 200))
    (data-points-needed (list 10 (string-ascii 100))))
  (let
    (
      (campaign-id (var-get next-campaign-id))
    )
    (begin
      ;; Authorization check
      (asserts! (is-eq tx-sender (var-get contract-owner)) (err ERR_NOT_AUTHORIZED))
      
      (map-set advocacy-campaigns campaign-id {
        title: title,
        focus-area: focus-area,
        target-policy: target-policy,
        data-points-needed: data-points-needed,
        collected-evidence: u0,
        impact-stories: u0,
        policy-maker-contacts: u0,
        campaign-status: "active",
        created-at: stacks-block-height
      })
      
      (var-set next-campaign-id (+ campaign-id u1))
      
      (ok campaign-id)
    )
  )
)

;; Read-only functions

;; Get repair record details
(define-read-only (get-repair-record (record-id uint))
  (map-get? repair-records record-id)
)

;; Get volunteer achievements
(define-read-only (get-volunteer-achievements (volunteer principal))
  (map-get? volunteer-achievements volunteer)
)

;; Get community metrics for a period
(define-read-only (get-community-metrics (period-id uint))
  (map-get? community-metrics period-id)
)

;; Get total network impact
(define-read-only (get-total-impact)
  {
    items-saved: (var-get total-items-saved),
    co2-reduction: (var-get total-co2-reduction),
    total-volunteers: (var-get total-volunteers)
  }
)

;; Get impact factors for item type
(define-read-only (get-impact-factors (item-type (string-ascii 100)))
  (map-get? item-impact-factors item-type)
)

;; Get reward details
(define-read-only (get-reward (reward-id uint))
  (map-get? rewards reward-id)
)

;; Check if reward has been claimed
(define-read-only (has-claimed-reward (volunteer principal) (reward-id uint))
  (is-some (map-get? reward-claims { volunteer: volunteer, reward-id: reward-id }))
)

;; Get advocacy campaign details
(define-read-only (get-advocacy-campaign (campaign-id uint))
  (map-get? advocacy-campaigns campaign-id)
)

;; Private functions

;; Update volunteer achievements after a repair
(define-private (update-volunteer-achievements 
    (volunteer principal) 
    (item-type (string-ascii 100)) 
    (co2-saved uint))
  (let
    (
      (current-achievements (default-to 
        { repairs-completed: u0, items-saved: u0, co2-reduction: u0, mentees-trained: u0,
          tutorials-created: u0, events-organized: u0, reputation-score: u0,
          badges-earned: (list), last-activity: u0 }
        (map-get? volunteer-achievements volunteer)))
    )
    (map-set volunteer-achievements volunteer 
      (merge current-achievements {
        repairs-completed: (+ (get repairs-completed current-achievements) u1),
        items-saved: (+ (get items-saved current-achievements) u1),
        co2-reduction: (+ (get co2-reduction current-achievements) co2-saved),
        last-activity: stacks-block-height
      }))
    (ok true)
  )
)

;; Get achievement value by criteria type
(define-private (get-achievement-value (achievements (tuple (repairs-completed uint) (items-saved uint) 
  (co2-reduction uint) (mentees-trained uint) (tutorials-created uint) (events-organized uint) 
  (reputation-score uint) (badges-earned (list 20 (string-ascii 50))) (last-activity uint))) 
  (criteria-type (string-ascii 50)))
  (if (is-eq criteria-type "repairs-completed")
    (get repairs-completed achievements)
    (if (is-eq criteria-type "items-saved")
      (get items-saved achievements)
      (if (is-eq criteria-type "co2-reduction")
        (get co2-reduction achievements)
        (get reputation-score achievements)
      )
    )
  )
)

;; Add badge to volunteer achievements
(define-private (add-badge-to-volunteer (volunteer principal) (badge-name (string-ascii 50)))
  (let
    (
      (achievements (unwrap! (map-get? volunteer-achievements volunteer) (err ERR_NOT_FOUND)))
      (current-badges (get badges-earned achievements))
    )
    (map-set volunteer-achievements volunteer 
      (merge achievements { 
        badges-earned: (unwrap-panic (as-max-len? (append current-badges badge-name) u20))
      }))
    (ok true)
  )
)

