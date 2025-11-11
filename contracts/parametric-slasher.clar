;; title: parametric-slasher
;; version: 1.0.0
;; summary: Bond Slashing & Refund Contract  
;; description: Slashes bonds or refunds buyers on verified threshold breaches

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-not-authorized (err u202))
(define-constant err-bond-exists (err u203))
(define-constant err-insufficient-bond (err u204))
(define-constant err-already-slashed (err u205))
(define-constant err-no-breach (err u206))
(define-constant err-transfer-failed (err u207))
(define-constant err-invalid-severity (err u208))

(define-constant minor-breach-percent u25)
(define-constant moderate-breach-percent u50)
(define-constant major-breach-percent u100)
(define-constant buyer-refund-percent u70)
(define-constant platform-fee-percent u10)
(define-constant shipper-comp-percent u20)

;; Data Variables
(define-data-var total-bonds uint u0)
(define-data-var total-slashed uint u0)
(define-data-var total-refunds uint u0)
(define-data-var breach-counter uint u0)

;; Data Maps
(define-map bonds
  { shipment-id: uint }
  {
    carrier: principal,
    amount: uint,
    locked: bool,
    slashed: bool,
    deposited-at: uint
  }
)

(define-map breaches
  { shipment-id: uint, breach-id: uint }
  {
    reporter: principal,
    severity: (string-ascii 10),
    temperature: int,
    timestamp: uint,
    slash-amount: uint,
    processed: bool
  }
)

(define-map refunds
  { shipment-id: uint, buyer: principal }
  {
    amount: uint,
    claimed: bool,
    processed-at: uint
  }
)

(define-map shipment-breaches
  { shipment-id: uint }
  { breach-count: uint, total-slashed: uint }
)

;; Private Functions
(define-private (calculate-slash-amount (bond-amount uint) (severity (string-ascii 10)))
  (if (is-eq severity "minor")
    (/ (* bond-amount minor-breach-percent) u100)
    (if (is-eq severity "moderate")
      (/ (* bond-amount moderate-breach-percent) u100)
      (if (is-eq severity "major")
        bond-amount
        u0
      )
    )
  )
)

(define-private (distribute-slash
  (slash-amount uint)
  (buyer principal)
  (shipper principal)
)
  (let
    (
      (buyer-amount (/ (* slash-amount buyer-refund-percent) u100))
      (platform-amount (/ (* slash-amount platform-fee-percent) u100))
      (shipper-amount (/ (* slash-amount shipper-comp-percent) u100))
    )
    (try! (as-contract (stx-transfer? buyer-amount tx-sender buyer)))
    (try! (as-contract (stx-transfer? platform-amount tx-sender contract-owner)))
    (try! (as-contract (stx-transfer? shipper-amount tx-sender shipper)))
    (ok true)
  )
)

;; Public Functions
(define-public (deposit-bond (shipment-id uint) (amount uint))
  (begin
    (asserts! (is-none (map-get? bonds { shipment-id: shipment-id })) err-bond-exists)
    (asserts! (> amount u0) err-insufficient-bond)
    
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    
    (map-set bonds
      { shipment-id: shipment-id }
      {
        carrier: tx-sender,
        amount: amount,
        locked: true,
        slashed: false,
        deposited-at: stacks-block-height
      }
    )
    
    (map-set shipment-breaches
      { shipment-id: shipment-id }
      { breach-count: u0, total-slashed: u0 }
    )
    
    (var-set total-bonds (+ (var-get total-bonds) amount))
    (ok true)
  )
)

