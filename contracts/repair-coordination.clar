;; Repair Coordination Smart Contract
;; Coordinates repair events, volunteer matching, tool libraries, and tutorial sharing
;; for the distributed repair cafe network

;; Error constants
(define-constant ERR_NOT_AUTHORIZED u1001)
(define-constant ERR_ALREADY_EXISTS u1002)
(define-constant ERR_NOT_FOUND u1003)
(define-constant ERR_INVALID_INPUT u1004)
(define-constant ERR_EVENT_FULL u1005)
(define-constant ERR_TOOL_UNAVAILABLE u1006)
(define-constant ERR_INSUFFICIENT_RATING u1007)

;; Data variables
(define-data-var contract-owner principal tx-sender)
(define-data-var next-event-id uint u1)
(define-data-var next-volunteer-id uint u1)
(define-data-var next-tool-id uint u1)
(define-data-var next-tutorial-id uint u1)

;; Data structures for repair events
(define-map repair-events uint {
  organizer: principal,
  cafe-location: (string-ascii 100),
  event-date: uint,
  max-participants: uint,
  current-participants: uint,
  skills-needed: (list 10 (string-ascii 50)),
  status: (string-ascii 20),
  created-at: uint
})

;; Volunteer profiles and skills
(define-map volunteers principal {
  volunteer-id: uint,
  skills: (list 20 (string-ascii 50)),
  experience-level: uint,
  rating: uint,
  repairs-completed: uint,
  active: bool,
  joined-at: uint
})

;; Event participation tracking
(define-map event-participants { event-id: uint, participant: principal } {
  registered-at: uint,
  attended: bool,
  role: (string-ascii 20)
})

;; Tool library inventory
(define-map tools uint {
  name: (string-ascii 100),
  category: (string-ascii 50),
  owner-cafe: (string-ascii 100),
  condition: (string-ascii 20),
  available: bool,
  last-maintenance: uint,
  borrower: (optional principal),
  due-date: (optional uint)
})

;; Tool reservations
(define-map tool-reservations { tool-id: uint, reserver: principal } {
  reservation-date: uint,
  duration-hours: uint,
  purpose: (string-ascii 200),
  status: (string-ascii 20)
})

;; Repair tutorials
(define-map tutorials uint {
  title: (string-ascii 200),
  author: principal,
  category: (string-ascii 50),
  difficulty: uint,
  estimated-time: uint,
  tools-required: (list 10 (string-ascii 50)),
  steps: (string-ascii 2000),
  upvotes: uint,
  created-at: uint
})

;; Tutorial ratings
(define-map tutorial-ratings { tutorial-id: uint, rater: principal } {
  rating: uint,
  helpful: bool,
  comment: (string-ascii 500)
})

;; Quality assurance records
(define-map safety-reports uint {
  reporter: principal,
  event-id: (optional uint),
  incident-type: (string-ascii 100),
  description: (string-ascii 1000),
  severity: uint,
  resolved: bool,
  resolution: (optional (string-ascii 500)),
  reported-at: uint
})

;; Public Functions

;; Create a new repair event
(define-public (create-repair-event 
    (cafe-location (string-ascii 100))
    (event-date uint)
    (max-participants uint)
    (skills-needed (list 10 (string-ascii 50))))
  (let
    (
      (event-id (var-get next-event-id))
    )
    (begin
      ;; Input validation
      (asserts! (> max-participants u0) (err ERR_INVALID_INPUT))
      (asserts! (> event-date stacks-block-height) (err ERR_INVALID_INPUT))
      
      ;; Create the event
      (map-set repair-events event-id {
        organizer: tx-sender,
        cafe-location: cafe-location,
        event-date: event-date,
        max-participants: max-participants,
        current-participants: u0,
        skills-needed: skills-needed,
        status: "scheduled",
        created-at: stacks-block-height
      })
      
      ;; Increment event ID counter
      (var-set next-event-id (+ event-id u1))
      
      (ok event-id)
    )
  )
)

;; Register as a volunteer
(define-public (register-volunteer 
    (skills (list 20 (string-ascii 50)))
    (experience-level uint))
  (let
    (
      (volunteer-id (var-get next-volunteer-id))
    )
    (begin
      ;; Check if already registered
      (asserts! (is-none (map-get? volunteers tx-sender)) (err ERR_ALREADY_EXISTS))
      (asserts! (<= experience-level u5) (err ERR_INVALID_INPUT))
      
      ;; Register volunteer
      (map-set volunteers tx-sender {
        volunteer-id: volunteer-id,
        skills: skills,
        experience-level: experience-level,
        rating: u3,
        repairs-completed: u0,
        active: true,
        joined-at: stacks-block-height
      })
      
      (var-set next-volunteer-id (+ volunteer-id u1))
      
      (ok volunteer-id)
    )
  )
)

