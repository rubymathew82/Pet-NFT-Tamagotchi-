(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-token-not-found (err u102))
(define-constant err-pet-dead (err u103))
(define-constant err-already-fed-today (err u104))
(define-constant err-already-played-today (err u105))
(define-constant err-pet-too-young (err u106))
(define-constant err-invalid-price (err u107))
(define-constant err-not-listed (err u108))
(define-constant err-insufficient-payment (err u109))
(define-constant err-cannot-buy-own-pet (err u110))
(define-constant err-achievement-already-unlocked (err u111))

(define-constant achievement-first-pet u0)
(define-constant achievement-caring-owner u1)
(define-constant achievement-power-trainer u2)
(define-constant achievement-survivor u3)
(define-constant achievement-collector u4)
(define-constant achievement-merchant u5)
(define-constant achievement-veteran u6)
(define-constant achievement-master u7)

(define-constant pet-state-egg u0)
(define-constant pet-state-baby u1)
(define-constant pet-state-adult u2)
(define-constant pet-state-dead u3)

(define-constant blocks-per-day u144)
(define-constant days-to-hatch u1)
(define-constant days-to-adult u3)
(define-constant max-days-without-care u3)

(define-data-var last-token-id uint u0)

(define-non-fungible-token pet-tamagotchi uint)

(define-map pets uint {
    owner: principal,
    name: (string-ascii 32),
    birth-block: uint,
    last-fed: uint,
    last-played: uint,
    happiness: uint,
    hunger: uint,
    state: uint,
    interactions: uint,
    xp: uint,
    level: uint
})

(define-map pet-daily-interactions uint {
    last-interaction-day: uint,
    fed-today: bool,
    played-today: bool
})

(define-map pet-listings uint {
    seller: principal,
    price: uint,
    listed-at: uint
})

(define-map player-achievements principal {
    achievements: (list 10 uint),
    total-pets-owned: uint,
    total-interactions: uint,
    pets-created: uint,
    pets-sold: uint
})

(define-map achievement-data uint {
    name: (string-ascii 32),
    description: (string-ascii 64),
    requirement: uint
})

(define-map leaderboard-by-level uint {
    token-id: uint,
    pet-name: (string-ascii 32),
    level: uint,
    xp: uint,
    owner: principal
})

(define-map leaderboard-by-interactions uint {
    token-id: uint,
    pet-name: (string-ascii 32),
    interactions: uint,
    owner: principal
})

(define-map leaderboard-by-age uint {
    token-id: uint,
    pet-name: (string-ascii 32),
    age-in-days: uint,
    owner: principal
})

(define-data-var leaderboard-level-size uint u0)
(define-data-var leaderboard-interactions-size uint u0)
(define-data-var leaderboard-age-size uint u0)
(define-data-var max-leaderboard-entries uint u10)

(define-read-only (max-u (a uint) (b uint))
    (if (> a b) a b)
)

(define-read-only (get-last-token-id)
    (var-get last-token-id)
)

(define-read-only (get-pet-data (token-id uint))
    (map-get? pets token-id)
)

(define-read-only (get-pet-daily-stats (token-id uint))
    (map-get? pet-daily-interactions token-id)
)

(define-read-only (get-pet-listing (token-id uint))
    (map-get? pet-listings token-id)
)

(define-read-only (get-player-achievements (player principal))
    (default-to 
        { achievements: (list), total-pets-owned: u0, total-interactions: u0, pets-created: u0, pets-sold: u0 }
        (map-get? player-achievements player)
    )
)

(define-read-only (get-achievement-info (achievement-id uint))
    (map-get? achievement-data achievement-id)
)

(define-read-only (has-achievement (player principal) (achievement-id uint))
    (let (
        (player-data (get-player-achievements player))
        (achievement-list (get achievements player-data))
    )
    (is-some (index-of achievement-list achievement-id))
    )
)

(define-read-only (get-leaderboard-by-level (position uint))
    (map-get? leaderboard-by-level position)
)

