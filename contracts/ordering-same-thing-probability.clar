;; Ordering Same Thing Probability Contract
;; Predicts you'll order the usual despite menu collection

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-invalid-input (err u202))
(define-constant err-unauthorized (err u203))
(define-constant err-insufficient-data (err u204))
(define-constant min-orders-for-prediction u3)

;; Data Variables
(define-data-var total-orders uint u0)
(define-data-var total-users uint u0)
(define-data-var global-repeat-rate uint u0)

;; Data Maps
(define-map user-orders
    { user: principal, restaurant: (string-ascii 100) }
    {
        order-count: uint,
        usual-order: (string-ascii 200),
        usual-count: uint,
        last-order-date: uint,
        first-order-date: uint,
        total-spent: uint
    }
)

(define-map order-history
    { user: principal, restaurant: (string-ascii 100), order-id: uint }
    {
        item-name: (string-ascii 200),
        order-date: uint,
        amount: uint,
        is-repeat: bool
    }
)

(define-map restaurant-stats
    { restaurant: (string-ascii 100) }
    {
        total-orders: uint,
        unique-customers: uint,
        repeat-order-rate: uint,
        most-popular-item: (string-ascii 200)
    }
)

(define-map user-stats
    { user: principal }
    {
        total-orders: uint,
        restaurants-visited: uint,
        repeat-order-percentage: uint,
        favorite-restaurant: (string-ascii 100)
    }
)

(define-map item-popularity
    { restaurant: (string-ascii 100), item-name: (string-ascii 200) }
    { order-count: uint }
)

;; Private Functions
(define-private (is-contract-owner)
    (is-eq tx-sender contract-owner)
)

(define-private (calculate-percentage (numerator uint) (denominator uint))
    (if (is-eq denominator u0)
        u0
        (/ (* numerator u100) denominator)
    )
)

(define-private (is-repeat-order 
    (user principal) 
    (restaurant (string-ascii 100)) 
    (item-name (string-ascii 200))
)
    (match (map-get? user-orders { user: user, restaurant: restaurant })
        order-data (is-eq (get usual-order order-data) item-name)
        false
    )
)

(define-private (update-item-popularity
    (restaurant (string-ascii 100))
    (item-name (string-ascii 200))
)
    (match (map-get? item-popularity { restaurant: restaurant, item-name: item-name })
        existing
            (map-set item-popularity
                { restaurant: restaurant, item-name: item-name }
                { order-count: (+ (get order-count existing) u1) }
            )
        (map-set item-popularity
            { restaurant: restaurant, item-name: item-name }
            { order-count: u1 }
        )
    )
)

;; Public Functions

;; Record a new order
(define-public (record-order
    (restaurant (string-ascii 100))
    (item-name (string-ascii 200))
    (amount uint)
)
    (let
        (
            (user tx-sender)
            (current-order-data (map-get? user-orders { user: user, restaurant: restaurant }))
            (order-id (var-get total-orders))
            (is-repeat (is-repeat-order user restaurant item-name))
        )
        ;; Validate input
        (asserts! (> amount u0) err-invalid-input)
        
        ;; Update or create user order record
        (match current-order-data
            existing
                (let
                    (
                        (new-count (+ (get order-count existing) u1))
                        (is-new-usual (> 
                            (if (is-eq (get usual-order existing) item-name)
                                (+ (get usual-count existing) u1)
                                u1
                            )
                            (get usual-count existing)
                        ))
                    )
                    (map-set user-orders
                        { user: user, restaurant: restaurant }
                        {
                            order-count: new-count,
                            usual-order: (if is-new-usual item-name (get usual-order existing)),
                            usual-count: (if is-new-usual 
                                (+ (get usual-count existing) u1)
                                (get usual-count existing)
                            ),
                            last-order-date: stacks-block-height,
                            first-order-date: (get first-order-date existing),
                            total-spent: (+ (get total-spent existing) amount)
                        }
                    )
                )
            (map-set user-orders
                { user: user, restaurant: restaurant }
                {
                    order-count: u1,
                    usual-order: item-name,
                    usual-count: u1,
                    last-order-date: stacks-block-height,
                    first-order-date: stacks-block-height,
                    total-spent: amount
                }
            )
        )
        
        ;; Record in order history
        (map-set order-history
            { user: user, restaurant: restaurant, order-id: order-id }
            {
                item-name: item-name,
                order-date: stacks-block-height,
                amount: amount,
                is-repeat: is-repeat
            }
        )
        
        ;; Update item popularity
        (update-item-popularity restaurant item-name)
        
        ;; Update total orders
        (var-set total-orders (+ order-id u1))
        
        (ok order-id)
    )
)

