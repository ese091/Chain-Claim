;; ChainClaim - Decentralized Reputation and Identity on Bitcoin
;; A protocol for creating, verifying, and managing verifiable credentials and reputation

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-claim (err u104))
(define-constant err-expired (err u105))

;; Data Variables
(define-data-var claim-counter uint u0)

;; Data Maps
;; Store user profiles
(define-map user-profiles
    principal
    {
        username: (string-ascii 50),
        bio: (string-utf8 500),
        registered-at: uint,
        reputation-score: uint
    }
)

;; Store claims/credentials
(define-map claims
    uint
    {
        issuer: principal,
        subject: principal,
        claim-type: (string-ascii 50),
        claim-data: (string-utf8 1000),
        issued-at: uint,
        expires-at: (optional uint),
        revoked: bool
    }
)

;; Store endorsements (attestations from other users)
(define-map endorsements
    { claim-id: uint, endorser: principal }
    {
        endorsed-at: uint,
        comment: (string-utf8 500)
    }
)

;; Track user's claims
(define-map user-claims
    { user: principal, index: uint }
    uint
)

(define-map user-claim-count
    principal
    uint
)

;; Read-only functions

(define-read-only (get-profile (user principal))
    (ok (map-get? user-profiles user))
)

(define-read-only (get-claim (claim-id uint))
    (ok (map-get? claims claim-id))
)

(define-read-only (get-endorsement (claim-id uint) (endorser principal))
    (ok (map-get? endorsements { claim-id: claim-id, endorser: endorser }))
)

(define-read-only (get-user-claim-at-index (user principal) (index uint))
    (ok (map-get? user-claims { user: user, index: index }))
)

(define-read-only (get-user-claim-count (user principal))
    (ok (default-to u0 (map-get? user-claim-count user)))
)

(define-read-only (get-reputation-score (user principal))
    (ok (get reputation-score (default-to 
        { username: "", bio: u"", registered-at: u0, reputation-score: u0 }
        (map-get? user-profiles user)
    )))
)

(define-read-only (is-claim-valid (claim-id uint))
    (let (
        (claim (map-get? claims claim-id))
    )
    (if (is-some claim)
        (let (
            (claim-data (unwrap-panic claim))
            (current-block block-height)
        )
        (ok (and 
            (not (get revoked claim-data))
            (or 
                (is-none (get expires-at claim-data))
                (> (unwrap-panic (get expires-at claim-data)) current-block)
            )
        )))
        (ok false)
    ))
)

;; Public functions

(define-public (register-profile (username (string-ascii 50)) (bio (string-utf8 500)))
    (let (
        (caller tx-sender)
    )
    (asserts! (is-none (map-get? user-profiles caller)) err-already-exists)
    (ok (map-set user-profiles caller {
        username: username,
        bio: bio,
        registered-at: block-height,
        reputation-score: u0
    })))
)

(define-public (update-profile (username (string-ascii 50)) (bio (string-utf8 500)))
    (let (
        (caller tx-sender)
        (existing-profile (map-get? user-profiles caller))
    )
    (asserts! (is-some existing-profile) err-not-found)
    (ok (map-set user-profiles caller {
        username: username,
        bio: bio,
        registered-at: (get registered-at (unwrap-panic existing-profile)),
        reputation-score: (get reputation-score (unwrap-panic existing-profile))
    })))
)

(define-public (issue-claim 
    (subject principal)
    (claim-type (string-ascii 50))
    (claim-data (string-utf8 1000))
    (expires-at (optional uint))
)
    (let (
        (claim-id (+ (var-get claim-counter) u1))
        (caller tx-sender)
        (user-count (default-to u0 (map-get? user-claim-count subject)))
    )
    ;; Increment claim counter
    (var-set claim-counter claim-id)
    
    ;; Store the claim
    (map-set claims claim-id {
        issuer: caller,
        subject: subject,
        claim-type: claim-type,
        claim-data: claim-data,
        issued-at: block-height,
        expires-at: expires-at,
        revoked: false
    })
    
    ;; Track claim for user
    (map-set user-claims { user: subject, index: user-count } claim-id)
    (map-set user-claim-count subject (+ user-count u1))
    
    (ok claim-id))
)

(define-public (revoke-claim (claim-id uint))
    (let (
        (claim (map-get? claims claim-id))
        (caller tx-sender)
    )
    (asserts! (is-some claim) err-not-found)
    (let (
        (claim-data (unwrap-panic claim))
    )
    (asserts! (is-eq (get issuer claim-data) caller) err-unauthorized)
    (ok (map-set claims claim-id (merge claim-data { revoked: true }))))
    )
)

(define-public (endorse-claim (claim-id uint) (comment (string-utf8 500)))
    (let (
        (claim (unwrap! (map-get? claims claim-id) err-not-found))
        (caller tx-sender)
        (claim-issuer (get issuer claim))
        (subject (get subject claim))
        (subject-profile (map-get? user-profiles subject))
    )
        ;; Can't endorse your own claims
        (asserts! (not (is-eq caller claim-issuer)) err-unauthorized)
        (asserts! (not (is-eq caller subject)) err-unauthorized)
        
        ;; Store endorsement
        (map-set endorsements 
            { claim-id: claim-id, endorser: caller }
            { endorsed-at: block-height, comment: comment }
        )
        
        ;; Increase reputation score if profile exists
        (match subject-profile
            profile (map-set user-profiles subject 
                (merge profile { reputation-score: (+ (get reputation-score profile) u1) }))
            true
        )
        
        (ok true)
    )
)

(define-public (self-issue-claim 
    (claim-type (string-ascii 50))
    (claim-data (string-utf8 1000))
)
    (issue-claim tx-sender claim-type claim-data none)
)