;; Join a repair event
(define-public (join-event (event-id uint) (role (string-ascii 20)))
  (let
    (
      (event (unwrap! (map-get? repair-events event-id) (err ERR_NOT_FOUND)))
      (volunteer (unwrap! (map-get? volunteers tx-sender) (err ERR_NOT_AUTHORIZED)))
    )
    (begin
      ;; Check if event exists and has space
      (asserts! (< (get current-participants event) (get max-participants event)) 
                (err ERR_EVENT_FULL))
      
      ;; Check if already registered for this event
      (asserts! (is-none (map-get? event-participants { event-id: event-id, participant: tx-sender }))
                (err ERR_ALREADY_EXISTS))
      
      ;; Register for event
      (map-set event-participants { event-id: event-id, participant: tx-sender } {
        registered-at: stacks-block-height,
        attended: false,
        role: role
      })
      
      ;; Update event participant count
      (map-set repair-events event-id 
        (merge event { current-participants: (+ (get current-participants event) u1) }))
      
      (ok true)
    )
  )
)

;; Add a tool to the library
(define-public (add-tool 
    (name (string-ascii 100))
    (category (string-ascii 50))
    (owner-cafe (string-ascii 100))
    (condition (string-ascii 20)))
  (let
    (
      (tool-id (var-get next-tool-id))
    )
    (begin
      ;; Add tool to library
      (map-set tools tool-id {
        name: name,
        category: category,
        owner-cafe: owner-cafe,
        condition: condition,
        available: true,
        last-maintenance: stacks-block-height,
        borrower: none,
        due-date: none
      })
      
      (var-set next-tool-id (+ tool-id u1))
      
      (ok tool-id)
    )
  )
)

;; Borrow a tool
(define-public (borrow-tool (tool-id uint) (duration-hours uint))
  (let
    (
      (tool (unwrap! (map-get? tools tool-id) (err ERR_NOT_FOUND)))
      (volunteer (unwrap! (map-get? volunteers tx-sender) (err ERR_NOT_AUTHORIZED)))
    )
    (begin
      ;; Check if tool is available
      (asserts! (get available tool) (err ERR_TOOL_UNAVAILABLE))
      (asserts! (>= (get rating volunteer) u3) (err ERR_INSUFFICIENT_RATING))
      
      ;; Update tool status
      (map-set tools tool-id 
        (merge tool {
          available: false,
          borrower: (some tx-sender),
          due-date: (some (+ stacks-block-height duration-hours))
        }))
      
      (ok true)
    )
  )
)

;; Return a borrowed tool
(define-public (return-tool (tool-id uint))
  (let
    (
      (tool (unwrap! (map-get? tools tool-id) (err ERR_NOT_FOUND)))
    )
    (begin
      ;; Check if sender is the borrower
      (asserts! (is-eq (get borrower tool) (some tx-sender)) (err ERR_NOT_AUTHORIZED))
      
      ;; Return tool
      (map-set tools tool-id 
        (merge tool {
          available: true,
          borrower: none,
          due-date: none
        }))
      
      (ok true)
    )
  )
)

;; Create a repair tutorial
(define-public (create-tutorial
    (title (string-ascii 200))
    (category (string-ascii 50))
    (difficulty uint)
    (estimated-time uint)
    (tools-required (list 10 (string-ascii 50)))
    (steps (string-ascii 2000)))
  (let
    (
      (tutorial-id (var-get next-tutorial-id))
      (volunteer (unwrap! (map-get? volunteers tx-sender) (err ERR_NOT_AUTHORIZED)))
    )
    (begin
      ;; Input validation
      (asserts! (<= difficulty u5) (err ERR_INVALID_INPUT))
      (asserts! (>= (get experience-level volunteer) u2) (err ERR_INSUFFICIENT_RATING))
      
      ;; Create tutorial
      (map-set tutorials tutorial-id {
        title: title,
        author: tx-sender,
        category: category,
        difficulty: difficulty,
        estimated-time: estimated-time,
        tools-required: tools-required,
        steps: steps,
        upvotes: u0,
        created-at: stacks-block-height
      })
      
      (var-set next-tutorial-id (+ tutorial-id u1))
      
      (ok tutorial-id)
    )
  )
)

;; Read-only functions

;; Get event details
(define-read-only (get-event (event-id uint))
  (map-get? repair-events event-id)
)

;; Get volunteer profile
(define-read-only (get-volunteer (volunteer-address principal))
  (map-get? volunteers volunteer-address)
)

;; Get tool details
(define-read-only (get-tool (tool-id uint))
  (map-get? tools tool-id)
)

;; Get tutorial
(define-read-only (get-tutorial (tutorial-id uint))
  (map-get? tutorials tutorial-id)
)

;; Check event participation
(define-read-only (is-event-participant (event-id uint) (participant principal))
  (is-some (map-get? event-participants { event-id: event-id, participant: participant }))
)

;; Get available tools count
(define-read-only (get-available-tools-count)
  ;; This is a simplified version - in practice, you'd iterate through tools
  ;; Return the next tool ID minus 1 as an approximation
  (- (var-get next-tool-id) u1)
)

;; Private functions

;; Update volunteer rating (called internally after successful repairs)
(define-private (update-volunteer-rating (volunteer-address principal) (new-rating uint))
  (let
    (
      (volunteer (unwrap-panic (map-get? volunteers volunteer-address)))
    )
    (map-set volunteers volunteer-address 
      (merge volunteer { rating: new-rating }))
  )
)

