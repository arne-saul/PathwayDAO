;; title: PathwayDAO
;; version: 1.0.0
;; summary: Educational pathway coordination with program selection voting
;; description: A DAO for coordinating educational pathways where members can propose and vote on educational programs

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-voted (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-program-closed (err u104))
(define-constant err-already-member (err u105))
(define-constant err-not-member (err u106))
(define-constant err-invalid-input (err u107))

;; data vars
(define-data-var program-nonce uint u0)

;; data maps
(define-map members principal bool)

(define-map programs
  uint
  {
    proposer: principal,
    title: (string-ascii 100),
    description: (string-ascii 500),
    votes-for: uint,
    votes-against: uint,
    is-active: bool,
    created-at: uint
  }
)

(define-map program-votes
  {program-id: uint, voter: principal}
  {vote: bool}
)

(define-map member-voting-power principal uint)

;; private functions
(define-private (is-member (account principal))
  (default-to false (map-get? members account))
)

;; read only functions
(define-read-only (get-program (program-id uint))
  (map-get? programs program-id)
)

(define-read-only (get-member-status (account principal))
  (is-member account)
)

(define-read-only (get-vote (program-id uint) (voter principal))
  (map-get? program-votes {program-id: program-id, voter: voter})
)

(define-read-only (get-voting-power (account principal))
  (default-to u1 (map-get? member-voting-power account))
)

(define-read-only (get-program-count)
  (var-get program-nonce)
)

(define-read-only (get-program-results (program-id uint))
  (match (map-get? programs program-id)
    program (ok {
      votes-for: (get votes-for program),
      votes-against: (get votes-against program),
      is-active: (get is-active program)
    })
    err-not-found
  )
)

;; public functions
(define-public (join-dao)
  (let
    (
      (caller tx-sender)
    )
    (asserts! (not (is-member caller)) err-already-member)
    (map-set members caller true)
    (map-set member-voting-power caller u1)
    (ok true)
  )
)

(define-public (propose-program (title (string-ascii 100)) (description (string-ascii 500)))
  (let
    (
      (caller tx-sender)
      (program-id (+ (var-get program-nonce) u1))
    )
    (asserts! (is-member caller) err-not-member)
    (asserts! (> (len title) u0) err-invalid-input)
    (asserts! (> (len description) u0) err-invalid-input)

    (map-set programs program-id {
      proposer: caller,
      title: title,
      description: description,
      votes-for: u0,
      votes-against: u0,
      is-active: true,
      created-at: stacks-block-height
    })

    (var-set program-nonce program-id)
    (ok program-id)
  )
)

(define-public (vote-on-program (program-id uint) (vote-for bool))
  (let
    (
      (caller tx-sender)
      (program (unwrap! (map-get? programs program-id) err-not-found))
      (voting-power (get-voting-power caller))
    )
    (asserts! (is-member caller) err-not-member)
    (asserts! (get is-active program) err-program-closed)
    (asserts! (is-none (map-get? program-votes {program-id: program-id, voter: caller})) err-already-voted)

    ;; Record the vote
    (map-set program-votes {program-id: program-id, voter: caller} {vote: vote-for})

    ;; Update vote counts
    (if vote-for
      (map-set programs program-id (merge program {votes-for: (+ (get votes-for program) voting-power)}))
      (map-set programs program-id (merge program {votes-against: (+ (get votes-against program) voting-power)}))
    )

    (ok true)
  )
)

(define-public (close-program (program-id uint))
  (let
    (
      (caller tx-sender)
      (program (unwrap! (map-get? programs program-id) err-not-found))
    )
    (asserts! (or (is-eq caller (get proposer program)) (is-eq caller contract-owner)) err-unauthorized)
    (asserts! (get is-active program) err-program-closed)

    (map-set programs program-id (merge program {is-active: false}))
    (ok true)
  )
)

(define-public (update-voting-power (member principal) (new-power uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-member member) err-not-member)
    (asserts! (> new-power u0) err-invalid-input)

    (map-set member-voting-power member new-power)
    (ok true)
  )
)
