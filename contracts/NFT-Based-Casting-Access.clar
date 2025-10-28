;; title: NFT-Based-Casting-Access

(define-non-fungible-token talent-nft uint)

(define-data-var next-talent-id uint u1)
(define-data-var next-role-id uint u1)
(define-data-var contract-owner principal tx-sender)

(define-map talent-profiles uint {
    owner: principal,
    name: (string-ascii 50),
    experience-years: uint,
    verified: bool,
    created-at: uint
})

(define-map casting-roles uint {
    creator: principal,
    title: (string-ascii 100),
    description: (string-ascii 500),
    min-experience: uint,
    requires-verification: bool,
    is-active: bool,
    created-at: uint,
    audition-deadline: uint
})

(define-map role-applications {role-id: uint, talent-id: uint} {
    applied-at: uint,
    status: (string-ascii 20)
})

(define-map verifications uint {
    verifier: principal,
    verified-at: uint,
    verification-type: (string-ascii 50)
})

(define-map talent-ratings {role-id: uint, talent-id: uint} {
    rating: uint,
    rated-by: principal,
    rated-at: uint,
    comment: (string-ascii 200)
})

(define-map talent-reputation uint {
    total-ratings: uint,
    rating-sum: uint,
    completed-roles: uint
})

(define-constant ERR-NOT-AUTHORIZED (err u1001))
(define-constant ERR-TALENT-NOT-FOUND (err u1002))
(define-constant ERR-ROLE-NOT-FOUND (err u1003))
(define-constant ERR-ALREADY-APPLIED (err u1004))
(define-constant ERR-NOT-VERIFIED (err u1005))
(define-constant ERR-INSUFFICIENT-EXPERIENCE (err u1006))
(define-constant ERR-ROLE-INACTIVE (err u1007))
(define-constant ERR-DEADLINE-PASSED (err u1008))
(define-constant ERR-NFT-NOT-OWNED (err u1009))
(define-constant ERR-ALREADY-VERIFIED (err u1010))
(define-constant ERR-ALREADY-RATED (err u1011))
(define-constant ERR-INVALID-RATING (err u1012))
(define-constant ERR-NOT-ACCEPTED (err u1013))

(define-public (mint-talent-nft (name (string-ascii 50)) (experience-years uint))
    (let ((talent-id (var-get next-talent-id)))
        (try! (nft-mint? talent-nft talent-id tx-sender))
        (map-set talent-profiles talent-id {
            owner: tx-sender,
            name: name,
            experience-years: experience-years,
            verified: false,
            created-at: stacks-block-height
        })
        (var-set next-talent-id (+ talent-id u1))
        (ok talent-id)
    )
)

(define-public (verify-talent (talent-id uint) (verification-type (string-ascii 50)))
    (let ((profile (unwrap! (map-get? talent-profiles talent-id) ERR-TALENT-NOT-FOUND)))
        (asserts! (is-eq tx-sender (var-get contract-owner)) ERR-NOT-AUTHORIZED)
        (asserts! (not (get verified profile)) ERR-ALREADY-VERIFIED)
        (map-set talent-profiles talent-id (merge profile {verified: true}))
        (map-set verifications talent-id {
            verifier: tx-sender,
            verified-at: stacks-block-height,
            verification-type: verification-type
        })
        (ok true)
    )
)

(define-public (create-casting-role 
    (title (string-ascii 100)) 
    (description (string-ascii 500)) 
    (min-experience uint) 
    (requires-verification bool)
    (audition-deadline uint))
    (let ((role-id (var-get next-role-id)))
        (asserts! (> audition-deadline stacks-block-height) ERR-DEADLINE-PASSED)
        (map-set casting-roles role-id {
            creator: tx-sender,
            title: title,
            description: description,
            min-experience: min-experience,
            requires-verification: requires-verification,
            is-active: true,
            created-at: stacks-block-height,
            audition-deadline: audition-deadline
        })
        (var-set next-role-id (+ role-id u1))
        (ok role-id)
    )
)

