;; title: crowdfund-escrow-manager
;; version: 1.0.0
;; summary: Decentralized crowdfunding with milestone-based fund releases
;; description: Manages crowdfunding campaigns with escrow, milestone tracking, and refunds

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-campaign-ended (err u104))
(define-constant err-campaign-active (err u105))
(define-constant err-goal-not-met (err u106))
(define-constant err-already-refunded (err u107))
(define-constant err-milestone-not-ready (err u108))
(define-constant err-insufficient-funds (err u109))
(define-constant err-invalid-milestone (err u110))
(define-constant err-campaign-not-ended (err u111))
(define-constant err-already-claimed (err u112))

;; Data Variables
(define-data-var campaign-nonce uint u0)

;; Data Maps
(define-map campaigns
  uint
  {
    creator: principal,
    goal: uint,
    raised: uint,
    deadline: uint,
    total-milestones: uint,
    completed-milestones: uint,
    active: bool,
    funds-released: uint,
    title: (string-ascii 100),
    description: (string-ascii 500)
  }
)

(define-map milestones
  { campaign-id: uint, milestone-id: uint }
  {
    amount: uint,
    description: (string-ascii 200),
    completed: bool,
    released: bool
  }
)

(define-map contributions
  { campaign-id: uint, contributor: principal }
  {
    amount: uint,
    refunded: bool
  }
)

(define-map campaign-contributors
  { campaign-id: uint, contributor: principal }
  bool
)

;; Private Functions
(define-private (calculate-milestone-amount (goal uint) (milestone-count uint))
  (/ goal milestone-count)
)

;; Public Functions

;; Create a new crowdfunding campaign
(define-public (create-campaign 
    (goal uint) 
    (duration uint) 
    (milestone-count uint)
    (title (string-ascii 100))
    (description (string-ascii 500)))
  (let
    (
      (campaign-id (var-get campaign-nonce))
      (deadline (+ burn-block-height duration))
      (milestone-amount (/ goal milestone-count))
    )
    (asserts! (> goal u0) err-invalid-amount)
    (asserts! (> milestone-count u0) err-invalid-milestone)
    (asserts! (> duration u0) err-invalid-amount)
    (asserts! (<= milestone-count u10) err-invalid-milestone)
    
    (map-set campaigns campaign-id {
      creator: tx-sender,
      goal: goal,
      raised: u0,
      deadline: deadline,
      total-milestones: milestone-count,
      completed-milestones: u0,
      active: true,
      funds-released: u0,
      title: title,
      description: description
    })
    
    ;; Initialize milestones
    (map-set milestones { campaign-id: campaign-id, milestone-id: u1 }
      { amount: milestone-amount, description: "", completed: false, released: false })
    (map-set milestones { campaign-id: campaign-id, milestone-id: u2 }
      { amount: milestone-amount, description: "", completed: false, released: false })
    (map-set milestones { campaign-id: campaign-id, milestone-id: u3 }
      { amount: milestone-amount, description: "", completed: false, released: false })
    (map-set milestones { campaign-id: campaign-id, milestone-id: u4 }
      { amount: milestone-amount, description: "", completed: false, released: false })
    (map-set milestones { campaign-id: campaign-id, milestone-id: u5 }
      { amount: milestone-amount, description: "", completed: false, released: false })
    (map-set milestones { campaign-id: campaign-id, milestone-id: u6 }
      { amount: milestone-amount, description: "", completed: false, released: false })
    (map-set milestones { campaign-id: campaign-id, milestone-id: u7 }
      { amount: milestone-amount, description: "", completed: false, released: false })
    (map-set milestones { campaign-id: campaign-id, milestone-id: u8 }
      { amount: milestone-amount, description: "", completed: false, released: false })
    (map-set milestones { campaign-id: campaign-id, milestone-id: u9 }
      { amount: milestone-amount, description: "", completed: false, released: false })
    (map-set milestones { campaign-id: campaign-id, milestone-id: u10 }
      { amount: milestone-amount, description: "", completed: false, released: false })
    
    (var-set campaign-nonce (+ campaign-id u1))
    (ok campaign-id)
  )
)

;; Contribute to a campaign
(define-public (contribute (campaign-id uint) (amount uint))
  (let
    (
      (campaign (unwrap! (map-get? campaigns campaign-id) err-not-found))
      (existing-contribution (default-to { amount: u0, refunded: false }
        (map-get? contributions { campaign-id: campaign-id, contributor: tx-sender })))
    )
    (asserts! (get active campaign) err-campaign-ended)
    (asserts! (<= burn-block-height (get deadline campaign)) err-campaign-ended)
    (asserts! (> amount u0) err-invalid-amount)
    
    ;; Transfer STX to contract
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    
    ;; Update contribution
    (map-set contributions
      { campaign-id: campaign-id, contributor: tx-sender }
      {
        amount: (+ (get amount existing-contribution) amount),
        refunded: false
      }
    )
    
    ;; Mark as contributor
    (map-set campaign-contributors
      { campaign-id: campaign-id, contributor: tx-sender }
      true
    )
    
    ;; Update campaign raised amount
    (map-set campaigns campaign-id
      (merge campaign { raised: (+ (get raised campaign) amount) })
    )
    
    (ok true)
  )
)

