;; Cheerio Smart Contract
;; A decentralized fan support platform for performers and artists

;; Constants
(define-constant platform-admin tx-sender)
(define-constant err-admin-only (err u200))
(define-constant err-invalid-cheer-amount (err u201))
(define-constant err-insufficient-funds (err u202))
(define-constant err-cheer-not-found (err u203))
(define-constant err-already-claimed (err u204))
(define-constant err-access-denied (err u205))

;; Data Variables
(define-data-var service-commission-rate uint u300) ;; 3% = 300 basis points
(define-data-var total-cheers-given uint u0)
(define-data-var total-service-commissions uint u0)
(define-data-var platform-active bool true)

;; Data Maps
(define-map fan-cheers
  { cheer-id: uint }
  {
    fan: principal,
    performer: principal,
    cheer-amount: uint,
    fan-message: (string-ascii 280),
    block-height: uint,
    claimed: bool
  }
)

(define-map performer-cheer-count principal uint)
(define-map performer-total-earned principal uint)
(define-map fan-total-given principal uint)

;; Private Functions
(define-private (get-next-cheer-id)
  (+ (var-get total-cheers-given) u1)
)

(define-private (calculate-service-commission (cheer-amount uint))
  (/ (* cheer-amount (var-get service-commission-rate)) u10000)
)

(define-private (calculate-performer-earnings (cheer-amount uint))
  (- cheer-amount (calculate-service-commission cheer-amount))
)

;; Read-only Functions
(define-read-only (get-cheer-info (cheer-id uint))
  (map-get? fan-cheers { cheer-id: cheer-id })
)

(define-read-only (get-performer-cheer-count (performer principal))
  (default-to u0 (map-get? performer-cheer-count performer))
)

(define-read-only (get-performer-total-earned (performer principal))
  (default-to u0 (map-get? performer-total-earned performer))
)

(define-read-only (get-fan-total-given (fan principal))
  (default-to u0 (map-get? fan-total-given fan))
)

(define-read-only (get-service-commission-rate)
  (var-get service-commission-rate)
)

(define-read-only (get-total-cheers-given)
  (var-get total-cheers-given)
)

(define-read-only (get-total-service-commissions)
  (var-get total-service-commissions)
)

(define-read-only (is-platform-active)
  (var-get platform-active)
)

(define-read-only (get-platform-balance)
  (stx-get-balance (as-contract tx-sender))
)

;; Public Functions
(define-public (give-cheer (performer principal) (cheer-amount uint) (fan-message (string-ascii 280)))
  (let
    (
      (cheer-id (get-next-cheer-id))
      (service-commission (calculate-service-commission cheer-amount))
      (performer-earnings (calculate-performer-earnings cheer-amount))
    )
    (asserts! (var-get platform-active) (err u206))
    (asserts! (> cheer-amount u0) err-invalid-cheer-amount)
    (asserts! (>= (stx-get-balance tx-sender) cheer-amount) err-insufficient-funds)
    (asserts! (not (is-eq tx-sender performer)) (err u207))
    
    ;; Transfer STX from fan to contract
    (try! (stx-transfer? cheer-amount tx-sender (as-contract tx-sender)))
    
    ;; Store cheer details
    (map-set fan-cheers
      { cheer-id: cheer-id }
      {
        fan: tx-sender,
        performer: performer,
        cheer-amount: cheer-amount,
        fan-message: fan-message,
        block-height: burn-block-height,
        claimed: false
      }
    )
    
    ;; Update performer statistics
    (map-set performer-cheer-count performer (+ (get-performer-cheer-count performer) u1))
    (map-set performer-total-earned performer (+ (get-performer-total-earned performer) performer-earnings))
    (map-set fan-total-given tx-sender (+ (get-fan-total-given tx-sender) cheer-amount))
    
    ;; Update contract statistics
    (var-set total-cheers-given cheer-id)
    (var-set total-service-commissions (+ (var-get total-service-commissions) service-commission))
    
    (print {
      event: "cheer-given",
      cheer-id: cheer-id,
      fan: tx-sender,
      performer: performer,
      cheer-amount: cheer-amount,
      performer-earnings: performer-earnings,
      service-commission: service-commission,
      fan-message: fan-message
    })
    
    (ok cheer-id)
  )
)

(define-public (claim-cheer (cheer-id uint))
  (let
    (
      (cheer-info (unwrap! (get-cheer-info cheer-id) err-cheer-not-found))
      (performer (get performer cheer-info))
      (cheer-amount (get cheer-amount cheer-info))
      (claimed (get claimed cheer-info))
      (service-commission (calculate-service-commission cheer-amount))
      (performer-earnings (calculate-performer-earnings cheer-amount))
    )
    (asserts! (is-eq tx-sender performer) err-access-denied)
    (asserts! (not claimed) err-already-claimed)
    
    ;; Transfer earnings to performer
    (try! (as-contract (stx-transfer? performer-earnings tx-sender performer)))
    
    ;; Mark cheer as claimed
    (map-set fan-cheers
      { cheer-id: cheer-id }
      (merge cheer-info { claimed: true })
    )
    
    (print {
      event: "cheer-claimed",
      cheer-id: cheer-id,
      performer: performer,
      earnings: performer-earnings
    })
    
    (ok performer-earnings)
  )
)

(define-public (batch-claim-cheers (cheer-ids (list 50 uint)))
  (let
    (
      (results (map claim-cheer cheer-ids))
    )
    (fold check-claim-result results (ok u0))
  )
)

(define-private (check-claim-result (result (response uint uint)) (acc (response uint uint)))
  (match result
    success (match acc
      acc-success (ok (+ success acc-success))
      acc-error (err acc-error)
    )
    error (err error)
  )
)

;; Admin Functions
(define-public (update-service-commission-rate (new-rate uint))
  (begin
    (asserts! (is-eq tx-sender platform-admin) err-admin-only)
    (asserts! (<= new-rate u1000) (err u208)) ;; Max 10%
    (var-set service-commission-rate new-rate)
    (print { event: "service-commission-updated", new-rate: new-rate })
    (ok true)
  )
)

(define-public (deactivate-platform)
  (begin
    (asserts! (is-eq tx-sender platform-admin) err-admin-only)
    (var-set platform-active false)
    (print { event: "platform-deactivated" })
    (ok true)
  )
)

(define-public (activate-platform)
  (begin
    (asserts! (is-eq tx-sender platform-admin) err-admin-only)
    (var-set platform-active true)
    (print { event: "platform-activated" })
    (ok true)
  )
)

(define-public (collect-service-commissions)
  (let
    (
      (commissions-to-collect (var-get total-service-commissions))
    )
    (asserts! (is-eq tx-sender platform-admin) err-admin-only)
    (asserts! (> commissions-to-collect u0) (err u209))
    
    (try! (as-contract (stx-transfer? commissions-to-collect tx-sender platform-admin)))
    (var-set total-service-commissions u0)
    
    (print {
      event: "service-commissions-collected",
      amount: commissions-to-collect,
      recipient: platform-admin
    })
    
    (ok commissions-to-collect)
  )
)

;; Emergency function to withdraw all funds (only admin)
(define-public (emergency-fund-recovery)
  (let
    (
      (platform-balance (get-platform-balance))
    )
    (asserts! (is-eq tx-sender platform-admin) err-admin-only)
    (asserts! (> platform-balance u0) (err u210))
    
    (try! (as-contract (stx-transfer? platform-balance tx-sender platform-admin)))
    
    (print {
      event: "emergency-fund-recovery",
      amount: platform-balance,
      recipient: platform-admin
    })
    
    (ok platform-balance)
  )
)