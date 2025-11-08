;; MysticForge Codex
;; An ancient academy where mages craft powerful spells and earn mystical essence rewards

;; ===========================================
;; ARCANE CONSTANTS
;; ===========================================

(define-constant archmage tx-sender)
(define-constant err-archmage-only (err u100))
(define-constant err-spell-not-found (err u101))
(define-constant err-already-attempted (err u102))
(define-constant err-spell-sealed (err u103))
(define-constant err-insufficient-mana (err u104))
(define-constant err-spell-not-sealed (err u105))
(define-constant err-invalid-spell (err u106))
(define-constant err-no-essence-available (err u107))
(define-constant err-invalid-incantation (err u400))
(define-constant err-invalid-formula (err u401))
(define-constant err-invalid-timeframe (err u402))
(define-constant err-empty-formula (err u403))
(define-constant err-already-finalized (err u404))
(define-constant err-spell-already-verified (err u405))
(define-constant err-invalid-offering (err u406))
(define-constant err-insufficient-academy-vault (err u407))

;; ===========================================
;; ARCANE VARIABLES
;; ===========================================

(define-data-var next-spell-id uint u1)
(define-data-var academy-offering uint u1000000)
(define-data-var academy-vault uint u0)

;; ===========================================
;; ARCANE MAPS
;; ===========================================

(define-map spell-manuscripts 
  { spell-id: uint }
  {
    spell-incantation: (string-ascii 200),
    correct-formula: (string-ascii 100),
    spell-crafter: principal,
    genesis-block: uint,
    terminus-block: uint,
    essence-vault: uint,
    aspiring-mages: uint,
    master-mages: uint,
    is-sealed: bool,
    is-finalized: bool
  }
)

(define-map mage-formulas
  { spell-id: uint, mage: principal }
  { 
    attempted-formula: (string-ascii 100),
    cast-at: uint,
    is-mastered: (optional bool),
    essence-withdrawn: bool
  }
)

(define-map spell-masters
  { spell-id: uint }
  { 
    accomplished-mages: (list 100 principal),
    essence-per-mage: uint
  }
)

(define-map mage-chronicles
  { mage: principal }
  {
    spells-attempted: uint,
    spells-mastered: uint,
    total-essence: uint,
    mastery-sequence: uint,
    peak-sequence: uint
  }
)

;; ===========================================
;; ARCANE READ-ONLY FUNCTIONS
;; ===========================================

(define-read-only (get-spell-manuscript (spell-id uint))
  (map-get? spell-manuscripts { spell-id: spell-id })
)

(define-read-only (get-spell-info (spell-id uint))
  (match (get-spell-manuscript spell-id)
    spell-info (some {
      spell-incantation: (get spell-incantation spell-info),
      spell-crafter: (get spell-crafter spell-info),
      terminus-block: (get terminus-block spell-info),
      essence-vault: (get essence-vault spell-info),
      aspiring-mages: (get aspiring-mages spell-info),
      is-sealed: (get is-sealed spell-info)
    })
    none
  )
)

(define-read-only (get-mage-formula (spell-id uint) (mage principal))
  (map-get? mage-formulas { spell-id: spell-id, mage: mage })
)

(define-read-only (get-spell-masters (spell-id uint))
  (map-get? spell-masters { spell-id: spell-id })
)

(define-read-only (get-mage-chronicle (mage principal))
  (default-to 
    { spells-attempted: u0, spells-mastered: u0, total-essence: u0, mastery-sequence: u0, peak-sequence: u0 }
    (map-get? mage-chronicles { mage: mage })
  )
)

(define-read-only (get-current-spell-id)
  (- (var-get next-spell-id) u1)
)

(define-read-only (get-next-spell-id)
  (var-get next-spell-id)
)

(define-read-only (get-academy-offering)
  (var-get academy-offering)
)

(define-read-only (get-academy-vault)
  (stx-get-balance (as-contract tx-sender))
)

(define-read-only (is-spell-active (spell-id uint))
  (match (get-spell-manuscript spell-id)
    spell-info (and 
      (>= block-height (get genesis-block spell-info))
      (< block-height (get terminus-block spell-info))
      (not (get is-sealed spell-info))
    )
    false
  )
)

