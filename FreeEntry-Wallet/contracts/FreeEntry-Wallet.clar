;; FreeEntry Wallet - Gas-Free Onboarding for New Crypto Users
;; Allows new users to receive tokens without needing STX for gas fees

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-already-claimed (err u101))
(define-constant err-insufficient-balance (err u102))
(define-constant err-transfer-failed (err u103))
(define-constant err-invalid-amount (err u104))

;; Default welcome bonus amount (1000 tokens with 6 decimals)
(define-constant welcome-bonus u1000000000)

;; Data Variables
(define-data-var sponsor-enabled bool true)
(define-data-var welcome-amount uint welcome-bonus)

;; Data Maps
(define-map user-wallets principal bool)
(define-map claimed-bonus principal bool)
(define-map sponsor-whitelist principal bool)

;; Fungible Token Definition
(define-fungible-token free-entry-token)

;; Read-only functions

(define-read-only (get-balance (account principal))
  (ok (ft-get-balance free-entry-token account))
)

(define-read-only (get-total-supply)
  (ok (ft-get-supply free-entry-token))
)

(define-read-only (has-wallet (user principal))
  (default-to false (map-get? user-wallets user))
)

(define-read-only (has-claimed-bonus (user principal))
  (default-to false (map-get? claimed-bonus user))
)

(define-read-only (is-sponsor (user principal))
  (default-to false (map-get? sponsor-whitelist user))
)

(define-read-only (get-welcome-amount)
  (ok (var-get welcome-amount))
)

;; Public functions

;; Create wallet and claim welcome bonus (gas-free for new users)
(define-public (create-wallet-and-claim)
  (let
    (
      (user tx-sender)
    )
    ;; Check if user already has a wallet
    (asserts! (not (has-wallet user)) err-already-claimed)
    
    ;; Create wallet entry
    (map-set user-wallets user true)
    
    ;; Mint welcome bonus tokens
    (try! (ft-mint? free-entry-token (var-get welcome-amount) user))
    
    ;; Mark bonus as claimed
    (map-set claimed-bonus user true)
    
    (ok true)
  )
)

;; Transfer tokens
(define-public (transfer (amount uint) (sender principal) (recipient principal))
  (begin
    (asserts! (> amount u0) err-invalid-amount)
    (try! (ft-transfer? free-entry-token amount sender recipient))
    (ok true)
  )
)

;; Sponsor can pay gas for new user transactions
(define-public (sponsor-transfer (amount uint) (recipient principal))
  (let
    (
      (sender tx-sender)
    )
    (asserts! (is-sponsor sender) err-owner-only)
    (asserts! (> amount u0) err-invalid-amount)
    (try! (ft-transfer? free-entry-token amount sender recipient))
    (ok true)
  )
)

;; Admin functions

;; Add sponsor to whitelist
(define-public (add-sponsor (sponsor principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set sponsor-whitelist sponsor true))
  )
)

;; Remove sponsor from whitelist
(define-public (remove-sponsor (sponsor principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-delete sponsor-whitelist sponsor))
  )
)

;; Update welcome bonus amount
(define-public (set-welcome-amount (amount uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> amount u0) err-invalid-amount)
    (ok (var-set welcome-amount amount))
  )
)

;; Toggle sponsor system
(define-public (toggle-sponsor-system)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (var-set sponsor-enabled (not (var-get sponsor-enabled))))
  )
)

;; Mint tokens (owner only - for funding the system)
(define-public (mint (amount uint) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> amount u0) err-invalid-amount)
    (try! (ft-mint? free-entry-token amount recipient))
    (ok true)
  )
)

;; Initialize contract
(begin
  ;; Add contract owner as initial sponsor
  (map-set sponsor-whitelist contract-owner true)
  
  ;; Mint initial supply to contract owner (10 million tokens)
  (unwrap-panic (ft-mint? free-entry-token u10000000000000 contract-owner))
)