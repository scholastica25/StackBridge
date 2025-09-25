;; title: StackBridge - Green Staking Protocol (Core Staking)
;; version: 1.0
;; summary: A decentralized staking protocol that funds verified carbon offset projects
;; description: Users stake STX to generate yield from environmental impact projects

;; constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u100))
(define-constant ERR_INSUFFICIENT_BALANCE (err u101))
(define-constant ERR_INVALID_AMOUNT (err u102))
(define-constant ERR_UNSTAKING_LOCKED (err u103))
(define-constant ERR_NO_STAKE_FOUND (err u104))

(define-constant UNBONDING_PERIOD u1008) ;; 7 days in blocks (assuming ~10min blocks)
(define-constant MIN_STAKE_AMOUNT u1000000) ;; 1 STX minimum

;; data vars
(define-data-var total-staked uint u0)
(define-data-var protocol-paused bool false)

;; data maps
(define-map stakes
    principal
    {
        amount: uint,
        stake-height: uint,
        unbonding-height: (optional uint),
    }
)

;; public functions

(define-public (stake (amount uint))
    (let (
            (staker tx-sender)
            (current-stake (default-to {
                amount: u0,
                stake-height: u0,
                unbonding-height: none,
            }
                (map-get? stakes staker)
            ))
        )
        (asserts! (not (var-get protocol-paused)) ERR_NOT_AUTHORIZED)
        (asserts! (>= amount MIN_STAKE_AMOUNT) ERR_INVALID_AMOUNT)
        (asserts! (is-none (get unbonding-height current-stake))
            ERR_UNSTAKING_LOCKED
        )

        (try! (stx-transfer? amount staker (as-contract tx-sender)))

        (map-set stakes staker {
            amount: (+ (get amount current-stake) amount),
            stake-height: (if (is-eq (get amount current-stake) u0)
                stacks-block-height
                (get stake-height current-stake)
            ),
            unbonding-height: none,
        })

        (var-set total-staked (+ (var-get total-staked) amount))
        (print {
            event: "stake",
            staker: staker,
            amount: amount,
            total-staked: (var-get total-staked),
        })
        (ok amount)
    )
)

(define-public (initiate-unstake (amount uint))
    (let (
            (staker tx-sender)
            (current-stake (unwrap! (map-get? stakes staker) ERR_NO_STAKE_FOUND))
        )
        (asserts! (not (var-get protocol-paused)) ERR_NOT_AUTHORIZED)
        (asserts! (>= (get amount current-stake) amount) ERR_INSUFFICIENT_BALANCE)
        (asserts! (> amount u0) ERR_INVALID_AMOUNT)
        (asserts! (is-none (get unbonding-height current-stake))
            ERR_UNSTAKING_LOCKED
        )

        (map-set stakes staker {
            amount: (get amount current-stake),
            stake-height: (get stake-height current-stake),
            unbonding-height: (some (+ stacks-block-height UNBONDING_PERIOD)),
        })

        (print {
            event: "initiate-unstake",
            staker: staker,
            amount: amount,
            unbonding-height: (+ stacks-block-height UNBONDING_PERIOD),
        })
        (ok (+ stacks-block-height UNBONDING_PERIOD))
    )
)

(define-public (complete-unstake)
    (let (
            (staker tx-sender)
            (current-stake (unwrap! (map-get? stakes staker) ERR_NO_STAKE_FOUND))
            (unbonding-height (unwrap! (get unbonding-height current-stake) ERR_UNSTAKING_LOCKED))
        )
        (asserts! (>= stacks-block-height unbonding-height) ERR_UNSTAKING_LOCKED)

        (let ((stake-amount (get amount current-stake)))
            (try! (as-contract (stx-transfer? stake-amount tx-sender staker)))

            (map-delete stakes staker)
            (var-set total-staked (- (var-get total-staked) stake-amount))

            (print {
                event: "complete-unstake",
                staker: staker,
                amount: stake-amount,
            })
            (ok stake-amount)
        )
    )
)

(define-public (emergency-pause)
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
        (var-set protocol-paused true)
        (print { event: "protocol-paused" })
        (ok true)
    )
)

(define-public (emergency-unpause)
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
        (var-set protocol-paused false)
        (print { event: "protocol-unpaused" })
        (ok true)
    )
)

;; read only functions

