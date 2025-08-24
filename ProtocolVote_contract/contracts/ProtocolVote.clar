
;; title: ProtocolVote
;; version: 1.0.0
;; summary: A voting system smart contract for DeFi protocol parameter changes
;; description: This contract allows governance token holders to propose and vote on protocol parameter changes

;; traits
;;

;; token definitions
;;

;; constants
;;

;; Error constants
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-PROPOSAL-NOT-FOUND (err u101))
(define-constant ERR-PROPOSAL-EXPIRED (err u102))
(define-constant ERR-PROPOSAL-NOT-ACTIVE (err u103))
(define-constant ERR-ALREADY-VOTED (err u104))
(define-constant ERR-INSUFFICIENT-BALANCE (err u105))
(define-constant ERR-PROPOSAL-ALREADY-EXECUTED (err u106))
(define-constant ERR-QUORUM-NOT-MET (err u107))
(define-constant ERR-MAJORITY-NOT-REACHED (err u108))

;; Contract constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant VOTING-PERIOD u1440) ;; 1440 blocks (~1 day assuming 1 block per minute)
(define-constant QUORUM-THRESHOLD u1000000) ;; 1M tokens required for quorum (in microSTX)
(define-constant MAJORITY-THRESHOLD u50) ;; 50% majority required

;; data vars
;;

(define-data-var proposal-counter uint u0)
(define-data-var governance-token principal 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM) ;; Placeholder governance token

;; data maps
;;

;; Proposals map
(define-map proposals
    uint ;; proposal-id
    {
        proposer: principal,
        title: (string-utf8 256),
        description: (string-utf8 1024),
        parameter-name: (string-ascii 64),
        new-value: uint,
        votes-for: uint,
        votes-against: uint,
        start-height: uint,
        end-height: uint,
        executed: bool,
        active: bool
    }
)

;; Track user votes per proposal
(define-map votes
    {proposal-id: uint, voter: principal}
    {vote: bool, amount: uint} ;; true = for, false = against
)

;; User voting power (simulated governance token balance)
(define-map voting-power
    principal
    uint
)

;; public functions
;;

;; Initialize voting power for users (in a real implementation, this would read from governance token)
(define-public (set-voting-power (user principal) (power uint))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (ok (map-set voting-power user power))
    )
)

;; Create a new proposal
(define-public (create-proposal 
    (title (string-utf8 256))
    (description (string-utf8 1024))
    (parameter-name (string-ascii 64))
    (new-value uint))
    (let
        (
            (proposal-id (+ (var-get proposal-counter) u1))
            (current-height block-height)
        )
        (begin
            ;; Check if proposer has minimum voting power (could add this requirement)
            (asserts! (> (get-voting-power tx-sender) u0) ERR-INSUFFICIENT-BALANCE)
            
            ;; Create the proposal
            (map-set proposals proposal-id {
                proposer: tx-sender,
                title: title,
                description: description,
                parameter-name: parameter-name,
                new-value: new-value,
                votes-for: u0,
                votes-against: u0,
                start-height: current-height,
                end-height: (+ current-height VOTING-PERIOD),
                executed: false,
                active: true
            })
            
            ;; Update proposal counter
            (var-set proposal-counter proposal-id)
            
            (ok proposal-id)
        )
    )
)

;; Vote on a proposal
(define-public (vote (proposal-id uint) (vote-for bool))
    (let
        (
            (proposal (unwrap! (map-get? proposals proposal-id) ERR-PROPOSAL-NOT-FOUND))
            (voter-power (get-voting-power tx-sender))
            (current-height block-height)
        )
        (begin
            ;; Check if proposal exists and is active
            (asserts! (get active proposal) ERR-PROPOSAL-NOT-ACTIVE)
            
            ;; Check if voting period is still active
            (asserts! (<= current-height (get end-height proposal)) ERR-PROPOSAL-EXPIRED)
            
            ;; Check if user hasn't voted yet
            (asserts! (is-none (map-get? votes {proposal-id: proposal-id, voter: tx-sender})) ERR-ALREADY-VOTED)
            
            ;; Check if user has voting power
            (asserts! (> voter-power u0) ERR-INSUFFICIENT-BALANCE)
            
            ;; Record the vote
            (map-set votes 
                {proposal-id: proposal-id, voter: tx-sender}
                {vote: vote-for, amount: voter-power}
            )
            
            ;; Update proposal vote counts
            (if vote-for
                (map-set proposals proposal-id 
                    (merge proposal {votes-for: (+ (get votes-for proposal) voter-power)}))
                (map-set proposals proposal-id 
                    (merge proposal {votes-against: (+ (get votes-against proposal) voter-power)}))
            )
            
            (ok true)
        )
    )
)