(define-public (apply-for-role (role-id uint) (talent-id uint))
    (let (
        (role (unwrap! (map-get? casting-roles role-id) ERR-ROLE-NOT-FOUND))
        (profile (unwrap! (map-get? talent-profiles talent-id) ERR-TALENT-NOT-FOUND))
        (application-key {role-id: role-id, talent-id: talent-id})
    )
        (asserts! (is-eq (nft-get-owner? talent-nft talent-id) (some tx-sender)) ERR-NFT-NOT-OWNED)
        (asserts! (get is-active role) ERR-ROLE-INACTIVE)
        (asserts! (< stacks-block-height (get audition-deadline role)) ERR-DEADLINE-PASSED)
        (asserts! (>= (get experience-years profile) (get min-experience role)) ERR-INSUFFICIENT-EXPERIENCE)
        (asserts! (or (not (get requires-verification role)) (get verified profile)) ERR-NOT-VERIFIED)
        (asserts! (is-none (map-get? role-applications application-key)) ERR-ALREADY-APPLIED)
        
        (map-set role-applications application-key {
            applied-at: stacks-block-height,
            status: "pending"
        })
        (ok true)
    )
)

(define-public (update-application-status (role-id uint) (talent-id uint) (new-status (string-ascii 20)))
    (let (
        (role (unwrap! (map-get? casting-roles role-id) ERR-ROLE-NOT-FOUND))
        (application-key {role-id: role-id, talent-id: talent-id})
        (application (unwrap! (map-get? role-applications application-key) ERR-TALENT-NOT-FOUND))
    )
        (asserts! (is-eq tx-sender (get creator role)) ERR-NOT-AUTHORIZED)
        (map-set role-applications application-key (merge application {status: new-status}))
        (ok true)
    )
)

(define-public (deactivate-role (role-id uint))
    (let ((role (unwrap! (map-get? casting-roles role-id) ERR-ROLE-NOT-FOUND)))
        (asserts! (is-eq tx-sender (get creator role)) ERR-NOT-AUTHORIZED)
        (map-set casting-roles role-id (merge role {is-active: false}))
        (ok true)
    )
)

(define-public (transfer-talent-nft (talent-id uint) (recipient principal))
    (begin
        (asserts! (is-eq (nft-get-owner? talent-nft talent-id) (some tx-sender)) ERR-NOT-AUTHORIZED)
        (try! (nft-transfer? talent-nft talent-id tx-sender recipient))
        (let ((profile (unwrap! (map-get? talent-profiles talent-id) ERR-TALENT-NOT-FOUND)))
            (map-set talent-profiles talent-id (merge profile {owner: recipient}))
            (ok true)
        )
    )
)

(define-public (update-talent-profile (talent-id uint) (name (string-ascii 50)) (experience-years uint))
    (let ((profile (unwrap! (map-get? talent-profiles talent-id) ERR-TALENT-NOT-FOUND)))
        (asserts! (is-eq (nft-get-owner? talent-nft talent-id) (some tx-sender)) ERR-NOT-AUTHORIZED)
        (map-set talent-profiles talent-id (merge profile {
            name: name,
            experience-years: experience-years
        }))
        (ok true)
    )
)

(define-read-only (get-talent-profile (talent-id uint))
    (map-get? talent-profiles talent-id)
)

(define-read-only (get-casting-role (role-id uint))
    (map-get? casting-roles role-id)
)

(define-read-only (get-application-status (role-id uint) (talent-id uint))
    (map-get? role-applications {role-id: role-id, talent-id: talent-id})
)

(define-read-only (get-verification (talent-id uint))
    (map-get? verifications talent-id)
)

(define-read-only (is-talent-verified (talent-id uint))
    (match (map-get? talent-profiles talent-id)
        profile (get verified profile)
        false
    )
)