(define-read-only (get-leaderboard-by-interactions (position uint))
    (map-get? leaderboard-by-interactions position)
)

(define-read-only (get-leaderboard-by-age (position uint))
    (map-get? leaderboard-by-age position)
)

(define-read-only (get-top-pets-by-level (limit uint))
    (let (
        (size (var-get leaderboard-level-size))
        (actual-limit (if (> limit size) size limit))
    )
    (map get-leaderboard-by-level (list u0 u1 u2 u3 u4 u5 u6 u7 u8 u9))
    )
)

(define-read-only (get-top-pets-by-interactions (limit uint))
    (let (
        (size (var-get leaderboard-interactions-size))
        (actual-limit (if (> limit size) size limit))
    )
    (map get-leaderboard-by-interactions (list u0 u1 u2 u3 u4 u5 u6 u7 u8 u9))
    )
)

(define-read-only (get-top-pets-by-age (limit uint))
    (let (
        (size (var-get leaderboard-age-size))
        (actual-limit (if (> limit size) size limit))
    )
    (map get-leaderboard-by-age (list u0 u1 u2 u3 u4 u5 u6 u7 u8 u9))
    )
)

(define-read-only (get-owner (token-id uint))
    (ok (nft-get-owner? pet-tamagotchi token-id))
)

(define-read-only (get-current-day)
    (/ stacks-block-height blocks-per-day)
)

(define-read-only (calculate-level (xp uint))
    (if (< xp u100) u1
        (if (< xp u300) u2
            (if (< xp u600) u3
                (if (< xp u1000) u4
                    (if (< xp u1500) u5
                        (+ u5 (/ (- xp u1500) u500))
                    )
                )
            )
        )
    )
)

(define-read-only (get-xp-for-next-level (current-xp uint))
    (let (
        (current-level (calculate-level current-xp))
    )
    (if (is-eq current-level u1) u100
        (if (is-eq current-level u2) u300
            (if (is-eq current-level u3) u600
                (if (is-eq current-level u4) u1000
                    (if (is-eq current-level u5) u1500
                        (+ u1500 (* (- current-level u5) u500))
                    )
                )
            )
        )
    )
    )
)

(define-private (award-xp (token-id uint) (xp-amount uint))
    (match (map-get? pets token-id)
        pet-data
        (let (
            (new-xp (+ (get xp pet-data) xp-amount))
            (new-level (calculate-level new-xp))
        )
        (map-set pets token-id 
            (merge pet-data { 
                xp: new-xp,
                level: new-level
            })
        )
        true)
        false
    )
)

(define-read-only (calculate-pet-state (token-id uint))
    (match (map-get? pets token-id)
        pet-data
        (let (
            (age-in-blocks (- stacks-block-height (get birth-block pet-data)))
            (days-since-birth (/ age-in-blocks blocks-per-day))
            (days-since-last-care (- (get-current-day) 
                                   (/ (max-u (get last-fed pet-data) (get last-played pet-data)) blocks-per-day)))
        )
        (if (> days-since-last-care max-days-without-care)
            pet-state-dead
            (if (< days-since-birth days-to-hatch)
                pet-state-egg
                (if (< days-since-birth days-to-adult)
                    pet-state-baby
                    pet-state-adult
                )
            )
        ))
        pet-state-dead
    )
)

(define-read-only (is-pet-alive (token-id uint))
    (not (is-eq (calculate-pet-state token-id) pet-state-dead))
)

(define-read-only (get-pet-status (token-id uint))
    (match (map-get? pets token-id)
        pet-data
        (let (
            (current-state (calculate-pet-state token-id))
            (current-day (get-current-day))
            (last-fed-day (/ (get last-fed pet-data) blocks-per-day))
            (last-played-day (/ (get last-played pet-data) blocks-per-day))
        )
        (ok {
            name: (get name pet-data),
            state: current-state,
            happiness: (get happiness pet-data),
            hunger: (get hunger pet-data),
            age-in-days: (/ (- stacks-block-height (get birth-block pet-data)) blocks-per-day),
            days-since-fed: (- current-day last-fed-day),
            days-since-played: (- current-day last-played-day),
            total-interactions: (get interactions pet-data),
            is-alive: (is-pet-alive token-id),
            xp: (get xp pet-data),
            level: (get level pet-data),
            xp-for-next-level: (get-xp-for-next-level (get xp pet-data))
        }))
        (err err-token-not-found)
    )
)