;; Calculate probability of ordering the usual
(define-public (calculate-probability
    (user principal)
    (restaurant (string-ascii 100))
)
    (let
        (
            (order-data (unwrap! (map-get? user-orders { user: user, restaurant: restaurant }) err-not-found))
            (order-total (get order-count order-data))
            (usual-orders (get usual-count order-data))
         )
        (asserts! (>= order-total min-orders-for-prediction) err-insufficient-data)
        
        (ok (calculate-percentage usual-orders order-total))
    )
)

;; Update restaurant statistics
(define-public (update-restaurant-stats
    (restaurant (string-ascii 100))
    (most-popular-item (string-ascii 200))
)
    (begin
        (asserts! (is-contract-owner) err-owner-only)
        
        (match (map-get? restaurant-stats { restaurant: restaurant })
            existing
                (map-set restaurant-stats
                    { restaurant: restaurant }
                    (merge existing { most-popular-item: most-popular-item })
                )
            (map-set restaurant-stats
                { restaurant: restaurant }
                {
                    total-orders: u0,
                    unique-customers: u0,
                    repeat-order-rate: u0,
                    most-popular-item: most-popular-item
                }
            )
        )
        
        (ok true)
    )
)

;; Update user statistics
(define-public (update-user-stats
    (user principal)
    (favorite-restaurant (string-ascii 100))
)
    (begin
        (asserts! (or (is-eq tx-sender user) (is-contract-owner)) err-unauthorized)
        
        (match (map-get? user-stats { user: user })
            existing
                (map-set user-stats
                    { user: user }
                    (merge existing { favorite-restaurant: favorite-restaurant })
                )
            (map-set user-stats
                { user: user }
                {
                    total-orders: u0,
                    restaurants-visited: u0,
                    repeat-order-percentage: u0,
                    favorite-restaurant: favorite-restaurant
                }
            )
        )
        
        (ok true)
    )
)

;; Read-only Functions

;; Get user order data for a restaurant
(define-read-only (get-user-orders
    (user principal)
    (restaurant (string-ascii 100))
)
    (map-get? user-orders { user: user, restaurant: restaurant })
)

;; Get usual order
(define-read-only (get-usual-order
    (user principal)
    (restaurant (string-ascii 100))
)
    (match (map-get? user-orders { user: user, restaurant: restaurant })
        order-data (ok (get usual-order order-data))
        err-not-found
    )
)

;; Get order history entry
(define-read-only (get-order-history
    (user principal)
    (restaurant (string-ascii 100))
    (order-id uint)
)
    (map-get? order-history { user: user, restaurant: restaurant, order-id: order-id })
)

;; Get restaurant statistics
(define-read-only (get-restaurant-stats (restaurant (string-ascii 100)))
    (map-get? restaurant-stats { restaurant: restaurant })
)

;; Get user statistics
(define-read-only (get-user-stats (user principal))
    (map-get? user-stats { user: user })
)

;; Get item popularity
(define-read-only (get-item-popularity
    (restaurant (string-ascii 100))
    (item-name (string-ascii 200))
)
    (map-get? item-popularity { restaurant: restaurant, item-name: item-name })
)

;; Get total orders count
(define-read-only (get-total-orders)
    (ok (var-get total-orders))
)

;; Check if user has enough data for prediction
(define-read-only (can-predict
    (user principal)
    (restaurant (string-ascii 100))
)
    (match (map-get? user-orders { user: user, restaurant: restaurant })
        order-data (ok (>= (get order-count order-data) min-orders-for-prediction))
        (ok false)
    )
)

;; Get global repeat rate
(define-read-only (get-global-repeat-rate)
    (ok (var-get global-repeat-rate))
)

