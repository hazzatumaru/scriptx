;; ScriptX - Blockchain Script Copyright Registration System
;; A decentralized system for timestamping and proving ownership of creative works

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-invalid-status (err u105))
(define-constant err-version-mismatch (err u106))
(define-constant err-transfer-failed (err u107))
(define-constant err-invalid-hash (err u108))
(define-constant err-duplicate-hash (err u109))

;; Script status constants
(define-constant status-active u1)
(define-constant status-transferred u2)
(define-constant status-disputed u3)
(define-constant status-archived u4)

;; Genre constants
(define-constant genre-screenplay u1)
(define-constant genre-novel u2)
(define-constant genre-short-story u3)
(define-constant genre-play u4)
(define-constant genre-poem u5)
(define-constant genre-article u6)
(define-constant genre-other u7)

;; Data Variables
(define-data-var script-counter uint u0)
(define-data-var version-counter uint u0)
(define-data-var total-registrations uint u0)
(define-data-var platform-fee uint u1000000) ;; 1 STX in microSTX
(define-data-var fee-collector principal contract-owner)

;; Data Maps

;; Main script registry
(define-map scripts
  { script-id: uint }
  {
    owner: principal,
    title: (string-ascii 100),
    description: (string-utf8 500),
    content-hash: (buff 32),
    genre: uint,
    word-count: uint,
    registration-height: uint,
    registration-timestamp: uint,
    status: uint,
    version-count: uint,
    transfer-count: uint,
    is-public: bool
  }
)

;; Script versions mapping
(define-map script-versions
  { script-id: uint, version-number: uint }
  {
    version-hash: (buff 32),
    version-description: (string-utf8 200),
    created-by: principal,
    created-at-height: uint,
    word-count: uint,
    change-summary: (string-utf8 300)
  }
)

;; Owner's script index
(define-map owner-scripts
  { owner: principal, index: uint }
  { script-id: uint }
)

(define-map owner-script-count
  { owner: principal }
  { count: uint }
)

;; Hash to script mapping (prevent duplicate content)
(define-map hash-registry
  { content-hash: (buff 32) }
  { script-id: uint, registered-by: principal }
)

;; Transfer history
(define-map transfer-history
  { script-id: uint, transfer-index: uint }
  {
    from: principal,
    to: principal,
    transferred-at: uint,
    transfer-note: (string-utf8 200)
  }
)

;; Dispute records
(define-map disputes
  { script-id: uint }
  {
    filed-by: principal,
    dispute-reason: (string-utf8 500),
    filed-at: uint,
    status: uint
  }
)

;; Collaborative works (co-authors)
(define-map collaborators
  { script-id: uint, collaborator: principal }
  { added-at: uint, role: (string-ascii 50) }
)

;; Read-only functions

;; Get script details
(define-read-only (get-script-details (script-id uint))
  (map-get? scripts { script-id: script-id })
)

;; Get specific version details
(define-read-only (get-version-details (script-id uint) (version-number uint))
  (map-get? script-versions { script-id: script-id, version-number: version-number })
)

;; Verify ownership
(define-read-only (verify-ownership (script-id uint) (owner principal))
  (match (map-get? scripts { script-id: script-id })
    script (ok (is-eq (get owner script) owner))
    (err err-not-found)
  )
)

;; Check if hash already registered
(define-read-only (is-hash-registered (content-hash (buff 32)))
  (is-some (map-get? hash-registry { content-hash: content-hash }))
)

;; Get script by hash
(define-read-only (get-script-by-hash (content-hash (buff 32)))
  (map-get? hash-registry { content-hash: content-hash })
)

;; Get owner's script count
(define-read-only (get-owner-script-count (owner principal))
  (default-to { count: u0 } (map-get? owner-script-count { owner: owner }))
)

;; Get owner's script by index
(define-read-only (get-owner-script-by-index (owner principal) (index uint))
  (map-get? owner-scripts { owner: owner, index: index })
)

;; Get transfer history
(define-read-only (get-transfer-record (script-id uint) (transfer-index uint))
  (map-get? transfer-history { script-id: script-id, transfer-index: transfer-index })
)

;; Get dispute information
(define-read-only (get-dispute-details (script-id uint))
  (map-get? disputes { script-id: script-id })
)

;; Check if user is collaborator
(define-read-only (is-collaborator (script-id uint) (user principal))
  (is-some (map-get? collaborators { script-id: script-id, collaborator: user }))
)

