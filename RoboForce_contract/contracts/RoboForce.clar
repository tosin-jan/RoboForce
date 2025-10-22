;; title: RoboForce
;; version: 1.0.0
;; summary: Automation exposure token covering industrial robotics, warehouse tech, and AI-driven manufacturing systems
;; description: A fungible token (SIP-010 compliant) representing exposure to the automation sector with tracking capabilities for different industry segments

;; traits
;; This contract implements SIP-010 fungible token standard

;; token definitions
(define-fungible-token roboforce)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-insufficient-balance (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-already-exists (err u105))
(define-constant err-not-found (err u106))

;; Token metadata
(define-constant token-name "RoboForce")
(define-constant token-symbol "ROBO")
(define-constant token-decimals u6)
(define-constant token-uri u"https://roboforce.automation/metadata.json")

;; Initial supply: 1 billion tokens with 6 decimals
(define-constant initial-supply u1000000000000000)

;; Sector allocation percentages (basis points - 10000 = 100%)
(define-constant industrial-robotics-allocation u4000) ;; 40%
(define-constant warehouse-tech-allocation u3500) ;; 35%
(define-constant ai-manufacturing-allocation u2500) ;; 25%

;; data vars
(define-data-var token-minted bool false)
(define-data-var contract-paused bool false)
(define-data-var total-exposure uint u0)

;; data maps
;; Track user exposure to different automation sectors
(define-map user-sector-exposure
  { user: principal, sector: (string-ascii 32) }
  { amount: uint, last-updated: uint }
)

;; Authorized minters for future token issuance
(define-map authorized-minters principal bool)

;; Sector performance tracking (basis points)
(define-map sector-performance
  (string-ascii 32)
  { performance: int, last-updated: uint }
)

;; Transfer history for auditing
(define-map transfer-count principal uint)

;; public functions

;; SIP-010 Standard Functions

(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
  (begin
    (asserts! (not (var-get contract-paused)) err-unauthorized)
    (asserts! (is-eq tx-sender sender) err-not-token-owner)
    (asserts! (> amount u0) err-invalid-amount)

    (try! (ft-transfer? roboforce amount sender recipient))

    ;; Update transfer count
    (map-set transfer-count sender (+ (default-to u0 (map-get? transfer-count sender)) u1))

    ;; Update sector exposures
    (unwrap-panic (update-sector-exposures sender (- 0 (to-int amount))))
    (unwrap-panic (update-sector-exposures recipient (to-int amount)))

    (match memo to-print (print to-print) 0x)
    (ok true)
  )
)

(define-read-only (get-name)
  (ok token-name)
)

(define-read-only (get-symbol)
  (ok token-symbol)
)

(define-read-only (get-decimals)
  (ok token-decimals)
)

(define-read-only (get-balance (who principal))
  (ok (ft-get-balance roboforce who))
)

(define-read-only (get-total-supply)
  (ok (ft-get-supply roboforce))
)

(define-read-only (get-token-uri)
  (ok (some token-uri))
)

;; Administrative functions

(define-public (mint-initial-supply)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (not (var-get token-minted)) err-already-exists)

    (try! (ft-mint? roboforce initial-supply contract-owner))
    (var-set token-minted true)

    ;; Initialize sector exposures for contract owner
    (unwrap-panic (update-sector-exposures contract-owner (to-int initial-supply)))

    (ok true)
  )
)

(define-public (add-authorized-minter (minter principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set authorized-minters minter true))
  )
)

(define-public (remove-authorized-minter (minter principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set authorized-minters minter false))
  )
)

(define-public (mint (amount uint) (recipient principal))
  (begin
    (asserts! (or (is-eq tx-sender contract-owner)
                  (default-to false (map-get? authorized-minters tx-sender)))
              err-unauthorized)
    (asserts! (> amount u0) err-invalid-amount)

    (try! (ft-mint? roboforce amount recipient))
    (unwrap-panic (update-sector-exposures recipient (to-int amount)))

    (ok true)
  )
)