(define-private (update-pet-state (token-id uint))
    (match (map-get? pets token-id)
        pet-data
        (let (
            (new-state (calculate-pet-state token-id))
        )
        (map-set pets token-id 
            (merge pet-data { state: new-state })
        ))
        false
    )
)

(define-private (unlock-achievement (player principal) (achievement-id uint))
    (let (
        (player-data (get-player-achievements player))
        (current-achievements (get achievements player-data))
    )
    (if (has-achievement player achievement-id)
        false
        (begin
            (map-set player-achievements player 
                (merge player-data { 
                    achievements: (unwrap-panic (as-max-len? (append current-achievements achievement-id) u10))
                })
            )
            true
        )
    )
    )
)

(define-private (update-player-stats (player principal) (pets-created-delta uint) (interactions-delta uint) (pets-sold-delta uint))
    (let (
        (player-data (get-player-achievements player))
    )
    (map-set player-achievements player 
        (merge player-data { 
            pets-created: (+ (get pets-created player-data) pets-created-delta),
            total-interactions: (+ (get total-interactions player-data) interactions-delta),
            pets-sold: (+ (get pets-sold player-data) pets-sold-delta)
        })
    )
    )
)

(define-private (check-and-unlock-achievements (player principal))
    (let (
        (player-data (get-player-achievements player))
        (pets-created (get pets-created player-data))
        (total-interactions (get total-interactions player-data))
        (pets-sold (get pets-sold player-data))
    )
    (if (>= pets-created u1) (unlock-achievement player achievement-first-pet) false)
    (if (>= total-interactions u100) (unlock-achievement player achievement-caring-owner) false)
    (if (>= total-interactions u500) (unlock-achievement player achievement-power-trainer) false)
    (if (>= total-interactions u1000) (unlock-achievement player achievement-veteran) false)
    (if (>= pets-created u5) (unlock-achievement player achievement-collector) false)
    (if (>= pets-sold u3) (unlock-achievement player achievement-merchant) false)
    true
    )
)

(define-private (should-be-on-level-leaderboard (level uint) (xp uint))
    (let (
        (size (var-get leaderboard-level-size))
        (max-entries (var-get max-leaderboard-entries))
    )
    (if (< size max-entries)
        true
        (match (map-get? leaderboard-by-level (- size u1))
            last-entry (or (> level (get level last-entry)) (and (is-eq level (get level last-entry)) (> xp (get xp last-entry))))
            true
        )
    )
    )
)

(define-private (should-be-on-interactions-leaderboard (interactions uint))
    (let (
        (size (var-get leaderboard-interactions-size))
        (max-entries (var-get max-leaderboard-entries))
    )
    (if (< size max-entries)
        true
        (match (map-get? leaderboard-by-interactions (- size u1))
            last-entry (> interactions (get interactions last-entry))
            true
        )
    )
    )
)

(define-private (should-be-on-age-leaderboard (age-in-days uint))
    (let (
        (size (var-get leaderboard-age-size))
        (max-entries (var-get max-leaderboard-entries))
    )
    (if (< size max-entries)
        true
        (match (map-get? leaderboard-by-age (- size u1))
            last-entry (> age-in-days (get age-in-days last-entry))
            true
        )
    )
    )
)

(define-private (update-level-leaderboard (token-id uint))
    (match (map-get? pets token-id)
        pet-data
        (let (
            (pet-level (get level pet-data))
            (pet-xp (get xp pet-data))
            (pet-name (get name pet-data))
            (pet-owner (get owner pet-data))
        )
        (if (should-be-on-level-leaderboard pet-level pet-xp)
            (begin
                (update-sorted-level-leaderboard token-id pet-name pet-level pet-xp pet-owner)
                true
            )
            false
        )
        )
        false
    )
)

