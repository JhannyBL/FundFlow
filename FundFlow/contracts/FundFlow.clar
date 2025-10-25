;; FundFlow - Quadratic Funding Platform
;; A decentralized quadratic funding protocol on Stacks

;; Constants
(define-constant contract-admin tx-sender)
(define-constant err-admin-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-campaign-not-active (err u104))
(define-constant err-campaign-ended (err u105))
(define-constant err-already-donated (err u106))
(define-constant err-unauthorized (err u107))

;; Data Variables
(define-data-var campaign-counter uint u0)
(define-data-var service-fee-percentage uint u200) ;; 2% (in basis points)

;; Data Maps
(define-map funding-campaigns
  uint
  {
    title: (string-ascii 50),
    details: (string-ascii 500),
    initiator: principal,
    match-fund: uint,
    total-raised: uint,
    start-height: uint,
    end-height: uint,
    active: bool,
    completed: bool
  }
)

(define-map proposals
  { campaign-id: uint, proposal-id: uint }
  {
    creator: principal,
    title: (string-ascii 50),
    details: (string-ascii 500),
    amount-raised: uint,
    backer-count: uint,
    active: bool
  }
)

(define-map proposal-counter
  uint
  uint
)

(define-map donations
  { campaign-id: uint, proposal-id: uint, donor: principal }
  {
    amount: uint,
    height: uint
  }
)

(define-map proposal-backers
  { campaign-id: uint, proposal-id: uint }
  (list 1000 principal)
)

;; Read-only functions
(define-read-only (get-funding-campaign (campaign-id uint))
  (map-get? funding-campaigns campaign-id)
)

(define-read-only (get-proposal (campaign-id uint) (proposal-id uint))
  (map-get? proposals { campaign-id: campaign-id, proposal-id: proposal-id })
)

(define-read-only (get-donation (campaign-id uint) (proposal-id uint) (donor principal))
  (map-get? donations { campaign-id: campaign-id, proposal-id: proposal-id, donor: donor })
)

(define-read-only (get-campaign-counter)
  (var-get campaign-counter)
)

(define-read-only (get-proposal-count (campaign-id uint))
  (default-to u0 (map-get? proposal-counter campaign-id))
)

;; Helper function for square root using lookup table approach
;; This calculates sqrt for common backer count values
(define-read-only (calculate-sqrt (n uint))
  (if (<= n u1)
    n
    (if (<= n u4)
      u2
      (if (<= n u9)
        u3
        (if (<= n u16)
          u4
          (if (<= n u25)
            u5
            (if (<= n u36)
              u6
              (if (<= n u49)
                u7
                (if (<= n u64)
                  u8
                  (if (<= n u81)
                    u9
                    (if (<= n u100)
                      u10
                      (if (<= n u144)
                        u12
                        (if (<= n u196)
                          u14
                          (if (<= n u256)
                            u16
                            (if (<= n u400)
                              u20
                              (if (<= n u625)
                                u25
                                (if (<= n u900)
                                  u30
                                  (if (<= n u1600)
                                    u40
                                    (if (<= n u2500)
                                      u50
                                      (if (<= n u10000)
                                        u100
                                        (if (<= n u40000)
                                          u200
                                          (if (<= n u90000)
                                            u300
                                            (if (<= n u160000)
                                              u400
                                              (if (<= n u1000000)
                                                u1000
                                                u1000
                                              )
                                            )
                                          )
                                        )
                                      )
                                    )
                                  )
                                )
                              )
                            )
                          )
                        )
                      )
                    )
                  )
                )
              )
            )
          )
        )
      )
    )
  )
)

;; Calculate matching amount for a proposal using quadratic formula
(define-read-only (calculate-match-amount (campaign-id uint) (proposal-id uint))
  (let
    (
      (campaign (unwrap! (get-funding-campaign campaign-id) u0))
      (proposal (unwrap! (get-proposal campaign-id proposal-id) u0))
      (match-fund (get match-fund campaign))
      (backer-count (get backer-count proposal))
    )
    ;; Quadratic funding formula: sqrt(backer-count) * base-amount
    ;; In production, calculate sum of sqrt of individual donations
    (if (> backer-count u0)
      (* (calculate-sqrt backer-count) u1000000) ;; 1 STX per sqrt of backers
      u0
    )
  )
)

;; Public functions

;; Launch a new funding campaign
(define-public (launch-campaign 
  (title (string-ascii 50))
  (details (string-ascii 500))
  (duration-blocks uint))
  (let
    (
      (new-campaign-id (+ (var-get campaign-counter) u1))
      (start-height stacks-block-height)
      (end-height (+ stacks-block-height duration-blocks))
    )
    (map-set funding-campaigns new-campaign-id {
      title: title,
      details: details,
      initiator: tx-sender,
      match-fund: u0,
      total-raised: u0,
      start-height: start-height,
      end-height: end-height,
      active: true,
      completed: false
    })
    (var-set campaign-counter new-campaign-id)
    (map-set proposal-counter new-campaign-id u0)
    (ok new-campaign-id)
  )
)

