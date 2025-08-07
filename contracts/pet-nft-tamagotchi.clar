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