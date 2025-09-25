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
