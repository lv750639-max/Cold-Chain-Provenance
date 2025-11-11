;; title: shipment-passport
;; version: 1.0.0
;; summary: NFT Shipment Tracking Contract
;; description: NFT per shipment anchoring device data roots and custody events

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-not-authorized (err u102))
(define-constant err-already-minted (err u103))
(define-constant err-invalid-temperature (err u104))
(define-constant err-shipment-completed (err u105))
(define-constant err-invalid-status (err u106))

;; Data Variables
(define-data-var shipment-counter uint u0)
(define-data-var total-shipments uint u0)
(define-data-var total-completed uint u0)

;; NFT Definition
(define-non-fungible-token shipment-passport uint)

;; Data Maps
(define-map shipments
  { shipment-id: uint }
  {
    shipper: principal,
    carrier: principal,
    buyer: principal,
    origin: (string-ascii 100),
    destination: (string-ascii 100),
    min-temp: int,
    max-temp: int,
    created-at: uint,
    status: (string-ascii 20),
    completed: bool
  }
)

(define-map custody-log
  { shipment-id: uint, event-id: uint }
  {
    from-party: principal,
    to-party: principal,
    timestamp: uint,
    event-type: (string-ascii 20)
  }
)

(define-map data-roots
  { shipment-id: uint, root-id: uint }
  {
    merkle-root: (buff 32),
    timestamp: uint,
    submitter: principal
  }
)

(define-map shipment-events
  { shipment-id: uint }
  { event-count: uint, root-count: uint }
)

;; Private Functions
(define-private (is-shipment-owner (shipment-id uint) (caller principal))
  (match (nft-get-owner? shipment-passport shipment-id)
    owner (is-eq owner caller)
    false
  )
)

(define-private (is-shipment-participant (shipment-id uint) (caller principal))
  (match (map-get? shipments { shipment-id: shipment-id })
    shipment (or
      (is-eq (get shipper shipment) caller)
      (or (is-eq (get carrier shipment) caller)
          (is-eq (get buyer shipment) caller))
    )
    false
  )
)

;; Public Functions
(define-public (mint-shipment
  (shipper principal)
  (carrier principal)
  (buyer principal)
  (origin (string-ascii 100))
  (destination (string-ascii 100))
  (min-temp int)
  (max-temp int)
)
  (let
    (
      (shipment-id (+ (var-get shipment-counter) u1))
    )
    (asserts! (< min-temp max-temp) err-invalid-temperature)
    
    (try! (nft-mint? shipment-passport shipment-id shipper))
    
    (map-set shipments
      { shipment-id: shipment-id }
      {
        shipper: shipper,
        carrier: carrier,
        buyer: buyer,
        origin: origin,
        destination: destination,
        min-temp: min-temp,
        max-temp: max-temp,
        created-at: stacks-block-height,
        status: "created",
        completed: false
      }
    )
    
    (map-set shipment-events
      { shipment-id: shipment-id }
      { event-count: u0, root-count: u0 }
    )
    
    (var-set shipment-counter shipment-id)
    (var-set total-shipments (+ (var-get total-shipments) u1))
    (ok shipment-id)
  )
)

(define-public (transfer-custody
  (shipment-id uint)
  (to-party principal)
  (event-type (string-ascii 20))
)
  (let
    (
      (shipment (unwrap! (map-get? shipments { shipment-id: shipment-id }) err-not-found))
      (events (unwrap! (map-get? shipment-events { shipment-id: shipment-id }) err-not-found))
      (event-id (+ (get event-count events) u1))
    )
    (asserts! (is-shipment-owner shipment-id tx-sender) err-not-authorized)
    (asserts! (not (get completed shipment)) err-shipment-completed)
    
    (try! (nft-transfer? shipment-passport shipment-id tx-sender to-party))
    
    (map-set custody-log
      { shipment-id: shipment-id, event-id: event-id }
      {
        from-party: tx-sender,
        to-party: to-party,
        timestamp: stacks-block-height,
        event-type: event-type
      }
    )
    
    (map-set shipment-events
      { shipment-id: shipment-id }
      (merge events { event-count: event-id })
    )
    
    (ok true)
  )
)

(define-public (anchor-data-root
  (shipment-id uint)
  (merkle-root (buff 32))
)
  (let
    (
      (shipment (unwrap! (map-get? shipments { shipment-id: shipment-id }) err-not-found))
      (events (unwrap! (map-get? shipment-events { shipment-id: shipment-id }) err-not-found))
      (root-id (+ (get root-count events) u1))
    )
    (asserts! (is-shipment-participant shipment-id tx-sender) err-not-authorized)
    (asserts! (not (get completed shipment)) err-shipment-completed)
    
    (map-set data-roots
      { shipment-id: shipment-id, root-id: root-id }
      {
        merkle-root: merkle-root,
        timestamp: stacks-block-height,
        submitter: tx-sender
      }
    )
    
    (map-set shipment-events
      { shipment-id: shipment-id }
      (merge events { root-count: root-id })
    )
    
    (ok root-id)
  )
)

(define-public (update-status
  (shipment-id uint)
  (new-status (string-ascii 20))
)
  (let
    (
      (shipment (unwrap! (map-get? shipments { shipment-id: shipment-id }) err-not-found))
    )
    (asserts! (is-shipment-participant shipment-id tx-sender) err-not-authorized)
    (asserts! (not (get completed shipment)) err-shipment-completed)
    
    (map-set shipments
      { shipment-id: shipment-id }
      (merge shipment { status: new-status })
    )
    (ok true)
  )
)

(define-public (complete-shipment (shipment-id uint))
  (let
    (
      (shipment (unwrap! (map-get? shipments { shipment-id: shipment-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get buyer shipment)) err-not-authorized)
    (asserts! (not (get completed shipment)) err-shipment-completed)
    
    (map-set shipments
      { shipment-id: shipment-id }
      (merge shipment { status: "delivered", completed: true })
    )
    
    (var-set total-completed (+ (var-get total-completed) u1))
    (ok true)
  )
)

;; Read-Only Functions
(define-read-only (get-shipment (shipment-id uint))
  (map-get? shipments { shipment-id: shipment-id })
)

(define-read-only (get-custody-event (shipment-id uint) (event-id uint))
  (map-get? custody-log { shipment-id: shipment-id, event-id: event-id })
)

(define-read-only (get-data-root (shipment-id uint) (root-id uint))
  (map-get? data-roots { shipment-id: shipment-id, root-id: root-id })
)

(define-read-only (get-shipment-events (shipment-id uint))
  (map-get? shipment-events { shipment-id: shipment-id })
)

(define-read-only (get-shipment-owner (shipment-id uint))
  (nft-get-owner? shipment-passport shipment-id)
)

(define-read-only (get-total-shipments)
  (var-get total-shipments)
)

(define-read-only (get-total-completed)
  (var-get total-completed)
)