;; Add funds to matching pool
(define-public (fund-matching-pool (campaign-id uint) (amount uint))
  (let
    (
      (campaign (unwrap! (get-funding-campaign campaign-id) err-not-found))
    )
    (asserts! (> amount u0) err-invalid-amount)
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (map-set funding-campaigns campaign-id
      (merge campaign { match-fund: (+ (get match-fund campaign) amount) })
    )
    (ok true)
  )
)

;; Submit a proposal to a funding campaign
(define-public (submit-proposal
  (campaign-id uint)
  (title (string-ascii 50))
  (details (string-ascii 500)))
  (let
    (
      (campaign (unwrap! (get-funding-campaign campaign-id) err-not-found))
      (current-proposal-count (get-proposal-count campaign-id))
      (new-proposal-id (+ current-proposal-count u1))
    )
    (asserts! (get active campaign) err-campaign-not-active)
    (asserts! (< stacks-block-height (get end-height campaign)) err-campaign-ended)
    
    (map-set proposals 
      { campaign-id: campaign-id, proposal-id: new-proposal-id }
      {
        creator: tx-sender,
        title: title,
        details: details,
        amount-raised: u0,
        backer-count: u0,
        active: true
      }
    )
    (map-set proposal-counter campaign-id new-proposal-id)
    (ok new-proposal-id)
  )
)

;; Donate to a proposal
(define-public (donate (campaign-id uint) (proposal-id uint) (amount uint))
  (let
    (
      (campaign (unwrap! (get-funding-campaign campaign-id) err-not-found))
      (proposal (unwrap! (get-proposal campaign-id proposal-id) err-not-found))
      (existing-donation (get-donation campaign-id proposal-id tx-sender))
    )
    (asserts! (get active campaign) err-campaign-not-active)
    (asserts! (>= stacks-block-height (get start-height campaign)) err-campaign-not-active)
    (asserts! (< stacks-block-height (get end-height campaign)) err-campaign-ended)
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (is-none existing-donation) err-already-donated)
    
    ;; Transfer STX to contract
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    
    ;; Record donation
    (map-set donations
      { campaign-id: campaign-id, proposal-id: proposal-id, donor: tx-sender }
      { amount: amount, height: stacks-block-height }
    )
    
    ;; Update proposal stats
    (map-set proposals
      { campaign-id: campaign-id, proposal-id: proposal-id }
      (merge proposal {
        amount-raised: (+ (get amount-raised proposal) amount),
        backer-count: (+ (get backer-count proposal) u1)
      })
    )
    
    ;; Update campaign stats
    (map-set funding-campaigns campaign-id
      (merge campaign {
        total-raised: (+ (get total-raised campaign) amount)
      })
    )
    
    (ok true)
  )
)

;; Complete campaign and enable withdrawals
(define-public (complete-campaign (campaign-id uint))
  (let
    (
      (campaign (unwrap! (get-funding-campaign campaign-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get initiator campaign)) err-unauthorized)
    (asserts! (>= stacks-block-height (get end-height campaign)) err-campaign-not-active)
    (asserts! (not (get completed campaign)) err-already-exists)
    
    (map-set funding-campaigns campaign-id
      (merge campaign { completed: true, active: false })
    )
    (ok true)
  )
)

;; Claim funds (for proposal creators after campaign ends)
(define-public (claim-funds (campaign-id uint) (proposal-id uint))
  (let
    (
      (campaign (unwrap! (get-funding-campaign campaign-id) err-not-found))
      (proposal (unwrap! (get-proposal campaign-id proposal-id) err-not-found))
      (match-amount (calculate-match-amount campaign-id proposal-id))
      (total-payout (+ (get amount-raised proposal) match-amount))
    )
    (asserts! (is-eq tx-sender (get creator proposal)) err-unauthorized)
    (asserts! (get completed campaign) err-campaign-not-active)
    
    ;; Transfer funds from contract to proposal creator
    (try! (as-contract (stx-transfer? total-payout tx-sender (get creator proposal))))
    
    ;; Mark proposal as inactive
    (map-set proposals
      { campaign-id: campaign-id, proposal-id: proposal-id }
      (merge proposal { active: false })
    )
    
    (ok total-payout)
  )
)

;; Admin function to update service fee
(define-public (set-service-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender contract-admin) err-admin-only)
    (asserts! (<= new-fee u1000) err-invalid-amount) ;; Max 10%
    (var-set service-fee-percentage new-fee)
    (ok true)
  )
)