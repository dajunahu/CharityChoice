
;; title: CharityChoice
;; version: 1.0.0
;; summary: A voting system smart contract for charitable donation allocation
;; description: Allows users to vote on different charities and tracks donation allocation

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-OWNER-ONLY (err u100))
(define-constant ERR-NOT-FOUND (err u101))
(define-constant ERR-ALREADY-VOTED (err u102))
(define-constant ERR-VOTING-ENDED (err u103))
(define-constant ERR-VOTING-NOT-ENDED (err u104))
(define-constant ERR-INVALID-CHARITY (err u105))
(define-constant ERR-INSUFFICIENT-FUNDS (err u106))

;; data vars
;;
(define-data-var voting-active bool true)
(define-data-var total-votes uint u0)
(define-data-var voting-end-block uint u0)

;; data maps
;;
;; Map to store charity information
(define-map charities
  { charity-id: uint }
  {
    name: (string-ascii 50),
    description: (string-ascii 200),
    vote-count: uint,
    total-allocated: uint
  }
)

;; Map to track user votes
(define-map user-votes
  { voter: principal }
  { charity-id: uint, block-height: uint }
)

;; Map to store charity IDs for easy iteration
(define-map charity-exists
  { charity-id: uint }
  { exists: bool }
)

;; public functions
;;

;; Initialize the contract with charities
(define-public (add-charity (charity-id uint) (name (string-ascii 50)) (description (string-ascii 200)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (map-set charities
      { charity-id: charity-id }
      {
        name: name,
        description: description,
        vote-count: u0,
        total-allocated: u0
      }
    )
    (map-set charity-exists { charity-id: charity-id } { exists: true })
    (ok true)
  )
)

;; Cast a vote for a charity
(define-public (vote-for-charity (charity-id uint))
  (let
    (
      (voter tx-sender)
      (current-vote (map-get? user-votes { voter: voter }))
      (charity (map-get? charities { charity-id: charity-id }))
    )
    (asserts! (var-get voting-active) ERR-VOTING-ENDED)
    (asserts! (is-some charity) ERR-INVALID-CHARITY)
    (asserts! (is-none current-vote) ERR-ALREADY-VOTED)

    ;; Record the vote
    (map-set user-votes
      { voter: voter }
      { charity-id: charity-id, block-height: block-height }
    )

    ;; Update charity vote count
    (map-set charities
      { charity-id: charity-id }
      (merge (unwrap-panic charity) { vote-count: (+ (get vote-count (unwrap-panic charity)) u1) })
    )

    ;; Update total votes
    (var-set total-votes (+ (var-get total-votes) u1))

    (ok true)
  )
)

;; End voting (only owner)
(define-public (end-voting)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (var-set voting-active false)
    (var-set voting-end-block block-height)
    (ok true)
  )
)

;; Allocate donations based on voting results (only owner)
(define-public (allocate-donations (charity-id uint) (amount uint))
  (let
    (
      (charity (map-get? charities { charity-id: charity-id }))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (asserts! (not (var-get voting-active)) ERR-VOTING-NOT-ENDED)
    (asserts! (is-some charity) ERR-INVALID-CHARITY)

    ;; Update allocated amount
    (map-set charities
      { charity-id: charity-id }
      (merge (unwrap-panic charity) { total-allocated: (+ (get total-allocated (unwrap-panic charity)) amount) })
    )

    (ok true)
  )
)

;; read only functions
;;

;; Get charity information
(define-read-only (get-charity-info (charity-id uint))
  (map-get? charities { charity-id: charity-id })
)

;; Get user's vote
(define-read-only (get-user-vote (voter principal))
  (map-get? user-votes { voter: voter })
)

;; Check if voting is active
(define-read-only (is-voting-active)
  (var-get voting-active)
)

;; Get total votes cast
(define-read-only (get-total-votes)
  (var-get total-votes)
)

;; Get voting results summary
(define-read-only (get-voting-summary)
  {
    total-votes: (var-get total-votes),
    voting-active: (var-get voting-active),
    voting-end-block: (var-get voting-end-block)
  }
)

;; Check if charity exists
(define-read-only (charity-exists? (charity-id uint))
  (default-to false (get exists (map-get? charity-exists { charity-id: charity-id })))
)

;; private functions
;;

;; Helper function to check if user has voted
(define-private (has-user-voted (voter principal))
  (is-some (map-get? user-votes { voter: voter }))
)