(define-private (update-sorted-level-leaderboard (token-id uint) (pet-name (string-ascii 32)) (level uint) (xp uint) (owner principal))
    (let (
        (current-size (var-get leaderboard-level-size))
        (max-entries (var-get max-leaderboard-entries))
    )
    (if (< current-size max-entries)
        (begin
            (map-set leaderboard-by-level current-size { token-id: token-id, pet-name: pet-name, level: level, xp: xp, owner: owner })
            (var-set leaderboard-level-size (+ current-size u1))
        )
        (map-set leaderboard-by-level (- max-entries u1) { token-id: token-id, pet-name: pet-name, level: level, xp: xp, owner: owner })
    )
    )
)

(define-private (update-interactions-leaderboard (token-id uint))
    (match (map-get? pets token-id)
        pet-data
        (let (
            (pet-interactions (get interactions pet-data))
            (pet-name (get name pet-data))
            (pet-owner (get owner pet-data))
        )
        (if (should-be-on-interactions-leaderboard pet-interactions)
            (begin
                (update-sorted-interactions-leaderboard token-id pet-name pet-interactions pet-owner)
                true
            )
            false
        )
        )
        false
    )
)

(define-private (update-sorted-interactions-leaderboard (token-id uint) (pet-name (string-ascii 32)) (interactions uint) (owner principal))
    (let (
        (current-size (var-get leaderboard-interactions-size))
        (max-entries (var-get max-leaderboard-entries))
    )
    (if (< current-size max-entries)
        (begin
            (map-set leaderboard-by-interactions current-size { token-id: token-id, pet-name: pet-name, interactions: interactions, owner: owner })
            (var-set leaderboard-interactions-size (+ current-size u1))
        )
        (map-set leaderboard-by-interactions (- max-entries u1) { token-id: token-id, pet-name: pet-name, interactions: interactions, owner: owner })
    )
    )
)

(define-public (mint-pet (name (string-ascii 32)))
    (let (
        (token-id (+ (var-get last-token-id) u1))
    )
    (try! (nft-mint? pet-tamagotchi token-id tx-sender))
    (map-set pets token-id {
        owner: tx-sender,
        name: name,
        birth-block: stacks-block-height,
        last-fed: stacks-block-height,
        last-played: stacks-block-height,
        happiness: u50,
        hunger: u50,
        state: pet-state-egg,
        interactions: u0,
        xp: u0,
        level: u1
    })
    (map-set pet-daily-interactions token-id {
        last-interaction-day: (get-current-day),
        fed-today: true,
        played-today: true
    })
    (var-set last-token-id token-id)
    
    (update-player-stats tx-sender u1 u0 u0)
    (check-and-unlock-achievements tx-sender)
    (ok token-id)
    )
)

(define-public (feed-pet (token-id uint))
    (let (
        (pet-data (unwrap! (map-get? pets token-id) (err err-token-not-found)))
        (daily-stats (default-to 
            { last-interaction-day: u0, fed-today: false, played-today: false }
            (map-get? pet-daily-interactions token-id)
        ))
        (current-day (get-current-day))
    )
    (asserts! (is-eq (some tx-sender) (nft-get-owner? pet-tamagotchi token-id)) (err err-not-token-owner))
    (asserts! (is-pet-alive token-id) (err err-pet-dead))
    (asserts! (or 
        (not (is-eq (get last-interaction-day daily-stats) current-day))
        (not (get fed-today daily-stats))
    ) (err err-already-fed-today))
    
    (update-pet-state token-id)
    
    (map-set pets token-id 
        (merge pet-data {
            last-fed: stacks-block-height,
            hunger: (if (< (get hunger pet-data) u80) (+ (get hunger pet-data) u20) u100),
            interactions: (+ (get interactions pet-data) u1)
        })
    )
    
    (award-xp token-id u10)
    
    (map-set pet-daily-interactions token-id {
        last-interaction-day: current-day,
        fed-today: true,
        played-today: (if (is-eq (get last-interaction-day daily-stats) current-day)
                          (get played-today daily-stats)
                          false)
    })
    
    (update-player-stats tx-sender u0 u1 u0)
    (check-and-unlock-achievements tx-sender)
    (update-level-leaderboard token-id)
    (update-interactions-leaderboard token-id)
    (ok true)
    )
)