(define-public (report-breach
  (shipment-id uint)
  (severity (string-ascii 10))
  (temperature int)
)
  (let
    (
      (bond (unwrap! (map-get? bonds { shipment-id: shipment-id }) err-not-found))
      (breaches-info (unwrap! (map-get? shipment-breaches { shipment-id: shipment-id }) err-not-found))
      (breach-id (+ (get breach-count breaches-info) u1))
      (slash-amount (calculate-slash-amount (get amount bond) severity))
    )
    (asserts! (not (get slashed bond)) err-already-slashed)
    (asserts! (> slash-amount u0) err-invalid-severity)
    
    (map-set breaches
      { shipment-id: shipment-id, breach-id: breach-id }
      {
        reporter: tx-sender,
        severity: severity,
        temperature: temperature,
        timestamp: stacks-block-height,
        slash-amount: slash-amount,
        processed: false
      }
    )
    
    (map-set shipment-breaches
      { shipment-id: shipment-id }
      (merge breaches-info { breach-count: breach-id })
    )
    
    (var-set breach-counter (+ (var-get breach-counter) u1))
    (ok breach-id)
  )
)

(define-public (process-slash
  (shipment-id uint)
  (breach-id uint)
  (buyer principal)
  (shipper principal)
)
  (let
    (
      (bond (unwrap! (map-get? bonds { shipment-id: shipment-id }) err-not-found))
      (breach (unwrap! (map-get? breaches { shipment-id: shipment-id, breach-id: breach-id }) err-not-found))
      (breaches-info (unwrap! (map-get? shipment-breaches { shipment-id: shipment-id }) err-not-found))
      (slash-amount (get slash-amount breach))
    )
    (asserts! (not (get processed breach)) err-already-slashed)
    (asserts! (not (get slashed bond)) err-already-slashed)
    
    ;; Distribute slashed amount
    (try! (distribute-slash slash-amount buyer shipper))
    
    ;; Update breach as processed
    (map-set breaches
      { shipment-id: shipment-id, breach-id: breach-id }
      (merge breach { processed: true })
    )
    
    ;; Update bond as slashed
    (map-set bonds
      { shipment-id: shipment-id }
      (merge bond { slashed: true })
    )
    
    ;; Record refund for buyer
    (map-set refunds
      { shipment-id: shipment-id, buyer: buyer }
      {
        amount: (/ (* slash-amount buyer-refund-percent) u100),
        claimed: true,
        processed-at: stacks-block-height
      }
    )
    
    ;; Update statistics
    (map-set shipment-breaches
      { shipment-id: shipment-id }
      (merge breaches-info { total-slashed: (+ (get total-slashed breaches-info) slash-amount) })
    )
    
    (var-set total-slashed (+ (var-get total-slashed) slash-amount))
    (var-set total-refunds (+ (var-get total-refunds) (/ (* slash-amount buyer-refund-percent) u100)))
    (ok true)
  )
)

(define-public (release-bond (shipment-id uint))
  (let
    (
      (bond (unwrap! (map-get? bonds { shipment-id: shipment-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get carrier bond)) err-not-authorized)
    (asserts! (get locked bond) err-not-found)
    (asserts! (not (get slashed bond)) err-already-slashed)
    
    (try! (as-contract (stx-transfer? (get amount bond) tx-sender (get carrier bond))))
    
    (map-set bonds
      { shipment-id: shipment-id }
      (merge bond { locked: false })
    )
    (ok true)
  )
)

;; Read-Only Functions
(define-read-only (get-bond (shipment-id uint))
  (map-get? bonds { shipment-id: shipment-id })
)

(define-read-only (get-breach (shipment-id uint) (breach-id uint))
  (map-get? breaches { shipment-id: shipment-id, breach-id: breach-id })
)

(define-read-only (get-refund (shipment-id uint) (buyer principal))
  (map-get? refunds { shipment-id: shipment-id, buyer: buyer })
)

(define-read-only (get-shipment-breaches (shipment-id uint))
  (map-get? shipment-breaches { shipment-id: shipment-id })
)

(define-read-only (get-total-bonds)
  (var-get total-bonds)
)

(define-read-only (get-total-slashed)
  (var-get total-slashed)
)

(define-read-only (get-total-refunds)
  (var-get total-refunds)
)

(define-read-only (get-breach-counter)
  (var-get breach-counter)
)