;; Complete a milestone (only campaign creator)
(define-public (complete-milestone (campaign-id uint) (milestone-id uint))
  (let
    (
      (campaign (unwrap! (map-get? campaigns campaign-id) err-not-found))
      (milestone (unwrap! (map-get? milestones { campaign-id: campaign-id, milestone-id: milestone-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get creator campaign)) err-unauthorized)
    (asserts! (>= (get raised campaign) (get goal campaign)) err-goal-not-met)
    (asserts! (not (get completed milestone)) err-already-claimed)
    (asserts! (<= milestone-id (get total-milestones campaign)) err-invalid-milestone)
    
    ;; Mark milestone as completed
    (map-set milestones
      { campaign-id: campaign-id, milestone-id: milestone-id }
      (merge milestone { completed: true })
    )
    
    ;; Update completed milestone count
    (map-set campaigns campaign-id
      (merge campaign { completed-milestones: (+ (get completed-milestones campaign) u1) })
    )
    
    (ok true)
  )
)

;; Release funds for a completed milestone
(define-public (release-milestone-funds (campaign-id uint) (milestone-id uint))
  (let
    (
      (campaign (unwrap! (map-get? campaigns campaign-id) err-not-found))
      (milestone (unwrap! (map-get? milestones { campaign-id: campaign-id, milestone-id: milestone-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get creator campaign)) err-unauthorized)
    (asserts! (get completed milestone) err-milestone-not-ready)
    (asserts! (not (get released milestone)) err-already-claimed)
    
    ;; Transfer funds to campaign creator
    (try! (as-contract (stx-transfer? (get amount milestone) tx-sender (get creator campaign))))
    
    ;; Mark milestone as released
    (map-set milestones
      { campaign-id: campaign-id, milestone-id: milestone-id }
      (merge milestone { released: true })
    )
    
    ;; Update total funds released
    (map-set campaigns campaign-id
      (merge campaign { funds-released: (+ (get funds-released campaign) (get amount milestone)) })
    )
    
    (ok true)
  )
)

;; Request refund if campaign failed
(define-public (request-refund (campaign-id uint))
  (let
    (
      (campaign (unwrap! (map-get? campaigns campaign-id) err-not-found))
      (contribution (unwrap! (map-get? contributions { campaign-id: campaign-id, contributor: tx-sender }) err-not-found))
    )
    (asserts! (> burn-block-height (get deadline campaign)) err-campaign-not-ended)
    (asserts! (< (get raised campaign) (get goal campaign)) err-goal-not-met)
    (asserts! (not (get refunded contribution)) err-already-refunded)
    (asserts! (> (get amount contribution) u0) err-invalid-amount)
    
    ;; Transfer refund to contributor
    (try! (as-contract (stx-transfer? (get amount contribution) tx-sender tx-sender)))
    
    ;; Mark as refunded
    (map-set contributions
      { campaign-id: campaign-id, contributor: tx-sender }
      (merge contribution { refunded: true })
    )
    
    (ok true)
  )
)

;; Cancel campaign (only creator, before deadline)
(define-public (cancel-campaign (campaign-id uint))
  (let
    (
      (campaign (unwrap! (map-get? campaigns campaign-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get creator campaign)) err-unauthorized)
    (asserts! (get active campaign) err-campaign-ended)
    (asserts! (<= burn-block-height (get deadline campaign)) err-campaign-ended)
    
    (map-set campaigns campaign-id
      (merge campaign { active: false })
    )
    
    (ok true)
  )
)

;; Read-Only Functions

;; Get campaign details
(define-read-only (get-campaign (campaign-id uint))
  (map-get? campaigns campaign-id)
)

;; Get milestone details
(define-read-only (get-milestone (campaign-id uint) (milestone-id uint))
  (map-get? milestones { campaign-id: campaign-id, milestone-id: milestone-id })
)

;; Get contribution details
(define-read-only (get-contribution (campaign-id uint) (contributor principal))
  (map-get? contributions { campaign-id: campaign-id, contributor: contributor })
)

;; Check if address is a contributor
(define-read-only (is-contributor (campaign-id uint) (contributor principal))
  (default-to false (map-get? campaign-contributors { campaign-id: campaign-id, contributor: contributor }))
)

;; Get current campaign count
(define-read-only (get-campaign-count)
  (ok (var-get campaign-nonce))
)

;; Check if campaign goal is met
(define-read-only (is-goal-met (campaign-id uint))
  (match (map-get? campaigns campaign-id)
    campaign (ok (>= (get raised campaign) (get goal campaign)))
    err-not-found
  )
)

;; Check if campaign is expired
(define-read-only (is-campaign-expired (campaign-id uint))
  (match (map-get? campaigns campaign-id)
    campaign (ok (> burn-block-height (get deadline campaign)))
    err-not-found
  )
)