;; Execute a proposal if it passes
(define-public (execute-proposal (proposal-id uint))
    (let
        (
            (proposal (unwrap! (map-get? proposals proposal-id) ERR-PROPOSAL-NOT-FOUND))
            (current-height block-height)
            (total-votes (+ (get votes-for proposal) (get votes-against proposal)))
        )
        (begin
            ;; Check if proposal exists
            (asserts! (get active proposal) ERR-PROPOSAL-NOT-ACTIVE)
            
            ;; Check if voting period has ended
            (asserts! (> current-height (get end-height proposal)) ERR-PROPOSAL-EXPIRED)
            
            ;; Check if not already executed
            (asserts! (not (get executed proposal)) ERR-PROPOSAL-ALREADY-EXECUTED)
            
            ;; Check if quorum is met
            (asserts! (>= total-votes QUORUM-THRESHOLD) ERR-QUORUM-NOT-MET)
            
            ;; Check if majority is reached
            (asserts! (> (* (get votes-for proposal) u100) (* total-votes MAJORITY-THRESHOLD)) ERR-MAJORITY-NOT-REACHED)
            
            ;; Mark as executed
            (map-set proposals proposal-id 
                (merge proposal {executed: true}))
            
            ;; In a real implementation, this would trigger the actual parameter change
            ;; For now, we just mark it as executed
            
            (ok true)
        )
    )
)

;; Cancel a proposal (only by proposer or contract owner)
(define-public (cancel-proposal (proposal-id uint))
    (let
        (
            (proposal (unwrap! (map-get? proposals proposal-id) ERR-PROPOSAL-NOT-FOUND))
        )
        (begin
            ;; Check authorization
            (asserts! 
                (or 
                    (is-eq tx-sender (get proposer proposal))
                    (is-eq tx-sender CONTRACT-OWNER)
                ) 
                ERR-NOT-AUTHORIZED
            )
            
            ;; Check if not already executed
            (asserts! (not (get executed proposal)) ERR-PROPOSAL-ALREADY-EXECUTED)
            
            ;; Mark as inactive
            (map-set proposals proposal-id 
                (merge proposal {active: false}))
            
            (ok true)
        )
    )
)

;; read only functions
;;

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
    (map-get? proposals proposal-id)
)

;; Get user's vote on a proposal
(define-read-only (get-user-vote (proposal-id uint) (user principal))
    (map-get? votes {proposal-id: proposal-id, voter: user})
)

;; Get user's voting power
(define-read-only (get-voting-power (user principal))
    (default-to u0 (map-get? voting-power user))
)

;; Get current proposal counter
(define-read-only (get-proposal-counter)
    (var-get proposal-counter)
)

;; Check if proposal can be executed
(define-read-only (can-execute-proposal (proposal-id uint))
    (match (map-get? proposals proposal-id)
        proposal 
        (let
            (
                (current-height block-height)
                (total-votes (+ (get votes-for proposal) (get votes-against proposal)))
            )
            (and
                (get active proposal)
                (> current-height (get end-height proposal))
                (not (get executed proposal))
                (>= total-votes QUORUM-THRESHOLD)
                (> (* (get votes-for proposal) u100) (* total-votes MAJORITY-THRESHOLD))
            )
        )
        false
    )
)

;; Get proposal results
(define-read-only (get-proposal-results (proposal-id uint))
    (match (map-get? proposals proposal-id)
        proposal
        (let
            (
                (total-votes (+ (get votes-for proposal) (get votes-against proposal)))
                (for-percentage (if (> total-votes u0) 
                    (/ (* (get votes-for proposal) u100) total-votes) 
                    u0))
            )
            (some {
                votes-for: (get votes-for proposal),
                votes-against: (get votes-against proposal),
                total-votes: total-votes,
                for-percentage: for-percentage,
                quorum-met: (>= total-votes QUORUM-THRESHOLD),
                majority-reached: (> for-percentage MAJORITY-THRESHOLD)
            })
        )
        none
    )
)

;; private functions
;;