(define-public (burn (amount uint))
  (begin
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (>= (ft-get-balance roboforce tx-sender) amount) err-insufficient-balance)

    (try! (ft-burn? roboforce amount tx-sender))
    (unwrap-panic (update-sector-exposures tx-sender (- 0 (to-int amount))))

    (ok true)
  )
)

(define-public (pause-contract)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (var-set contract-paused true))
  )
)

(define-public (unpause-contract)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (var-set contract-paused false))
  )
)

;; Sector exposure tracking functions

(define-public (update-sector-performance (sector (string-ascii 32)) (performance int))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set sector-performance
         sector
         { performance: performance, last-updated: block-height }))
  )
)

;; read only functions

(define-read-only (get-sector-exposure (user principal) (sector (string-ascii 32)))
  (ok (map-get? user-sector-exposure { user: user, sector: sector }))
)

(define-read-only (get-all-sector-exposures (user principal))
  (ok {
    industrial-robotics: (map-get? user-sector-exposure
                          { user: user, sector: "industrial-robotics" }),
    warehouse-tech: (map-get? user-sector-exposure
                     { user: user, sector: "warehouse-tech" }),
    ai-manufacturing: (map-get? user-sector-exposure
                       { user: user, sector: "ai-manufacturing" })
  })
)

(define-read-only (get-sector-performance (sector (string-ascii 32)))
  (ok (map-get? sector-performance sector))
)

(define-read-only (get-all-sector-performance)
  (ok {
    industrial-robotics: (map-get? sector-performance "industrial-robotics"),
    warehouse-tech: (map-get? sector-performance "warehouse-tech"),
    ai-manufacturing: (map-get? sector-performance "ai-manufacturing")
  })
)

(define-read-only (is-authorized-minter (minter principal))
  (ok (default-to false (map-get? authorized-minters minter)))
)

(define-read-only (get-transfer-count (user principal))
  (ok (default-to u0 (map-get? transfer-count user)))
)

(define-read-only (is-paused)
  (ok (var-get contract-paused))
)

(define-read-only (get-contract-owner)
  (ok contract-owner)
)

;; private functions

(define-private (update-sector-exposures (user principal) (amount int))
  (ok
    (begin
      ;; Update industrial robotics exposure (40%)
      (update-single-sector-exposure
        user
        "industrial-robotics"
        (/ (* amount (to-int industrial-robotics-allocation)) 10000))

      ;; Update warehouse tech exposure (35%)
      (update-single-sector-exposure
        user
        "warehouse-tech"
        (/ (* amount (to-int warehouse-tech-allocation)) 10000))

      ;; Update AI manufacturing exposure (25%)
      (update-single-sector-exposure
        user
        "ai-manufacturing"
        (/ (* amount (to-int ai-manufacturing-allocation)) 10000))

      true
    )
  )
)

(define-private (update-single-sector-exposure (user principal) (sector (string-ascii 32)) (amount int))
  (let
    (
      (current-exposure (default-to { amount: u0, last-updated: u0 }
                         (map-get? user-sector-exposure { user: user, sector: sector })))
      (current-amount (get amount current-exposure))
      (new-amount (if (< amount 0)
                      (let ((amount-to-subtract (to-uint (* amount -1))))
                        (if (>= current-amount amount-to-subtract)
                            (- current-amount amount-to-subtract)
                            u0))
                      (+ current-amount (to-uint amount))))
    )
    (map-set user-sector-exposure
      { user: user, sector: sector }
      { amount: new-amount, last-updated: block-height })
    true
  )
)

;; Initialize sector performance tracking
(map-set sector-performance "industrial-robotics" { performance: 0, last-updated: u0 })
(map-set sector-performance "warehouse-tech" { performance: 0, last-updated: u0 })
(map-set sector-performance "ai-manufacturing" { performance: 0, last-updated: u0 })