(define-public (play-with-pet (token-id uint))
    (let (
        (pet-data (unwrap! (map-get? pets token-id) (err err-token-not-found)))
        (daily-stats (default-to 
            { last-interaction-day: u0, fed-today: false, played-today: false }
            (map-get? pet-daily-interactions token-id)
        ))
        (current-day (get-current-day))
    )
    (asserts! (is-eq (some tx-sender) (nft-get-owner? pet-tamagotchi token-id)) (err err-not-token-owner))
    (asserts! (is-pet-alive token-id) (err err-pet-dead))
    (asserts! (not (is-eq (calculate-pet-state token-id) pet-state-egg)) (err err-pet-too-young))
    (asserts! (or 
        (not (is-eq (get last-interaction-day daily-stats) current-day))
        (not (get played-today daily-stats))
    ) (err err-already-played-today))
    
    (update-pet-state token-id)
    
    (map-set pets token-id 
        (merge pet-data {
            last-played: stacks-block-height,
            happiness: (if (< (get happiness pet-data) u80) (+ (get happiness pet-data) u20) u100),
            interactions: (+ (get interactions pet-data) u1)
        })
    )
    
    (award-xp token-id u15)
    
    (map-set pet-daily-interactions token-id {
        last-interaction-day: current-day,
        fed-today: (if (is-eq (get last-interaction-day daily-stats) current-day)
                      (get fed-today daily-stats)
                      false),
        played-today: true
    })
    
    (update-player-stats tx-sender u0 u1 u0)
    (check-and-unlock-achievements tx-sender)
    (update-level-leaderboard token-id)
    (update-interactions-leaderboard token-id)
    (ok true)
    )
)

;; (define-public (transfer (token-id uint) (sender principal) (recipient principal))
;;     (begin
;;         (asserts! (is-eq tx-sender sender) (err err-not-token-owner))
;;         (asserts! (is-pet-alive token-id) (err err-pet-dead))
;;         (match (nft-transfer? pet-tamagotchi token-id sender recipient)
;;             success 
;;             (begin
;;                 (match (map-get? pets token-id)
;;                     pet-data
;;                     (begin
;;                         (map-set pets token-id (merge pet-data { owner: recipient }))
;;                         (ok true)
;;                     )
;;                     (err err-token-not-found)
;;                 )
;;             )
;;             error (err error)
;;         )
;;     )
;; )

(define-public (admin-revive-pet (token-id uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) (err err-owner-only))
        (match (map-get? pets token-id)
            pet-data
            (begin
                (map-set pets token-id 
                    (merge pet-data {
                        last-fed: stacks-block-height,
                        last-played: stacks-block-height,
                        happiness: u50,
                        hunger: u50,
                        state: pet-state-baby
                    })
                )
                (ok true)
            )
            (err err-token-not-found)
        )
    )
)

(define-public (train-pet (token-id uint))
    (let (
        (pet-data (unwrap! (map-get? pets token-id) (err err-token-not-found)))
        (current-level (get level pet-data))
    )
    (asserts! (is-eq (some tx-sender) (nft-get-owner? pet-tamagotchi token-id)) (err err-not-token-owner))
    (asserts! (is-pet-alive token-id) (err err-pet-dead))
    (asserts! (not (is-eq (calculate-pet-state token-id) pet-state-egg)) (err err-pet-too-young))
    
    (update-pet-state token-id)
    (award-xp token-id (+ u25 (* current-level u5)))
    
    (update-player-stats tx-sender u0 u1 u0)
    (check-and-unlock-achievements tx-sender)
    (update-level-leaderboard token-id)
    (update-interactions-leaderboard token-id)
    (ok true)
    )
)