(define-read-only (can-withdraw-essence (spell-id uint) (mage principal))
  (match (get-mage-formula spell-id mage)
    formula-info (and
      (is-some (get is-mastered formula-info))
      (is-eq (unwrap-panic (get is-mastered formula-info)) true)
      (not (get essence-withdrawn formula-info))
    )
    false
  )
)

;; ===========================================
;; ARCANE PRIVATE FUNCTIONS
;; ===========================================

(define-private (update-mage-chronicle (mage principal) (mastered bool) (essence uint))
  (let ((current-chronicle (get-mage-chronicle mage)))
    (let ((new-sequence (if mastered (+ (get mastery-sequence current-chronicle) u1) u0)))
      (map-set mage-chronicles
        { mage: mage }
        {
          spells-attempted: (+ (get spells-attempted current-chronicle) u1),
          spells-mastered: (if mastered (+ (get spells-mastered current-chronicle) u1) (get spells-mastered current-chronicle)),
          total-essence: (+ (get total-essence current-chronicle) essence),
          mastery-sequence: new-sequence,
          peak-sequence: (if (> new-sequence (get peak-sequence current-chronicle)) 
                           new-sequence 
                           (get peak-sequence current-chronicle))
        }
      )
    )
  )
)

(define-private (finalize-masters (spell-id uint))
  (match (get-spell-manuscript spell-id)
    spell-info (begin
      (map-set spell-manuscripts
        { spell-id: spell-id }
        (merge spell-info { is-finalized: true })
      )
      true
    )
    false
  )
)

(define-private (formula-matches (formula1 (string-ascii 100)) (formula2 (string-ascii 100)))
  (is-eq formula1 formula2)
)

;; ===========================================
;; ARCANE PUBLIC FUNCTIONS
;; ===========================================

(define-public (inscribe-spell (spell-incantation (string-ascii 200)) (correct-formula (string-ascii 100)) (timeframe-blocks uint))
  (let ((spell-id (var-get next-spell-id)))
    (asserts! (> timeframe-blocks u0) err-invalid-timeframe)
    (asserts! (> (len spell-incantation) u0) err-invalid-incantation)
    (asserts! (> (len correct-formula) u0) err-invalid-formula)
    
    (try! (stx-transfer? (var-get academy-offering) tx-sender (as-contract tx-sender)))
    
    (map-set spell-manuscripts
      { spell-id: spell-id }
      {
        spell-incantation: spell-incantation,
        correct-formula: correct-formula,
        spell-crafter: tx-sender,
        genesis-block: block-height,
        terminus-block: (+ block-height timeframe-blocks),
        essence-vault: (var-get academy-offering),
        aspiring-mages: u0,
        master-mages: u0,
        is-sealed: false,
        is-finalized: false
      }
    )
    
    (var-set next-spell-id (+ spell-id u1))
    
    (ok spell-id)
  )
)

(define-public (cast-spell (spell-id uint) (attempted-formula (string-ascii 100)))
  (let ((spell-info (unwrap! (get-spell-manuscript spell-id) err-spell-not-found)))
    (asserts! (is-spell-active spell-id) err-spell-sealed)
    (asserts! (is-none (get-mage-formula spell-id tx-sender)) err-already-attempted)
    (asserts! (> (len attempted-formula) u0) err-empty-formula)
    
    (try! (stx-transfer? (var-get academy-offering) tx-sender (as-contract tx-sender)))
    
    (map-set spell-manuscripts
      { spell-id: spell-id }
      (merge spell-info { 
        essence-vault: (+ (get essence-vault spell-info) (var-get academy-offering)),
        aspiring-mages: (+ (get aspiring-mages spell-info) u1)
      })
    )
    
    (map-set mage-formulas
      { spell-id: spell-id, mage: tx-sender }
      { 
        attempted-formula: attempted-formula, 
        cast-at: block-height,
        is-mastered: none,
        essence-withdrawn: false
      }
    )
    
    (ok true)
  )
)