;; Get platform statistics
(define-read-only (get-platform-stats)
  (ok {
    total-scripts: (var-get script-counter),
    total-versions: (var-get version-counter),
    total-registrations: (var-get total-registrations),
    current-fee: (var-get platform-fee)
  })
)

;; Get current fee
(define-read-only (get-registration-fee)
  (ok (var-get platform-fee))
)

;; Private functions

;; Validate string length
(define-private (is-valid-title (title (string-ascii 100)))
  (> (len title) u0)
)

(define-private (is-valid-description (description (string-utf8 500)))
  (> (len description) u0)
)

;; Validate hash format (should be 32 bytes)
(define-private (is-valid-hash (hash (buff 32)))
  (is-eq (len hash) u32)
)

;; Validate genre
(define-private (is-valid-genre (genre uint))
  (and (>= genre u1) (<= genre u7))
)

;; Check if caller is script owner or collaborator
(define-private (is-authorized (script-id uint) (caller principal))
  (match (map-get? scripts { script-id: script-id })
    script (or 
      (is-eq (get owner script) caller)
      (is-some (map-get? collaborators { script-id: script-id, collaborator: caller }))
    )
    false
  )
)

;; Public functions

;; Register a new script
(define-public (register-script 
  (title (string-ascii 100))
  (description (string-utf8 500))
  (content-hash (buff 32))
  (genre uint)
  (word-count uint)
  (is-public bool)
)
  (let
    (
      (new-script-id (+ (var-get script-counter) u1))
      (caller tx-sender)
      (current-height stacks-block-height)
      (owner-count (get count (get-owner-script-count caller)))
    )
    ;; Validations
    (asserts! (is-valid-title title) (err err-invalid-input))
    (asserts! (is-valid-description description) (err err-invalid-input))
    (asserts! (is-valid-hash content-hash) (err err-invalid-hash))
    (asserts! (is-valid-genre genre) (err err-invalid-input))
    (asserts! (not (is-hash-registered content-hash)) (err err-duplicate-hash))
    
    ;; Store script data
    (map-set scripts
      { script-id: new-script-id }
      {
        owner: caller,
        title: title,
        description: description,
        content-hash: content-hash,
        genre: genre,
        word-count: word-count,
        registration-height: current-height,
        registration-timestamp: burn-block-height,
        status: status-active,
        version-count: u0,
        transfer-count: u0,
        is-public: is-public
      }
    )
    
    ;; Register hash
    (map-set hash-registry
      { content-hash: content-hash }
      { script-id: new-script-id, registered-by: caller }
    )
    
    ;; Update owner's index
    (map-set owner-scripts
      { owner: caller, index: owner-count }
      { script-id: new-script-id }
    )
    
    (map-set owner-script-count
      { owner: caller }
      { count: (+ owner-count u1) }
    )
    
    ;; Update counters
    (var-set script-counter new-script-id)
    (var-set total-registrations (+ (var-get total-registrations) u1))
    
    (ok new-script-id)
  )
)

;; Add a new version to existing script
(define-public (add-version
  (script-id uint)
  (version-hash (buff 32))
  (version-description (string-utf8 200))
  (word-count uint)
  (change-summary (string-utf8 300))
)
  (let
    (
      (caller tx-sender)
      (script-data (unwrap! (get-script-details script-id) (err err-not-found)))
      (current-version-count (get version-count script-data))
      (new-version-number (+ current-version-count u1))
    )
    ;; Authorization check
    (asserts! (is-authorized script-id caller) (err err-unauthorized))
    (asserts! (is-valid-hash version-hash) (err err-invalid-hash))
    (asserts! (is-eq (get status script-data) status-active) (err err-invalid-status))
    
    ;; Store version
    (map-set script-versions
      { script-id: script-id, version-number: new-version-number }
      {
        version-hash: version-hash,
        version-description: version-description,
        created-by: caller,
        created-at-height: stacks-block-height,
        word-count: word-count,
        change-summary: change-summary
      }
    )
    
    ;; Update script version count
    (map-set scripts
      { script-id: script-id }
      (merge script-data { version-count: new-version-number })
    )
    
    ;; Update counter
    (var-set version-counter (+ (var-get version-counter) u1))
    
    (ok new-version-number)
  )
)