(define-read-only (can-apply-for-role (role-id uint) (talent-id uint))
    (match (map-get? casting-roles role-id)
        role (match (map-get? talent-profiles talent-id)
            profile (and 
                (get is-active role)
                (< stacks-block-height (get audition-deadline role))
                (>= (get experience-years profile) (get min-experience role))
                (or (not (get requires-verification role)) (get verified profile))
                (is-none (map-get? role-applications {role-id: role-id, talent-id: talent-id}))
            )
            false
        )
        false
    )
)

(define-read-only (get-next-talent-id)
    (var-get next-talent-id)
)

(define-read-only (get-next-role-id)
    (var-get next-role-id)
)

(define-read-only (get-contract-owner)
    (var-get contract-owner)
)

(define-public (set-contract-owner (new-owner principal))
    (begin
        (asserts! (is-eq tx-sender (var-get contract-owner)) ERR-NOT-AUTHORIZED)
        (var-set contract-owner new-owner)
        (ok true)
    )
)

(define-read-only (get-talent-roles (talent-id uint))
    (let ((applications (list)))
        (ok applications)
    )
)

(define-read-only (is-role-creator (role-id uint) (user principal))
    (match (map-get? casting-roles role-id)
        role (is-eq user (get creator role))
        false
    )
)

(define-read-only (get-role-applications-count (role-id uint))
    u0
)

(define-public (batch-verify-talents (talent-ids (list 10 uint)) (verification-type (string-ascii 50)))
    (begin
        (asserts! (is-eq tx-sender (var-get contract-owner)) ERR-NOT-AUTHORIZED)
        (fold verify-talent-in-batch talent-ids (ok true))
    )
)

(define-private (verify-talent-in-batch (talent-id uint) (previous-result (response bool uint)))
    (match previous-result
        success (match (map-get? talent-profiles talent-id)
            profile (if (get verified profile)
                (ok true)
                (begin
                    (map-set talent-profiles talent-id (merge profile {verified: true}))
                    (map-set verifications talent-id {
                        verifier: tx-sender,
                        verified-at: stacks-block-height,
                        verification-type: "batch-verification"
                    })
                    (ok true)
                )
            )
            (ok true)
        )
        error (err (unwrap-err-panic previous-result))
    )
)

(define-public (rate-talent (role-id uint) (talent-id uint) (rating uint) (comment (string-ascii 200)))
    (let (
        (role (unwrap! (map-get? casting-roles role-id) ERR-ROLE-NOT-FOUND))
        (application-key {role-id: role-id, talent-id: talent-id})
        (application (unwrap! (map-get? role-applications application-key) ERR-TALENT-NOT-FOUND))
        (current-reputation (default-to {total-ratings: u0, rating-sum: u0, completed-roles: u0} (map-get? talent-reputation talent-id)))
    )
        (asserts! (is-eq tx-sender (get creator role)) ERR-NOT-AUTHORIZED)
        (asserts! (is-eq (get status application) "accepted") ERR-NOT-ACCEPTED)
        (asserts! (and (>= rating u1) (<= rating u5)) ERR-INVALID-RATING)
        (asserts! (is-none (map-get? talent-ratings application-key)) ERR-ALREADY-RATED)
        
        (map-set talent-ratings application-key {
            rating: rating,
            rated-by: tx-sender,
            rated-at: stacks-block-height,
            comment: comment
        })
        
        (map-set talent-reputation talent-id {
            total-ratings: (+ (get total-ratings current-reputation) u1),
            rating-sum: (+ (get rating-sum current-reputation) rating),
            completed-roles: (+ (get completed-roles current-reputation) u1)
        })
        
        (ok true)
    )
)

(define-read-only (get-talent-rating (role-id uint) (talent-id uint))
    (map-get? talent-ratings {role-id: role-id, talent-id: talent-id})
)

(define-read-only (get-talent-reputation (talent-id uint))
    (map-get? talent-reputation talent-id)
)

(define-read-only (get-talent-average-rating (talent-id uint))
    (match (map-get? talent-reputation talent-id)
        reputation (if (> (get total-ratings reputation) u0)
            (ok (/ (get rating-sum reputation) (get total-ratings reputation)))
            (ok u0)
        )
        (ok u0)
    )
)