(define-public (list-pet-for-sale (token-id uint) (price uint))
    (begin
        (asserts! (is-eq (some tx-sender) (nft-get-owner? pet-tamagotchi token-id)) (err err-not-token-owner))
        (asserts! (> price u0) (err err-invalid-price))
        (asserts! (is-pet-alive token-id) (err err-pet-dead))
        
        (map-set pet-listings token-id {
            seller: tx-sender,
            price: price,
            listed-at: stacks-block-height
        })
        (ok true)
    )
)

(define-public (unlist-pet (token-id uint))
    (let (
        (listing (unwrap! (map-get? pet-listings token-id) (err err-not-listed)))
    )
    (asserts! (is-eq tx-sender (get seller listing)) (err err-not-token-owner))
    (map-delete pet-listings token-id)
    (ok true)
    )
)

(define-read-only (get-marketplace-info (token-id uint))
    (match (map-get? pet-listings token-id)
        listing
        (match (get-pet-status token-id)
            pet-status
            (ok {
                listing: listing,
                pet-status: pet-status
            })
            error (err error)
        )
        (err err-not-listed)
    )
)

(define-public (initialize-achievements)
    (begin
        (asserts! (is-eq tx-sender contract-owner) (err err-owner-only))
        (map-set achievement-data achievement-first-pet { name: "First Pet", description: "Mint your first pet", requirement: u1 })
        (map-set achievement-data achievement-caring-owner { name: "Caring Owner", description: "Perform 100 interactions", requirement: u100 })
        (map-set achievement-data achievement-power-trainer { name: "Power Trainer", description: "Perform 500 interactions", requirement: u500 })
        (map-set achievement-data achievement-survivor { name: "Survivor", description: "Keep a pet alive for 30 days", requirement: u30 })
        (map-set achievement-data achievement-collector { name: "Collector", description: "Own 5 pets", requirement: u5 })
        (map-set achievement-data achievement-merchant { name: "Merchant", description: "Sell 3 pets", requirement: u3 })
        (map-set achievement-data achievement-veteran { name: "Veteran", description: "Perform 1000 interactions", requirement: u1000 })
        (map-set achievement-data achievement-master { name: "Master", description: "Reach level 10 with a pet", requirement: u10 })
        (ok true)
    )
)

(define-constant price-base u1000)
(define-constant price-level-mul u200)
(define-constant price-xp-div u10)
(define-constant price-interaction-mul u5)
(define-constant price-age-mul u3)

(define-read-only (get-suggested-price (token-id uint))
    (match (map-get? pets token-id)
        pet-data
        (let (
            (level (get level pet-data))
            (xp (get xp pet-data))
            (interactions (get interactions pet-data))
            (age-in-days (/ (- stacks-block-height (get birth-block pet-data)) blocks-per-day))
            (base price-base)
            (level-factor (* level price-level-mul))
            (xp-factor (/ xp price-xp-div))
            (interaction-factor (* interactions price-interaction-mul))
            (age-factor (* age-in-days price-age-mul))
            (price (+ base (+ level-factor (+ xp-factor (+ interaction-factor age-factor)))))
        )
        (ok price))
        (err err-token-not-found)
    )
)

(define-public (list-pet-suggested (token-id uint))
    (begin
        (asserts! (is-eq (some tx-sender) (nft-get-owner? pet-tamagotchi token-id)) (err err-not-token-owner))
        (asserts! (is-pet-alive token-id) (err err-pet-dead))
        (match (get-suggested-price token-id)
            computed-price
            (begin
                (map-set pet-listings token-id {
                    seller: tx-sender,
                    price: computed-price,
                    listed-at: stacks-block-height
                })
                (ok true)
            )
            error (err error)
        )
    )
)