;; Transfer ownership
(define-public (transfer-ownership
  (script-id uint)
  (new-owner principal)
  (transfer-note (string-utf8 200))
)
  (let
    (
      (caller tx-sender)
      (script-data (unwrap! (get-script-details script-id) (err err-not-found)))
      (current-transfer-count (get transfer-count script-data))
      (old-owner (get owner script-data))
    )
    ;; Only current owner can transfer
    (asserts! (is-eq (get owner script-data) caller) (err err-unauthorized))
    (asserts! (not (is-eq caller new-owner)) (err err-invalid-input))
    (asserts! (is-eq (get status script-data) status-active) (err err-invalid-status))
    
    ;; Record transfer history
    (map-set transfer-history
      { script-id: script-id, transfer-index: current-transfer-count }
      {
        from: caller,
        to: new-owner,
        transferred-at: burn-block-height,
        transfer-note: transfer-note
      }
    )
    
    ;; Update script owner and status
    (map-set scripts
      { script-id: script-id }
      (merge script-data {
        owner: new-owner,
        transfer-count: (+ current-transfer-count u1),
        status: status-transferred
      })
    )
    
    ;; Update new owner's index
    (let ((new-owner-count (get count (get-owner-script-count new-owner))))
      (map-set owner-scripts
        { owner: new-owner, index: new-owner-count }
        { script-id: script-id }
      )
      (map-set owner-script-count
        { owner: new-owner }
        { count: (+ new-owner-count u1) }
      )
    )
    
    (ok true)
  )
)

;; Update script status
(define-public (update-status (script-id uint) (new-status uint))
  (let
    (
      (caller tx-sender)
      (script-data (unwrap! (get-script-details script-id) (err err-not-found)))
    )
    ;; Only owner can update status
    (asserts! (is-eq (get owner script-data) caller) (err err-unauthorized))
    (asserts! (or (is-eq new-status status-active) 
                  (is-eq new-status status-archived))
              (err err-invalid-status))
    
    ;; Update status
    (map-set scripts
      { script-id: script-id }
      (merge script-data { status: new-status })
    )
    
    (ok true)
  )
)

;; File a dispute
(define-public (file-dispute
  (script-id uint)
  (dispute-reason (string-utf8 500))
)
  (let
    (
      (caller tx-sender)
      (script-data (unwrap! (get-script-details script-id) (err err-not-found)))
    )
    ;; Cannot dispute own script
    (asserts! (not (is-eq (get owner script-data) caller)) (err err-unauthorized))
    (asserts! (> (len dispute-reason) u0) (err err-invalid-input))
    
    ;; Record dispute
    (map-set disputes
      { script-id: script-id }
      {
        filed-by: caller,
        dispute-reason: dispute-reason,
        filed-at: burn-block-height,
        status: status-disputed
      }
    )
    
    ;; Update script status
    (map-set scripts
      { script-id: script-id }
      (merge script-data { status: status-disputed })
    )
    
    (ok true)
  )
)

;; Add collaborator
(define-public (add-collaborator
  (script-id uint)
  (collaborator principal)
  (role (string-ascii 50))
)
  (let
    (
      (caller tx-sender)
      (script-data (unwrap! (get-script-details script-id) (err err-not-found)))
    )
    ;; Only owner can add collaborators
    (asserts! (is-eq (get owner script-data) caller) (err err-unauthorized))
    (asserts! (not (is-eq caller collaborator)) (err err-invalid-input))
    
    ;; Add collaborator
    (map-set collaborators
      { script-id: script-id, collaborator: collaborator }
      { added-at: burn-block-height, role: role }
    )
    
    (ok true)
  )
)

;; Remove collaborator
(define-public (remove-collaborator
  (script-id uint)
  (collaborator principal)
)
  (let
    (
      (caller tx-sender)
      (script-data (unwrap! (get-script-details script-id) (err err-not-found)))
    )
    ;; Only owner can remove collaborators
    (asserts! (is-eq (get owner script-data) caller) (err err-unauthorized))
    
    ;; Remove collaborator
    (map-delete collaborators { script-id: script-id, collaborator: collaborator })
    
    (ok true)
  )
)

;; Admin function to update platform fee (only contract owner)
(define-public (update-platform-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) (err err-owner-only))
    (var-set platform-fee new-fee)
    (ok true)
  )
)

;; Admin function to update fee collector (only contract owner)
(define-public (update-fee-collector (new-collector principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) (err err-owner-only))
    (var-set fee-collector new-collector)
    (ok true)
  )
)

;; title: scriptx
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