(define-public (seal-spell (spell-id uint))
  (let ((spell-info (unwrap! (get-spell-manuscript spell-id) err-spell-not-found)))
    (asserts! (>= block-height (get terminus-block spell-info)) err-spell-not-sealed)
    (asserts! (not (get is-sealed spell-info)) err-spell-sealed)
    
    (map-set spell-manuscripts
      { spell-id: spell-id }
      (merge spell-info { is-sealed: true })
    )
    
    (finalize-masters spell-id)
    
    (ok true)
  )
)

(define-public (finalize-spell (spell-id uint))
  (let ((spell-info (unwrap! (get-spell-manuscript spell-id) err-spell-not-found)))
    (asserts! (get is-sealed spell-info) err-spell-not-sealed)
    (asserts! (not (get is-finalized spell-info)) err-already-finalized)
    
    (map-set spell-manuscripts
      { spell-id: spell-id }
      (merge spell-info { is-finalized: true })
    )
    
    (ok true)
  )
)

(define-public (verify-formula (spell-id uint) (mage principal))
  (let (
    (spell-info (unwrap! (get-spell-manuscript spell-id) err-spell-not-found))
    (formula-info (unwrap! (get-mage-formula spell-id mage) err-spell-not-found))
  )
    (asserts! (get is-sealed spell-info) err-spell-not-sealed)
    (asserts! (is-none (get is-mastered formula-info)) err-spell-already-verified)
    
    (let ((is-mastered (formula-matches (get attempted-formula formula-info) (get correct-formula spell-info))))
      (map-set mage-formulas
        { spell-id: spell-id, mage: mage }
        (merge formula-info { is-mastered: (some is-mastered) })
      )
      
      (update-mage-chronicle mage is-mastered u0)
      
      (ok is-mastered)
    )
  )
)

(define-public (withdraw-essence (spell-id uint))
  (let (
    (spell-info (unwrap! (get-spell-manuscript spell-id) err-spell-not-found))
    (formula-info (unwrap! (get-mage-formula spell-id tx-sender) err-spell-not-found))
  )
    (asserts! (get is-finalized spell-info) err-spell-not-sealed)
    (asserts! (can-withdraw-essence spell-id tx-sender) err-no-essence-available)
    
    (let (
      (total-essence (get essence-vault spell-info))
      (mages (get aspiring-mages spell-info))
      (essence-amount (if (> mages u0) (/ total-essence u2) u0))
    )
      
      (try! (as-contract (stx-transfer? essence-amount tx-sender tx-sender)))
      
      (map-set mage-formulas
        { spell-id: spell-id, mage: tx-sender }
        (merge formula-info { essence-withdrawn: true })
      )
      
      (let ((current-chronicle (get-mage-chronicle tx-sender)))
        (map-set mage-chronicles
          { mage: tx-sender }
          (merge current-chronicle { 
            total-essence: (+ (get total-essence current-chronicle) essence-amount) 
          })
        )
      )
      
      (ok essence-amount)
    )
  )
)

;; ===========================================
;; ARCHMAGE FUNCTIONS
;; ===========================================

(define-public (set-academy-offering (new-offering uint))
  (begin
    (asserts! (is-eq tx-sender archmage) err-archmage-only)
    (asserts! (> new-offering u0) err-invalid-offering)
    (var-set academy-offering new-offering)
    (ok true)
  )
)

(define-public (emergency-seal-spell (spell-id uint))
  (begin
    (asserts! (is-eq tx-sender archmage) err-archmage-only)
    (let ((spell-info (unwrap! (get-spell-manuscript spell-id) err-spell-not-found)))
      (map-set spell-manuscripts
        { spell-id: spell-id }
        (merge spell-info { is-sealed: true, is-finalized: true })
      )
      (ok true)
    )
  )
)

(define-public (withdraw-academy-vault (amount uint))
  (begin
    (asserts! (is-eq tx-sender archmage) err-archmage-only)
    (let ((current-vault (stx-get-balance (as-contract tx-sender))))
      (asserts! (<= amount current-vault) err-insufficient-academy-vault)
      (try! (as-contract (stx-transfer? amount tx-sender archmage)))
      (ok amount)
    )
  )
)