(define-read-only (get-stake (staker principal))
    (map-get? stakes staker)
)

(define-read-only (get-total-staked)
    (var-get total-staked)
)

(define-read-only (can-complete-unstake (staker principal))
    (match (map-get? stakes staker)
        current-stake (match (get unbonding-height current-stake)
            unbonding-height (>= stacks-block-height unbonding-height)
            false
        )
        false
    )
)

(define-read-only (get-protocol-status)
    {
        total-staked: (var-get total-staked),
        protocol-paused: (var-get protocol-paused),
    }
)

;; Additional constants for rewards
(define-constant ERR_INSUFFICIENT_TREASURY (err u106))
(define-constant PROTOCOL_FEE_BPS u1000) ;; 10% fee (1000 basis points)
(define-constant BASIS_POINTS u10000)

;; Additional data vars for rewards
(define-data-var reward-pool uint u0)
(define-data-var total-rewards-distributed uint u0)
(define-data-var treasury-balance uint u0)
(define-data-var last-reward-update uint u0)

;; Additional data maps for rewards
(define-map rewards-claimed
    principal
    uint
)

(define-map reward-rates
    uint ;; stacks-block height
    uint ;; reward rate per block per STX staked
)

;; reward distribution functions

(define-public (claim-rewards)
    (let (
            (staker tx-sender)
            (current-stake (unwrap! (map-get? stakes staker) ERR_NO_STAKE_FOUND))
            (pending-rewards (get-pending-rewards staker))
        )
        (asserts! (> pending-rewards u0) ERR_INVALID_AMOUNT)
        (asserts! (<= pending-rewards (var-get reward-pool))
            ERR_INSUFFICIENT_TREASURY
        )

        (try! (as-contract (stx-transfer? pending-rewards tx-sender staker)))

        (map-set rewards-claimed staker
            (+ (default-to u0 (map-get? rewards-claimed staker)) pending-rewards)
        )
        (var-set reward-pool (- (var-get reward-pool) pending-rewards))
        (var-set total-rewards-distributed
            (+ (var-get total-rewards-distributed) pending-rewards)
        )

        (print {
            event: "claim-rewards",
            staker: staker,
            amount: pending-rewards,
        })
        (ok pending-rewards)
    )
)

(define-public (fund-reward-pool (amount uint))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
        (asserts! (> amount u0) ERR_INVALID_AMOUNT)

        (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
        (var-set reward-pool (+ (var-get reward-pool) amount))

        (print {
            event: "fund-reward-pool",
            amount: amount,
            new-pool-balance: (var-get reward-pool),
        })
        (ok amount)
    )
)

(define-public (transfer-to-treasury (amount uint))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
        (asserts! (> amount u0) ERR_INVALID_AMOUNT)
        (asserts! (<= amount (stx-get-balance (as-contract tx-sender)))
            ERR_INSUFFICIENT_TREASURY
        )

        (try! (as-contract (stx-transfer? amount tx-sender CONTRACT_OWNER)))
        (var-set treasury-balance (+ (var-get treasury-balance) amount))

        (print {
            event: "treasury-transfer",
            amount: amount,
        })
        (ok amount)
    )
)

;; reward calculation functions

(define-read-only (get-pending-rewards (staker principal))
    (match (map-get? stakes staker)
        current-stake (let (
                (stake-amount (get amount current-stake))
                (stake-start (get stake-height current-stake))
                (blocks-staked (- stacks-block-height stake-start))
                (claimed-rewards (default-to u0 (map-get? rewards-claimed staker)))
                (base-reward (/ (* stake-amount blocks-staked) u100000)) ;; Simple linear calculation
            )
            (if (> base-reward claimed-rewards)
                (- base-reward claimed-rewards)
                u0
            )
        )
        u0
    )
)

(define-read-only (get-reward-pool-status)
    {
        reward-pool: (var-get reward-pool),
        total-rewards-distributed: (var-get total-rewards-distributed),
        treasury-balance: (var-get treasury-balance),
    }
)

(define-read-only (get-staker-info (staker principal))
    (match (map-get? stakes staker)
        current-stake
        {
            stake: (some current-stake),
            pending-rewards: (get-pending-rewards staker),
            total-claimed: (default-to u0 (map-get? rewards-claimed staker)),
        }
        {
            stake: none,
            pending-rewards: u0,
            total-claimed: u0,
        }
    )
)
